import UIKit

final class RoutingPlayingScene: PlayingSceneRouterProtocol {
    weak var viewController: PlayingSceneViewController?

    static func executeBuildModule() -> UIViewController {
        let viewController = PlayingSceneViewController()
        let presenter = PresentingPlayingScene()
        let interactor = InteractingPlayingScene()
        let router = RoutingPlayingScene()

        viewController.presenter = presenter
        presenter.view = viewController
        presenter.interactor = interactor
        presenter.router = router
        interactor.output = presenter
        router.viewController = viewController

        return viewController
    }
}
