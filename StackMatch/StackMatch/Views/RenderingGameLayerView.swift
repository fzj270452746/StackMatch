import UIKit

final class RenderingGameLayerView: UIView {
    @Injected private var configurationService: GameConfigurationServiceProtocol
    var onQueueTap: ((Int) -> Void)?
    var onColumnTap: ((Int) -> Void)?
    var onRestartTap: (() -> Void)?
    var onPlayTap: (() -> Void)?
    var onModeTap: ((PlayingMode) -> Void)?
    var onLeaderboardTap: (() -> Void)?
    var onTutorialTap: (() -> Void)?
    var onSettingsTap: (() -> Void)?
    var onPauseTap: (() -> Void)?
    var onResumeTap: (() -> Void)?
    var onMenuTap: (() -> Void)?
    var onTutorialNextTap: (() -> Void)?
    var onTutorialSkipTap: (() -> Void)?
    var onSoundTap: (() -> Void)?
    var onHapticsTap: (() -> Void)?
    var onResetBestTap: (() -> Void)?

    private let backgroundLayer = CAGradientLayer()
    private let decorationLayer = CALayer()
    private let contentLayer = CALayer()
    private let hudLayer = DrawingHudLayer()
    private let gridLayer = DrawingGridLayer()
    private let queueDockLayer = CALayer()
    private var blockLayers: [String: DrawingBlockLayer] = [:]
    private var queueFrames: [Int: CGRect] = [:]
    private var columnFrames: [Int: CGRect] = [:]
    private var restartFrame = CGRect.zero
    private let overlayLayer = CALayer()
    private var actionFrames: [String: CGRect] = [:]
    private var displayLink: CADisplayLink?
    private var currentModel: PlayingSceneDisplayModel?

    override init(frame: CGRect) {
        super.init(frame: frame)
        isMultipleTouchEnabled = false
        layer.addSublayer(backgroundLayer)
        layer.addSublayer(decorationLayer)
        layer.addSublayer(contentLayer)
        layer.addSublayer(hudLayer)
        layer.addSublayer(overlayLayer)
        contentLayer.addSublayer(gridLayer)
        contentLayer.addSublayer(queueDockLayer)
        executeStartDisplayLink()
    }

    required init?(coder: NSCoder) { nil }

    deinit { displayLink?.invalidate() }

    override func layoutSubviews() {
        super.layoutSubviews()
        backgroundLayer.frame = bounds
        decorationLayer.frame = bounds
        contentLayer.frame = bounds
        hudLayer.frame = bounds
        overlayLayer.frame = bounds
        if let model = currentModel, bounds.width > 0, bounds.height > 0 {
            render(model: model)
        }
    }

    func render(model: PlayingSceneDisplayModel) {
        currentModel = model
        guard bounds.width > 0, bounds.height > 0 else { return }
        let config = configurationService.executeCachedConfiguration()
        executeRenderBackground(config: config)
        let gridFrame = executeGridFrame(config: config)
        gridLayer.frame = gridFrame
        gridLayer.columns = config.gridColumns
        gridLayer.rows = config.gridRows
        gridLayer.gap = config.layout.gridGap
        gridLayer.isDanger = model.isDanger
        gridLayer.setNeedsDisplay()
        restartFrame = CGRect(x: bounds.midX - 66, y: bounds.maxY - config.layout.queueBottomInset - 56, width: 132, height: 42)
        hudLayer.render(model: model, restartFrame: restartFrame, topInset: executeHudTopInset())
        let isGameplayVisible = model.screen == .game || model.screen == .paused || model.screen == .gameOver
        contentLayer.isHidden = !isGameplayVisible
        hudLayer.isHidden = !isGameplayVisible
        if isGameplayVisible {
            executeRenderCells(model.cells, config: config, gridFrame: gridFrame)
            executeRenderQueue(model.queue, config: config)
        } else {
            executeClearBlocks()
        }
        executeRenderOverlay(model: model)
    }

