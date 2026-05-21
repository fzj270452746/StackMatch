import Foundation

protocol PlayingSceneViewProtocol: AnyObject {
    func renderScene(_ model: PlayingSceneDisplayModel)
    func renderSceneError(_ message: String)
}

protocol PlayingScenePresenterProtocol: AnyObject {
    func userDidLayoutScene()
    func userDidLoadScene()
    func userDidTapQueue(index: Int)
    func userDidTapColumn(index: Int)
    func userDidTapRestart()
    func userDidTapPlay()
    func userDidSelectMode(_ mode: PlayingMode)
    func userDidTapLeaderboard()
    func userDidTapTutorial()
    func userDidTapSettings()
    func userDidTapPause()
    func userDidTapResume()
    func userDidTapMenu()
    func userDidTapTutorialNext()
    func userDidTapTutorialSkip()
    func userDidToggleSound()
    func userDidToggleHaptics()
    func userDidTapResetBestScore()
}

protocol PlayingSceneInteractorProtocol: AnyObject {
    var output: PlayingSceneInteractorOutputProtocol? { get set }
    func executeStartGame()
    func executeSelectQueue(index: Int) throws
    func executePlaceSelectedBlock(column: Int) throws
    func executeRestartGame() throws
    func executeStartGame(mode: PlayingMode) throws
    func executeShowModeSelect()
    func executeShowLeaderboard()
    func executeShowMenu()
    func executeShowTutorial()
    func executeAdvanceTutorial()
    func executeSkipTutorial()
    func executeShowSettings()
    func executePauseGame() throws
    func executeResumeGame() throws
    func executeToggleSound()
    func executeToggleHaptics()
    func executeResetBestScore()
    func executeCurrentScreen() -> PlayingScreen
    func executeCurrentRecord() -> ScoreRecord
    func executeCurrentTutorialPage() -> Int?
}

protocol PlayingSceneInteractorOutputProtocol: AnyObject {
    func interactorDidUpdate(snapshot: GameSnapshot)
    func interactorDidFail(error: GameError)
}

protocol PlayingSceneRouterProtocol: AnyObject {
    var viewController: PlayingSceneViewController? { get set }
}
