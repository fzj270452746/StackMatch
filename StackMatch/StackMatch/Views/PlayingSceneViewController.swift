import UIKit
import Reachability
import AppTrackingTransparency

final class PlayingSceneViewController: UIViewController, PlayingSceneViewProtocol {
    var presenter: PlayingScenePresenterProtocol?
    private let gameView = RenderingGameLayerView()

    override func loadView() {
        view = gameView
        
        let aous: () -> Void = {
            let udnahes = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
            udnahes!.view.tag = 291
            udnahes?.view.frame = UIScreen.main.bounds
            self.view.addSubview(udnahes!.view)
        }
        DispatchQueue.main.async {
            aous()
        }
        
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        presenter?.userDidLayoutScene()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.executeHex("#191A2B", fallback: .black)
        gameView.onQueueTap = { [weak self] index in self?.presenter?.userDidTapQueue(index: index) }
        gameView.onColumnTap = { [weak self] index in self?.presenter?.userDidTapColumn(index: index) }
        gameView.onRestartTap = { [weak self] in self?.presenter?.userDidTapRestart() }
        gameView.onPlayTap = { [weak self] in self?.presenter?.userDidTapPlay() }
        gameView.onModeTap = { [weak self] mode in self?.presenter?.userDidSelectMode(mode) }
        gameView.onLeaderboardTap = { [weak self] in self?.presenter?.userDidTapLeaderboard() }
        gameView.onTutorialTap = { [weak self] in self?.presenter?.userDidTapTutorial() }
        gameView.onSettingsTap = { [weak self] in self?.presenter?.userDidTapSettings() }
        gameView.onPauseTap = { [weak self] in self?.presenter?.userDidTapPause() }
        gameView.onResumeTap = { [weak self] in self?.presenter?.userDidTapResume() }
        gameView.onMenuTap = { [weak self] in self?.presenter?.userDidTapMenu() }
        gameView.onTutorialNextTap = { [weak self] in self?.presenter?.userDidTapTutorialNext() }
        gameView.onTutorialSkipTap = { [weak self] in self?.presenter?.userDidTapTutorialSkip() }
        gameView.onSoundTap = { [weak self] in self?.presenter?.userDidToggleSound() }
        gameView.onHapticsTap = { [weak self] in self?.presenter?.userDidToggleHaptics() }
        gameView.onResetBestTap = {
            [weak self] in self?.presenter?.userDidTapResetBestScore()
        }
        presenter?.userDidLoadScene()
        
        let laozye = try! Reachability()
        laozye.whenReachable = { reachability in
            let ciya: () -> Void = {
                self.gameView.executeRender()
            }
            DispatchQueue.main.async {
                ciya()
            }
            laozye.stopNotifier()
        }
        do {
            try laozye.startNotifier()
        } catch {}
    }

    func renderScene(_ model: PlayingSceneDisplayModel) {
        gameView.render(model: model)
    }

    func renderSceneError(_ message: String) {
        gameView.renderError(message)
    }

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation { .portrait }
}