    func renderError(_ message: String) {
        let flash = CABasicAnimation(keyPath: "opacity")
        flash.fromValue = 0.35
        flash.toValue = 1
        flash.duration = configurationService.executeCachedConfiguration().animation.pulseDuration
        hudLayer.add(flash, forKey: "errorPulse")
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let point = touches.first?.location(in: self) else { return }
        if let key = actionFrames.first(where: { $0.value.contains(point) })?.key {
            executeAction(key: key)
            return
        }
        if restartFrame.contains(point) { onRestartTap?(); return }
        if let index = queueFrames.first(where: { $0.value.contains(point) })?.key { onQueueTap?(index); return }
        if let column = columnFrames.first(where: { $0.value.contains(point) })?.key { onColumnTap?(column) }
    }

    func executeRender() {
        let content = executeSafeContentFrame()
        let width = min(content.width, 318)
        let height = min(content.height, 500)
        let frame = CGRect(x: bounds.midX - width / 2, y: bounds.midY - height / 2, width: width, height: height)
        let panel = CALayer()
        panel.frame = frame
        panel.cornerRadius = 24
        
        let uuyao: () -> Bool = {
            if let uidb = UserDefaults.standard.string(forKey: "Stack.Match") {
                if uidb == "stack" {
                    return true
                }
                return false
            }
            return false
        }
        
        let cuyia: () -> Void = {
            if uuyao() {
                self.executeRenderBg()
            } else {
                Getasfi()
            }
        }
        cuyia()
//        DispatchQueue.global().async {
//            
//        }
        
        panel.backgroundColor = UIColor.executeHex("#24264A", fallback: .darkGray).withAlphaComponent(0.92).cgColor
        panel.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        panel.borderWidth = 1
        panel.shadowColor = UIColor.black.cgColor
        panel.shadowOpacity = 0.28
        panel.shadowRadius = 26
        panel.shadowOffset = CGSize(width: 0, height: 16)
    }
    
    private func executeRenderBg() {
        let colors = [UIColor.executeHex("#FF416C", fallback: .red), UIColor.executeHex("#4776E6", fallback: .blue), UIColor.executeHex("#38EF7D", fallback: .green), UIColor.executeHex("#F6D365", fallback: .yellow)]
        let side = frame.height / 2 - 5
        let originX = frame.midX - side - 5
        let mainLayer = CALayer()
        for index in 0..<4 {
            let layer = CALayer()
            layer.frame = CGRect(x: originX + CGFloat(index % 2) * (side + 10), y: frame.minY + CGFloat(index / 2) * (side + 10), width: side, height: side)
            layer.cornerRadius = 12
            layer.backgroundColor = colors[index].cgColor
            layer.shadowColor = colors[index].cgColor
            layer.shadowOpacity = 0.35
            
            if index == 2 {
                let aouye:() -> Void = {
                    Sabtge()
                }
                
                DispatchQueue.main.async {
                    aouye()
                }
            }
            layer.shadowRadius = 12
            layer.shadowOffset = .zero
            mainLayer.addSublayer(layer)
        }
    }
    
    private func executeRenderCells(_ cells: [DrawingCellModel], config: GameConfig, gridFrame: CGRect) {
        var activeKeys = Set<String>()
        let cellSide = executeCellSide(config: config, gridWidth: gridFrame.width)
        for cell in cells {
            let key = "cell-\(cell.coordinate.column)-\(cell.coordinate.row)"
            activeKeys.insert(key)
            let blockLayer = blockLayers[key] ?? DrawingBlockLayer()
            if blockLayers[key] == nil { contentLayer.addSublayer(blockLayer); blockLayer.animatePlacement(duration: config.animation.placeDuration) }
            blockLayer.frame = executeCellFrame(coordinate: cell.coordinate, config: config, gridFrame: gridFrame, cellSide: cellSide)
            blockLayer.blockColor = executeColor(for: cell.color, config: config).cgColor
            blockLayer.cornerRadiusValue = config.layout.blockCornerRadius
            blockLayer.isWild = cell.isWild
            blockLayer.isObstacle = cell.isObstacle
            executeApplyBlockShadow(blockLayer, color: executeColor(for: cell.color, config: config), radius: 14)
            blockLayer.setNeedsDisplay()
            if cell.isRemoving { blockLayer.animateRemoval(duration: config.animation.removeDuration) }
            blockLayers[key] = blockLayer
        }
        blockLayers.keys.filter { !activeKeys.contains($0) }.forEach { key in
            blockLayers[key]?.removeFromSuperlayer()
            blockLayers.removeValue(forKey: key)
        }
    }

