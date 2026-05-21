import Combine
import Foundation

final class InteractingPlayingScene: PlayingSceneInteractorProtocol {
    weak var output: PlayingSceneInteractorOutputProtocol?
    @Injected private var configurationService: GameConfigurationServiceProtocol
    @Injected private var scoreService: ScoreRecordServiceProtocol
    @Injected private var mediator: GameMediatorProtocol
    @Injected private var haptics: HapticsServiceProtocol

    private let stateMachine = RunningGameStateMachine()
    private var cancellables = Set<AnyCancellable>()
    private var config = GameConfig.fallback
    private var grid: [GridCoordinate: PlayingBlock] = [:]
    private var queue: [QueuedBlock] = []
    private var score = 0
    private var bestScore = 0
    private var selectedQueueIndex: Int?
    private var record = ScoreRecord.empty
    private var screen: PlayingScreen = .menu
    private var tutorialPage = 0
    private var mode: PlayingMode = .classic
    private var remainingSeconds: Int?
    private var timerCancellable: AnyCancellable?
    private var placedMoveCount = 0

    func executeStartGame() {
        configurationService.executeLoadConfiguration()
            .flatMap { [weak self] config -> AnyPublisher<ScoreRecord, Error> in
                self?.config = config
                return self?.scoreService.executeLoadRecord() ?? Just(.empty).setFailureType(to: Error.self).eraseToAnyPublisher()
            }
            .sink(receiveCompletion: { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.executeHandle(error: error)
                }
            }, receiveValue: { [weak self] record in
                self?.record = record
                self?.bestScore = record.bestScore
                self?.screen = record.hasSeenTutorial ? .menu : .tutorial
                self?.executeSendSnapshot(message: record.hasSeenTutorial ? "Tap Play" : "Welcome")
            })
            .store(in: &cancellables)
    }

    func executeSelectQueue(index: Int) throws {
        guard case .playingActive = stateMachine.currentState else { throw GameError.invalidMove("Game is not active") }
        guard queue.indices.contains(index) else { throw GameError.invalidMove("Queue index out of bounds") }
        selectedQueueIndex = index
        executeSendSnapshot(message: "Choose a column")
    }

    func executePlaceSelectedBlock(column: Int) throws {
        guard case .playingActive = stateMachine.currentState else { throw GameError.invalidMove("Game is not active") }
        guard let queueIndex = selectedQueueIndex, queue.indices.contains(queueIndex) else { throw GameError.invalidMove("Select a block first") }
        guard let row = executeFirstEmptyRow(column: column) else { throw GameError.invalidMove("Column is full") }

        let queued = queue.remove(at: queueIndex)
        grid[GridCoordinate(column: column, row: row)] = PlayingBlock(id: queued.id, color: queued.color, isWild: queued.isWild, isObstacle: false)
        placedMoveCount += 1
        selectedQueueIndex = nil
        if record.isSoundOn { mediator.executePublishAudio(.place) }
        if record.isHapticsOn { haptics.executeImpact() }
        executeReplenishQueue()
        try executeResolveMatches()
    }

    func executeRestartGame() throws {
        try executeStartGame(mode: mode)
    }

    func executeStartGame(mode: PlayingMode) throws {
        self.mode = mode
        configurationService.executeLoadConfiguration()
            .sink(receiveCompletion: { [weak self] completion in
                if case .failure(let error) = completion { self?.executeHandle(error: error) }
            }, receiveValue: { [weak self] config in
                do { try self?.executeBeginRound(config: config, mode: mode) }
                catch { self?.executeHandle(error: error) }
            })
            .store(in: &cancellables)
    }

    func executeShowModeSelect() {
        screen = .modeSelect
        executeSendSnapshot(message: "Choose Mode")
    }

    private func executeBeginRound(config: GameConfig, mode: PlayingMode) throws {
        self.config = config
        grid.removeAll()
        timerCancellable?.cancel()
        remainingSeconds = mode == .timed ? config.timedDurationSeconds : nil
        queue.removeAll()
        selectedQueueIndex = nil
        score = 0
        placedMoveCount = 0
        bestScore = record.executeBestScore(for: mode)
        screen = .game
        if mode == .obstacle { executePlaceObstacles() }
        executeReplenishQueue()
        executeStartTimerIfNeeded()
        if stateMachine.currentState != .playingActive {
            try stateMachine.transition(to: .playingActive)
        }
        executeSendSnapshot(message: executeRoundStartMessage())
    }

    func executeShowLeaderboard() {
        screen = .leaderboard
        executeSendSnapshot(message: "Leaderboard")
    }

    func executeShowMenu() {
        screen = .menu
        executeSendSnapshot(message: "Tap Play")
    }

    func executeShowTutorial() {
        tutorialPage = 0
        screen = .tutorial
        executeSendSnapshot(message: "Tutorial")
    }

    func executeAdvanceTutorial() {
        tutorialPage += 1
        if tutorialPage >= 3 { executeCompleteTutorial() }
        else { executeSendSnapshot(message: "Tutorial") }
    }

    func executeSkipTutorial() { executeCompleteTutorial() }

    func executeShowSettings() {
        screen = .settings
        executeSendSnapshot(message: "Settings")
    }

    func executePauseGame() throws {
        try stateMachine.transition(to: .pausingGame)
        screen = .paused
        executeSendSnapshot(message: "Paused")
    }

    func executeResumeGame() throws {
        try stateMachine.transition(to: .playingActive)
        screen = .game
        executeSendSnapshot(message: "Tap a block, then a column")
    }

    func executeToggleSound() {
        record = record.executeUpdatingSettings(isSoundOn: !record.isSoundOn)
        executePersistRecord()
        executeSendSnapshot(message: "Settings")
    }

    func executeToggleHaptics() {
        record = record.executeUpdatingSettings(isHapticsOn: !record.isHapticsOn)
        executePersistRecord()
        executeSendSnapshot(message: "Settings")
    }

    func executeResetBestScore() {
        bestScore = 0
        record = record.executeUpdatingSettings(shouldResetScores: true)
        executePersistRecord()
        executeSendSnapshot(message: "Best score reset")
    }

    private func executeResolveMatches() throws {
        var chain = 0
        var lastRemoved = Set<GridCoordinate>()
        while true {
            let matches = executeFindMatches()
            guard !matches.isEmpty else { break }
            chain += 1
            try stateMachine.transition(to: .resolvingMatch(chain: chain))
            lastRemoved = matches
            matches.forEach { grid.removeValue(forKey: $0) }
            score += config.baseScore * matches.count * max(chain, 1) * config.chainMultiplier
            if record.isSoundOn { mediator.executePublishAudio(.match(chain: chain)) }
            if record.isHapticsOn { haptics.executeSuccess() }
            executeCompactGrid()
        }

        if grid.count >= config.gridColumns * config.gridRows {
            try executeEndGame()
            return
        }

        try stateMachine.transition(to: .playingActive)
        executeSpawnObstacleIfNeeded()
        if grid.count >= config.gridColumns * config.gridRows {
            try executeEndGame()
            return
        }
        let message: String
        if chain > 0 { message = "Chain x\(chain)" }
        else if mode == .obstacle, placedMoveCount > 0, placedMoveCount % config.obstacleSpawnEveryMoves == 0 { message = "Obstacle spawned" }
        else { message = "Nice stack" }
        executeSendSnapshot(removed: lastRemoved, message: message)
    }

    private func executeEndGame() throws {
        if record.isSoundOn { mediator.executePublishAudio(.fail) }
        if record.isHapticsOn { haptics.executeWarning() }
        try stateMachine.transition(to: .endingGame(score: score))
        screen = .gameOver
        timerCancellable?.cancel()
        let record = self.record.executeUpdating(score: score, for: mode)
        self.record = record
        bestScore = record.executeBestScore(for: mode)
        scoreService.executeSaveRecord(record)
            .sink(receiveCompletion: { [weak self] completion in
                if case .failure(let error) = completion { self?.executeHandle(error: error) }
            }, receiveValue: { [weak self] _ in
                self?.executeSendSnapshot(message: "Game Over")
            })
            .store(in: &cancellables)
        executeSendSnapshot(message: "Game Over")
    }

    private func executeFindMatches() -> Set<GridCoordinate> {
        var matches = Set<GridCoordinate>()
        for row in 0..<config.gridRows { matches.formUnion(executeLineMatches((0..<config.gridColumns).map { GridCoordinate(column: $0, row: row) })) }
        for column in 0..<config.gridColumns { matches.formUnion(executeLineMatches((0..<config.gridRows).map { GridCoordinate(column: column, row: $0) })) }
        return matches
    }

    private func executeLineMatches(_ coordinates: [GridCoordinate]) -> Set<GridCoordinate> {
        var matches = Set<GridCoordinate>()
        var run: [GridCoordinate] = []
        var color: BlockColor?
        for coordinate in coordinates {
            guard let block = grid[coordinate], !block.isObstacle else {
                matches.formUnion(executeQualifiedRun(run))
                run.removeAll()
                color = nil
                continue
            }
            if block.isWild || color == block.color || color == nil {
                run.append(coordinate)
                if !block.isWild { color = block.color }
            } else {
                matches.formUnion(executeQualifiedRun(run))
                run = [coordinate]
                color = block.color
            }
        }
        matches.formUnion(executeQualifiedRun(run))
        return matches
    }

    private func executeQualifiedRun(_ run: [GridCoordinate]) -> Set<GridCoordinate> {
        run.count >= config.matchLength ? Set(run) : []
    }

    private func executeCompactGrid() {
        for column in 0..<config.gridColumns {
            var segmentStart = 0
            for row in 0...config.gridRows {
                let coordinate = GridCoordinate(column: column, row: row)
                let isBoundary = row == config.gridRows || grid[coordinate]?.isObstacle == true
                guard isBoundary else { continue }
                let blocks = (segmentStart..<row).compactMap { grid[GridCoordinate(column: column, row: $0)] }.filter { !$0.isObstacle }
                for segmentRow in segmentStart..<row { grid.removeValue(forKey: GridCoordinate(column: column, row: segmentRow)) }
                for (offset, block) in blocks.enumerated() { grid[GridCoordinate(column: column, row: segmentStart + offset)] = block }
                segmentStart = row + 1
            }
        }
    }

    private func executePlaceObstacles() {
        let count = Int.random(in: config.obstacleMinCount...config.obstacleMaxCount)
        let coordinates = (0..<config.gridColumns).flatMap { column in
            (0..<config.gridRows).map { GridCoordinate(column: column, row: $0) }
        }.shuffled().prefix(count)
        for coordinate in coordinates {
            grid[coordinate] = PlayingBlock(id: UUID(), color: .violet, isWild: false, isObstacle: true)
        }
    }

    private func executeRoundStartMessage() -> String {
        switch mode {
        case .classic: return "7-color strategy: choose a block, then a column"
        case .obstacle: return "Obstacles keep spawning: plan your space"
        case .timed: return "Timed challenge started"
        }
    }

    private func executeSpawnObstacleIfNeeded() {
        guard mode == .obstacle, placedMoveCount > 0, placedMoveCount % config.obstacleSpawnEveryMoves == 0 else { return }
        let openCoordinates = (0..<config.gridColumns).flatMap { column in
            (0..<config.gridRows).map { GridCoordinate(column: column, row: $0) }
        }.filter { grid[$0] == nil }.shuffled()
        for coordinate in openCoordinates.prefix(config.obstacleSpawnCount) {
            grid[coordinate] = PlayingBlock(id: UUID(), color: .violet, isWild: false, isObstacle: true)
        }
    }

    private func executeStartTimerIfNeeded() {
        guard mode == .timed else { return }
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.executeTickTimer() }
    }

    private func executeTickTimer() {
        guard case .playingActive = stateMachine.currentState, let seconds = remainingSeconds else { return }
        remainingSeconds = max(seconds - 1, 0)
        if remainingSeconds == 0 {
            do { try executeEndGame() }
            catch { executeHandle(error: error) }
        } else {
            executeSendSnapshot(message: "Timed challenge")
        }
    }

    private func executeFirstEmptyRow(column: Int) -> Int? {
        guard column >= 0, column < config.gridColumns else { return nil }
        return (0..<config.gridRows).first { grid[GridCoordinate(column: column, row: $0)] == nil }
    }

    private func executeReplenishQueue() {
        while queue.count < config.queueSize {
            let isWild = Double.random(in: 0...1) < config.wildChance
            queue.append(QueuedBlock(id: UUID(), color: executeRandomColor(), isWild: isWild))
        }
    }

    private func executeRandomColor() -> BlockColor {
        let count: Int
        if score >= config.lateScoreThreshold { count = BlockColor.allCases.count }
        else if score >= config.middleScoreThreshold { count = min(config.initialColorCount + 1, BlockColor.allCases.count) }
        else { count = config.initialColorCount }
        return Array(BlockColor.allCases.prefix(count)).randomElement() ?? .ruby
    }

    private func executeSendSnapshot(removed: Set<GridCoordinate>, message: String) {
        output?.interactorDidUpdate(snapshot: GameSnapshot(state: stateMachine.currentState, score: score, bestScore: bestScore, mode: mode, remainingSeconds: remainingSeconds, leaderboard: record.modeScores, grid: grid, queue: queue, removed: removed, message: message, isDanger: grid.count >= config.dangerOccupiedCount))
    }

    private func executeHandle(error: Error) {
        if let gameError = error as? GameError {
            output?.interactorDidFail(error: gameError)
        } else {
            output?.interactorDidFail(error: GameError.invalidMove(error.localizedDescription))
        }
    }

    private func executeSendSnapshot(message: String) {
        executeSendSnapshot(removed: Set<GridCoordinate>(), message: message)
    }

    private func executeCompleteTutorial() {
        tutorialPage = 0
        record = record.executeUpdatingSettings(hasSeenTutorial: true)
        executePersistRecord()
        screen = .menu
        executeSendSnapshot(message: "Tap Play")
    }

    private func executePersistRecord() {
        scoreService.executeSaveRecord(record)
            .sink(receiveCompletion: { [weak self] completion in
                if case .failure(let error) = completion { self?.executeHandle(error: error) }
            }, receiveValue: { _ in })
            .store(in: &cancellables)
    }

    func executeCurrentScreen() -> PlayingScreen { screen }
    func executeCurrentRecord() -> ScoreRecord { record }
    func executeCurrentTutorialPage() -> Int? { screen == .tutorial ? tutorialPage : nil }
}
