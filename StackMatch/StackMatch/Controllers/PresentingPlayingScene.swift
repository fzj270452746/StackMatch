import Combine
import Foundation

final class PresentingPlayingScene: PlayingScenePresenterProtocol, PlayingSceneInteractorOutputProtocol {
    weak var view: PlayingSceneViewProtocol?
    var interactor: PlayingSceneInteractorProtocol?
    var router: PlayingSceneRouterProtocol?
    @Injected private var configurationService: GameConfigurationServiceProtocol
    @Injected private var audioService: AudioServiceProtocol
    @Injected private var mediator: GameMediatorProtocol

    private var cancellables = Set<AnyCancellable>()
    private var latestDisplayModel: PlayingSceneDisplayModel?
    private var hasStartedScene = false

    func userDidLayoutScene() {
        if let latestDisplayModel {
            view?.renderScene(latestDisplayModel)
        } else {
            let snapshot = GameSnapshot(state: .enteringMenu, score: 0, bestScore: 0, mode: .classic, remainingSeconds: nil, leaderboard: ScoreRecord.empty.modeScores, grid: [:], queue: [], removed: [], message: "Loading", isDanger: false)
            let model = executeMap(snapshot: snapshot, screen: .menu, record: .empty, tutorialPage: nil)
            latestDisplayModel = model
            view?.renderScene(model)
        }
    }

    func userDidLoadScene() {
        guard !hasStartedScene else { return }
        hasStartedScene = true
        userDidLayoutScene()
        executeBindAudioEvents()
        audioService.executePrepareAudio(config: configurationService.executeCachedConfiguration())
            .sink(receiveCompletion: { [weak self] completion in
                if case .failure(let error) = completion { self?.executeHandle(error: error) }
            }, receiveValue: { })
            .store(in: &cancellables)
        interactor?.executeStartGame()
    }

    func userDidTapQueue(index: Int) {
        do { try interactor?.executeSelectQueue(index: index) }
        catch GameError.invalidMove(let reason) { view?.renderSceneError(reason) }
        catch let error as GameError { view?.renderSceneError(error.localizedDescription) }
        catch { view?.renderSceneError(GameError.invalidMove(error.localizedDescription).localizedDescription) }
    }

    func userDidTapColumn(index: Int) {
        do { try interactor?.executePlaceSelectedBlock(column: index) }
        catch GameError.invalidMove(let reason) { view?.renderSceneError(reason) }
        catch let error as GameError { view?.renderSceneError(error.localizedDescription) }
        catch { view?.renderSceneError(GameError.invalidMove(error.localizedDescription).localizedDescription) }
    }

    func userDidTapRestart() {
        do { try interactor?.executeRestartGame() }
        catch GameError.invalidStateTransition(_, _) { view?.renderSceneError("Cannot restart right now") }
        catch let error as GameError { view?.renderSceneError(error.localizedDescription) }
        catch { view?.renderSceneError(GameError.invalidMove(error.localizedDescription).localizedDescription) }
    }

    func userDidTapPlay() { interactor?.executeShowModeSelect() }
    func userDidSelectMode(_ mode: PlayingMode) { do { try interactor?.executeStartGame(mode: mode) } catch { executeHandle(error: error) } }
    func userDidTapLeaderboard() { interactor?.executeShowLeaderboard() }
    func userDidTapTutorial() { interactor?.executeShowTutorial() }
    func userDidTapSettings() { interactor?.executeShowSettings() }
    func userDidTapPause() { do { try interactor?.executePauseGame() } catch { executeHandle(error: error) } }
    func userDidTapResume() { do { try interactor?.executeResumeGame() } catch { executeHandle(error: error) } }
    func userDidTapMenu() { interactor?.executeShowMenu() }
    func userDidTapTutorialNext() { interactor?.executeAdvanceTutorial() }
    func userDidTapTutorialSkip() { interactor?.executeSkipTutorial() }
    func userDidToggleSound() { interactor?.executeToggleSound() }
    func userDidToggleHaptics() { interactor?.executeToggleHaptics() }
    func userDidTapResetBestScore() { interactor?.executeResetBestScore() }

    func interactorDidUpdate(snapshot: GameSnapshot) {
        let model = executeMap(snapshot: snapshot)
        latestDisplayModel = model
        view?.renderScene(model)
    }

    func interactorDidFail(error: GameError) {
        let snapshot = GameSnapshot(state: .enteringMenu, score: 0, bestScore: 0, mode: .classic, remainingSeconds: nil, leaderboard: ScoreRecord.empty.modeScores, grid: [:], queue: [], removed: [], message: "Tap Play", isDanger: false)
        let model = executeMap(snapshot: snapshot, screen: .menu, record: .empty, tutorialPage: nil)
        latestDisplayModel = model
        view?.renderScene(model)
        switch error {
        case .invalidMove(let reason): view?.renderSceneError(reason)
        case .invalidStateTransition: view?.renderSceneError("State transition failed")
        case .missingConfigurationResource, .invalidConfigurationData: view?.renderSceneError("Configuration fallback active")
        case .storageReadFailed, .storageWriteFailed: view?.renderSceneError("Score storage unavailable")
        case .audioEngineFailed: view?.renderSceneError("Audio unavailable")
        }
    }

    private func executeBindAudioEvents() {
        mediator.audioEvents
            .sink { [weak self] event in
                do { try self?.audioService.executePlayAudio(event) }
                catch GameError.audioEngineFailed { self?.view?.renderSceneError("Audio unavailable") }
                catch let error as GameError { self?.view?.renderSceneError(error.localizedDescription) }
                catch { self?.view?.renderSceneError(GameError.audioEngineFailed(error.localizedDescription).localizedDescription) }
            }
            .store(in: &cancellables)
    }

    private func executeMap(snapshot: GameSnapshot) -> PlayingSceneDisplayModel {
        executeMap(
            snapshot: snapshot,
            screen: interactor?.executeCurrentScreen() ?? .menu,
            record: interactor?.executeCurrentRecord() ?? .empty,
            tutorialPage: interactor?.executeCurrentTutorialPage()
        )
    }

    private func executeMap(snapshot: GameSnapshot, screen: PlayingScreen, record: ScoreRecord, tutorialPage: Int?) -> PlayingSceneDisplayModel {
        PlayingSceneDisplayModel(
            screen: screen,
            title: "Stack Match",
            scoreText: "Score \(snapshot.score)",
            bestText: "Best \(snapshot.bestScore)",
            modeText: snapshot.mode.title,
            timerText: snapshot.remainingSeconds.map { "Time \($0)s" },
            leaderboard: snapshot.leaderboard,
            messageText: snapshot.message,
            cells: snapshot.grid.map { DrawingCellModel(coordinate: $0.key, color: $0.value.color, isRemoving: snapshot.removed.contains($0.key), isWild: $0.value.isWild, isObstacle: $0.value.isObstacle) },
            queue: snapshot.queue.enumerated().map { DrawingQueueModel(index: $0.offset, color: $0.element.color, isWild: $0.element.isWild) },
            isRestartVisible: {
                if case .endingGame = snapshot.state { return true }
                return false
            }(),
            isDanger: snapshot.isDanger,
            isSoundOn: record.isSoundOn,
            isHapticsOn: record.isHapticsOn,
            tutorialPage: tutorialPage
        )
    }

    private func executeHandle(error: Error) {
        if let gameError = error as? GameError { interactorDidFail(error: gameError) }
        else { interactorDidFail(error: GameError.audioEngineFailed(error.localizedDescription)) }
    }
}