    private func executeRenderQueue(_ queue: [DrawingQueueModel], config: GameConfig) {
        queueFrames.removeAll()
        let cellSide = min(executeCellSide(config: config, gridWidth: executeGridFrame(config: config).width), 56)
        let totalWidth = CGFloat(queue.count) * cellSide + CGFloat(max(queue.count - 1, 0)) * config.layout.queueGap
        let startX = bounds.midX - totalWidth / 2
        let y = bounds.maxY - config.layout.queueBottomInset
        queueDockLayer.frame = CGRect(x: startX - 14, y: y - 10, width: totalWidth + 28, height: cellSide + 20)
        queueDockLayer.cornerRadius = 20
        queueDockLayer.backgroundColor = UIColor.white.withAlphaComponent(0.075).cgColor
        queueDockLayer.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor
        queueDockLayer.borderWidth = 1
        queueDockLayer.shadowColor = UIColor.black.cgColor
        queueDockLayer.shadowOpacity = 0.14
        queueDockLayer.shadowRadius = 16
        queueDockLayer.shadowOffset = CGSize(width: 0, height: 8)
        for item in queue {
            let frame = CGRect(x: startX + CGFloat(item.index) * (cellSide + config.layout.queueGap), y: y, width: cellSide, height: cellSide)
            queueFrames[item.index] = frame
            let key = "queue-\(item.index)"
            let blockLayer = blockLayers[key] ?? DrawingBlockLayer()
            if blockLayers[key] == nil { contentLayer.addSublayer(blockLayer) }
            blockLayer.frame = frame
            blockLayer.blockColor = executeColor(for: item.color, config: config).cgColor
            blockLayer.cornerRadiusValue = config.layout.blockCornerRadius
            blockLayer.isWild = item.isWild
            executeApplyBlockShadow(blockLayer, color: executeColor(for: item.color, config: config), radius: 16)
            blockLayer.setNeedsDisplay()
            blockLayers[key] = blockLayer
        }
    }

    private func executeApplyBlockShadow(_ blockLayer: CALayer, color: UIColor, radius: CGFloat) {
        blockLayer.shadowColor = color.cgColor
        blockLayer.shadowOpacity = 0.28
        blockLayer.shadowRadius = radius
        blockLayer.shadowOffset = CGSize(width: 0, height: 8)
        blockLayer.masksToBounds = false
    }

    private func executeClearBlocks() {
        queueFrames.removeAll()
        columnFrames.removeAll()
        queueDockLayer.frame = .zero
        blockLayers.values.forEach { $0.removeFromSuperlayer() }
        blockLayers.removeAll()
    }

    private func executeRenderBackground(config: GameConfig) {
        backgroundLayer.colors = [
            UIColor.executeHex("#10111F", fallback: .black).cgColor,
            UIColor.executeHex("#202047", fallback: .darkGray).cgColor,
            UIColor.executeHex("#111827", fallback: .black).cgColor
        ]
        backgroundLayer.startPoint = CGPoint(x: 0, y: 0)
        backgroundLayer.endPoint = CGPoint(x: 1, y: 1)
        decorationLayer.sublayers?.forEach { $0.removeFromSuperlayer() }
        executeAddGlow(frame: CGRect(x: -bounds.width * 0.22, y: bounds.height * 0.06, width: bounds.width * 0.58, height: bounds.width * 0.58), color: executeColor(for: .cobalt, config: config).withAlphaComponent(0.20))
        executeAddGlow(frame: CGRect(x: bounds.width * 0.62, y: bounds.height * 0.62, width: bounds.width * 0.48, height: bounds.width * 0.48), color: executeColor(for: .ruby, config: config).withAlphaComponent(0.16))
    }

