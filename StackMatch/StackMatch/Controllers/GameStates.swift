import Foundation

protocol GameStateProtocol: AnyObject {
    var state: GameState { get }
    func enter()
    func exit()
    func update(deltaTime: TimeInterval)
}

final class EnteringMenuState: GameStateProtocol {
    let state: GameState = .enteringMenu
    func enter() {}
    func exit() {}
    func update(deltaTime: TimeInterval) {}
}

final class PlayingActiveState: GameStateProtocol {
    let state: GameState = .playingActive
    func enter() {}
    func exit() {}
    func update(deltaTime: TimeInterval) {}
}

final class ResolvingMatchState: GameStateProtocol {
    let state: GameState
    init(chain: Int) { state = .resolvingMatch(chain: chain) }
    func enter() {}
    func exit() {}
    func update(deltaTime: TimeInterval) {}
}

final class PausingGameState: GameStateProtocol {
    let state: GameState = .pausingGame
    func enter() {}
    func exit() {}
    func update(deltaTime: TimeInterval) {}
}

final class EndingGameState: GameStateProtocol {
    let state: GameState
    init(score: Int) { state = .endingGame(score: score) }
    func enter() {}
    func exit() {}
    func update(deltaTime: TimeInterval) {}
}