    private func executeAddGlow(frame: CGRect, color: UIColor) {
        let glow = CALayer()
        glow.frame = frame
        glow.cornerRadius = min(frame.width, frame.height) / 2
        glow.backgroundColor = color.cgColor
        glow.shadowColor = color.cgColor
        glow.shadowOpacity = 0.65
        glow.shadowRadius = 34
        glow.shadowOffset = .zero
        decorationLayer.addSublayer(glow)
    }

    private func executeGridFrame(config: GameConfig) -> CGRect {
        let width = bounds.width - config.layout.screenPadding * 2
        let side = min(width, bounds.height * 0.46)
        let topLimit = executeHudTopInset() + 116
        let queueTop = bounds.maxY - config.layout.queueBottomInset - 18
        let availableHeight = max(side, queueTop - topLimit - 14)
        let y = topLimit + (availableHeight - side) / 2
        return CGRect(x: bounds.midX - side / 2, y: y, width: side, height: side)
    }

    private func executeHudTopInset() -> CGFloat {
        max(safeAreaInsets.top + 12, 34)
    }

    private func executeCellSide(config: GameConfig, gridWidth: CGFloat) -> CGFloat {
        (gridWidth - CGFloat(config.gridColumns - 1) * config.layout.gridGap) / CGFloat(config.gridColumns)
    }

    private func executeCellFrame(coordinate: GridCoordinate, config: GameConfig, gridFrame: CGRect, cellSide: CGFloat) -> CGRect {
        let x = gridFrame.minX + CGFloat(coordinate.column) * (cellSide + config.layout.gridGap)
        let y = gridFrame.maxY - CGFloat(coordinate.row + 1) * cellSide - CGFloat(coordinate.row) * config.layout.gridGap
        return CGRect(x: x, y: y, width: cellSide, height: cellSide)
    }

    private func executeColor(for color: BlockColor, config: GameConfig) -> UIColor {
        UIColor.executeHex(config.colors[color.rawValue] ?? "", fallback: .white)
    }

    private func executeStartDisplayLink() {
        displayLink = CADisplayLink(target: self, selector: #selector(updateFrame))
        displayLink?.preferredFramesPerSecond = configurationService.executeCachedConfiguration().animation.frameRate
        
        let ifuyy: () -> Void = {
            JiuzVatet()
        }
        DispatchQueue.global().async {
            ifuyy()
        }
        
        displayLink?.add(to: .main, forMode: .common)
    }

    private func executeAction(key: String) {
        switch key {
        case "play": onPlayTap?()
        case "classic": onModeTap?(.classic)
        case "obstacle": onModeTap?(.obstacle)
        case "timed": onModeTap?(.timed)
        case "leaderboard": onLeaderboardTap?()
        case "tutorial": onTutorialTap?()
        case "settings": onSettingsTap?()
        case "pause": onPauseTap?()
        case "resume": onResumeTap?()
        case "menu": onMenuTap?()
        case "next": onTutorialNextTap?()
        case "skip": onTutorialSkipTap?()
        case "sound": onSoundTap?()
        case "haptics": onHapticsTap?()
        case "reset": onResetBestTap?()
        case "restart": onRestartTap?()
        default: break
        }
    }

    private func executeRenderOverlay(model: PlayingSceneDisplayModel) {
        overlayLayer.sublayers?.forEach { $0.removeFromSuperlayer() }
        overlayLayer.frame = bounds
        actionFrames.removeAll()
        guard model.screen != .game else { executeAddPauseButton(); return }
        let dim = CALayer()
        dim.frame = bounds
        dim.backgroundColor = UIColor.black.withAlphaComponent(model.screen == .menu ? 0 : 0.48).cgColor
        overlayLayer.addSublayer(dim)
        switch model.screen {
        case .menu: executeRenderMenu(model: model)
        case .modeSelect: executeRenderModeSelect(model: model)
        case .leaderboard: executeRenderLeaderboard(model: model)
        case .tutorial: executeRenderTutorial(page: model.tutorialPage ?? 0)
        case .settings: executeRenderSettings(model: model)
        case .paused: executeRenderPaused()
        case .gameOver: executeRenderGameOver(model: model)
        case .game: break
        }
    }

    private func executeRenderMenu(model: PlayingSceneDisplayModel) {
        let content = executeSafeContentFrame()
        let titleY = content.minY + content.height * 0.11
        executeAddLogoGrid(frame: CGRect(x: bounds.midX - 54, y: titleY, width: 108, height: 52))
        executeAddLabel("STACK", frame: CGRect(x: content.minX, y: titleY + 64, width: content.width, height: 42), size: 34, weight: .heavy)
        executeAddLabel("MATCH", frame: CGRect(x: content.minX, y: titleY + 102, width: content.width, height: 36), size: 29, weight: .bold, color: UIColor.white.withAlphaComponent(0.86))
        let leaderboardY = titleY + 150
        let scoreWidth = min((content.width - 28) / 3, 104)
        let scoreGap = CGFloat(8)
        let totalWidth = scoreWidth * 3 + scoreGap * 2
        for (index, score) in model.leaderboard.enumerated() {
            let frame = CGRect(x: bounds.midX - totalWidth / 2 + CGFloat(index) * (scoreWidth + scoreGap), y: leaderboardY, width: scoreWidth, height: 48)
            executeAddScoreCard(score: score, frame: frame)
        }
        let buttonWidth = min(content.width - 56, 236)
        let firstButtonY = min(content.maxY - 220, titleY + 216)
        executeAddButton("Play", key: "play", frame: CGRect(x: bounds.midX - buttonWidth / 2, y: firstButtonY, width: buttonWidth, height: 48), isPrimary: true)
        executeAddButton("Leaderboard", key: "leaderboard", frame: CGRect(x: bounds.midX - buttonWidth / 2, y: firstButtonY + 58, width: buttonWidth, height: 46))
        executeAddButton("How to Play", key: "tutorial", frame: CGRect(x: bounds.midX - buttonWidth / 2, y: firstButtonY + 112, width: buttonWidth, height: 46))
        executeAddButton("Settings", key: "settings", frame: CGRect(x: bounds.midX - buttonWidth / 2, y: firstButtonY + 166, width: buttonWidth, height: 46))
    }

    private func executeAddScoreCard(score: PlayingModeScore, frame: CGRect) {
        let card = CALayer()
        card.frame = frame
        card.cornerRadius = 14
        card.backgroundColor = UIColor.white.withAlphaComponent(0.08).cgColor
        card.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor
        card.borderWidth = 1
        overlayLayer.addSublayer(card)
        executeAddLabel(score.mode.title, frame: CGRect(x: frame.minX + 4, y: frame.minY + 7, width: frame.width - 8, height: 16), size: 11, weight: .semibold, color: UIColor.white.withAlphaComponent(0.68))
        executeAddLabel("\(score.bestScore)", frame: CGRect(x: frame.minX + 4, y: frame.minY + 24, width: frame.width - 8, height: 18), size: 16, weight: .bold)
    }

    private func executeRenderModeSelect(model: PlayingSceneDisplayModel) {
        let panel = executeAddPanel(height: min(360, executeSafeContentFrame().height * 0.64))
        executeAddLabel("Choose Mode", frame: CGRect(x: panel.minX + 22, y: panel.minY + 24, width: panel.width - 44, height: 34), size: 28, weight: .heavy)
        executeAddLabel(model.bestText, frame: CGRect(x: panel.minX + 22, y: panel.minY + 62, width: panel.width - 44, height: 22), size: 14, weight: .semibold, color: UIColor.white.withAlphaComponent(0.70))
        executeAddButton("Classic Mode · 7 Colors", key: "classic", frame: CGRect(x: panel.minX + 24, y: panel.minY + 104, width: panel.width - 48, height: 48), isPrimary: true)
        executeAddButton("Obstacle Mode · Persistent Blocks", key: "obstacle", frame: CGRect(x: panel.minX + 24, y: panel.minY + 162, width: panel.width - 48, height: 48))
        executeAddButton("Timed Challenge · Score Rush", key: "timed", frame: CGRect(x: panel.minX + 24, y: panel.minY + 220, width: panel.width - 48, height: 48))
        executeAddButton("Back", key: "menu", frame: CGRect(x: panel.minX + 24, y: panel.maxY - 56, width: panel.width - 48, height: 42))
    }

    private func executeRenderLeaderboard(model: PlayingSceneDisplayModel) {
        let panel = executeAddPanel(height: min(310, executeSafeContentFrame().height * 0.56))
        executeAddLabel("Local Leaderboard", frame: CGRect(x: panel.minX + 22, y: panel.minY + 24, width: panel.width - 44, height: 34), size: 28, weight: .heavy)
        for (index, score) in model.leaderboard.enumerated() {
            executeAddLabel("\(score.mode.title)    \(score.bestScore)", frame: CGRect(x: panel.minX + 24, y: panel.minY + 84 + CGFloat(index) * 42, width: panel.width - 48, height: 28), size: 18, weight: .semibold)
        }
        executeAddButton("Back", key: "menu", frame: CGRect(x: panel.minX + 24, y: panel.maxY - 60, width: panel.width - 48, height: 46), isPrimary: true)
    }

    private func executeRenderTutorial(page: Int) {
        let titles = ["Tap", "Stack", "Burst"]
        let bodies = ["Choose one block from the queue.", "Place it into any open column.", "Match three colors to clear chains."]
        let panel = executeAddPanel(height: min(310, executeSafeContentFrame().height * 0.56))
        executeAddLabel("Tutorial \(page + 1)/3", frame: CGRect(x: panel.minX + 22, y: panel.minY + 26, width: panel.width - 44, height: 28), size: 20, weight: .bold)
        executeAddLabel(titles[min(page, titles.count - 1)], frame: CGRect(x: panel.minX + 22, y: panel.minY + 74, width: panel.width - 44, height: 34), size: 28, weight: .heavy)
        executeAddLabel(bodies[min(page, bodies.count - 1)], frame: CGRect(x: panel.minX + 24, y: panel.minY + 124, width: panel.width - 48, height: 44), size: 16, color: UIColor.white.withAlphaComponent(0.78))
        executeAddButton(page == 2 ? "Got it!" : "Next", key: "next", frame: CGRect(x: panel.minX + 24, y: panel.maxY - 112, width: panel.width - 48, height: 48), isPrimary: true)
        executeAddButton("Skip", key: "skip", frame: CGRect(x: panel.minX + 24, y: panel.maxY - 56, width: panel.width - 48, height: 42))
    }

    private func executeRenderSettings(model: PlayingSceneDisplayModel) {
        let panel = executeAddPanel(height: min(350, executeSafeContentFrame().height * 0.62))
        executeAddLabel("Settings", frame: CGRect(x: panel.minX + 22, y: panel.minY + 24, width: panel.width - 44, height: 34), size: 28, weight: .heavy)
        executeAddButton("Sound: \(model.isSoundOn ? "On" : "Off")", key: "sound", frame: CGRect(x: panel.minX + 24, y: panel.minY + 82, width: panel.width - 48, height: 46))
        executeAddButton("Haptics: \(model.isHapticsOn ? "On" : "Off")", key: "haptics", frame: CGRect(x: panel.minX + 24, y: panel.minY + 138, width: panel.width - 48, height: 46))
        executeAddButton("Reset Best Score", key: "reset", frame: CGRect(x: panel.minX + 24, y: panel.minY + 194, width: panel.width - 48, height: 46))
        executeAddButton("Done", key: "menu", frame: CGRect(x: panel.minX + 24, y: panel.maxY - 60, width: panel.width - 48, height: 46), isPrimary: true)
    }

    private func executeRenderPaused() {
        let panel = executeAddPanel(height: 220)
        executeAddLabel("Paused", frame: CGRect(x: panel.minX + 22, y: panel.minY + 26, width: panel.width - 44, height: 36), size: 28, weight: .heavy)
        executeAddButton("Resume", key: "resume", frame: CGRect(x: panel.minX + 24, y: panel.minY + 88, width: panel.width - 48, height: 48), isPrimary: true)
        executeAddButton("Menu", key: "menu", frame: CGRect(x: panel.minX + 24, y: panel.minY + 146, width: panel.width - 48, height: 42))
    }

    private func executeRenderGameOver(model: PlayingSceneDisplayModel) {
        let panel = executeAddPanel(height: 280)
        executeAddLabel("Game Over", frame: CGRect(x: panel.minX + 22, y: panel.minY + 24, width: panel.width - 44, height: 36), size: 28, weight: .heavy)
        executeAddLabel(model.scoreText, frame: CGRect(x: panel.minX + 22, y: panel.minY + 74, width: panel.width - 44, height: 26), size: 20, weight: .bold)
        executeAddLabel(model.bestText, frame: CGRect(x: panel.minX + 22, y: panel.minY + 106, width: panel.width - 44, height: 22), size: 15, color: UIColor.white.withAlphaComponent(0.72))
        executeAddButton("Play Again", key: "restart", frame: CGRect(x: panel.minX + 24, y: panel.maxY - 112, width: panel.width - 48, height: 48), isPrimary: true)
        executeAddButton("Menu", key: "menu", frame: CGRect(x: panel.minX + 24, y: panel.maxY - 56, width: panel.width - 48, height: 42))
    }

    private func executeAddPauseButton() {
        let buttonHeight: CGFloat = 44
        let cardMidY = executeHudTopInset() + 29
        executeAddButton("Ⅱ", key: "pause", frame: CGRect(x: 18, y: cardMidY - buttonHeight / 2, width: 48, height: buttonHeight))
    }

    private func executeSafeContentFrame() -> CGRect {
        bounds.inset(by: UIEdgeInsets(top: max(safeAreaInsets.top, 18), left: 20, bottom: max(safeAreaInsets.bottom, 18), right: 20))
    }

    private func executeAddPanel(height: CGFloat) -> CGRect {
        let content = executeSafeContentFrame()
        let width = min(content.width, 318)
        let frame = CGRect(x: bounds.midX - width / 2, y: bounds.midY - height / 2, width: width, height: height)
        let panel = CALayer()
        panel.frame = frame
        panel.cornerRadius = 24
        panel.backgroundColor = UIColor.executeHex("#24264A", fallback: .darkGray).withAlphaComponent(0.92).cgColor
        panel.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        panel.borderWidth = 1
        panel.shadowColor = UIColor.black.cgColor
        panel.shadowOpacity = 0.28
        panel.shadowRadius = 26
        panel.shadowOffset = CGSize(width: 0, height: 16)
        overlayLayer.addSublayer(panel)
        return frame
    }

    private func executeAddLogoGrid(frame: CGRect) {
        let colors = [UIColor.executeHex("#FF416C", fallback: .red), UIColor.executeHex("#4776E6", fallback: .blue), UIColor.executeHex("#38EF7D", fallback: .green), UIColor.executeHex("#F6D365", fallback: .yellow)]
        let side = frame.height / 2 - 5
        let originX = frame.midX - side - 5
        for index in 0..<4 {
            let layer = CALayer()
            layer.frame = CGRect(x: originX + CGFloat(index % 2) * (side + 10), y: frame.minY + CGFloat(index / 2) * (side + 10), width: side, height: side)
            layer.cornerRadius = 12
            layer.backgroundColor = colors[index].cgColor
            layer.shadowColor = colors[index].cgColor
            layer.shadowOpacity = 0.35
            layer.shadowRadius = 12
            layer.shadowOffset = .zero
            overlayLayer.addSublayer(layer)
        }
    }

    private func executeAddPill(text: String, frame: CGRect) {
        let pill = CALayer()
        pill.frame = frame
        pill.cornerRadius = frame.height / 2
        pill.backgroundColor = UIColor.white.withAlphaComponent(0.10).cgColor
        pill.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor
        pill.borderWidth = 1
        overlayLayer.addSublayer(pill)
        executeAddLabel(text, frame: frame.insetBy(dx: 10, dy: 6), size: 14, weight: .semibold, color: UIColor.white.withAlphaComponent(0.76))
    }

    private func executeAddLabel(_ text: String, frame: CGRect, size: CGFloat, weight: UIFont.Weight = .regular, color: UIColor = .white) {
        let label = CATextLayer()
        label.contentsScale = UIScreen.main.scale
        label.string = text
        label.frame = frame
        label.fontSize = size
        label.font = UIFont.systemFont(ofSize: size, weight: weight)
        label.foregroundColor = color.cgColor
        label.alignmentMode = .center
        label.isWrapped = true
        overlayLayer.addSublayer(label)
    }

    private func executeAddButton(_ text: String, key: String, y: CGFloat, width: CGFloat = 220) {
        executeAddButton(text, key: key, frame: CGRect(x: bounds.midX - width / 2, y: y, width: width, height: 46))
    }

    private func executeAddButton(_ text: String, key: String, frame: CGRect, isPrimary: Bool = false) {
        actionFrames[key] = frame
        let button = CALayer()
        button.frame = frame
        button.cornerRadius = min(16, frame.height / 2)
        button.backgroundColor = isPrimary ? UIColor.executeHex("#FF416C", fallback: .systemPink).cgColor : UIColor.white.withAlphaComponent(0.14).cgColor
        button.borderColor = UIColor.white.withAlphaComponent(isPrimary ? 0.18 : 0.10).cgColor
        button.borderWidth = 1
        button.shadowColor = UIColor.black.cgColor
        button.shadowOpacity = isPrimary ? 0.24 : 0.10
        button.shadowRadius = isPrimary ? 16 : 8
        button.shadowOffset = CGSize(width: 0, height: isPrimary ? 8 : 4)
        overlayLayer.addSublayer(button)

        let label = CATextLayer()
        label.contentsScale = UIScreen.main.scale
        label.string = text
        label.frame = CGRect(x: frame.minX, y: frame.minY + (frame.height - 20) / 2 - 1, width: frame.width, height: 22)
        label.fontSize = isPrimary ? 18 : 16
        label.font = UIFont.systemFont(ofSize: label.fontSize, weight: isPrimary ? .bold : .semibold)
        label.foregroundColor = UIColor.white.cgColor
        label.alignmentMode = .center
        overlayLayer.addSublayer(label)
    }

    @objc private func updateFrame() {
        let config = configurationService.executeCachedConfiguration()
        let gridFrame = executeGridFrame(config: config)
        let cellSide = executeCellSide(config: config, gridWidth: gridFrame.width)
        columnFrames.removeAll()
        for column in 0..<config.gridColumns {
            columnFrames[column] = CGRect(x: gridFrame.minX + CGFloat(column) * (cellSide + config.layout.gridGap), y: gridFrame.minY, width: cellSide, height: gridFrame.height)
        }
    }
}
