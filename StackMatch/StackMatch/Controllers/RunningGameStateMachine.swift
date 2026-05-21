import Foundation

final class RunningGameStateMachine {
    private(set) var currentState: GameState = .enteringMenu
    private var currentObject: GameStateProtocol = EnteringMenuState()
    var onStateChanged: ((GameState) -> Void)?

    func transition(to newState: GameState) throws {
        guard canTransition(from: currentState, to: newState) else {
            throw GameError.invalidStateTransition(from: currentState, to: newState)
        }
        currentObject.exit()
        currentState = newState
        currentObject = executeMakeStateObject(for: newState)
        currentObject.enter()
        onStateChanged?(newState)
    }

    func executeUpdate(deltaTime: TimeInterval) {
        currentObject.update(deltaTime: deltaTime)
    }

    private func canTransition(from oldState: GameState, to newState: GameState) -> Bool {
        switch (oldState, newState) {
        case (.enteringMenu, .playingActive): return true
        case (.enteringMenu, .enteringMenu): return true
        case (.playingActive, .resolvingMatch): return true
        case (.playingActive, .pausingGame): return true
        case (.playingActive, .endingGame): return true
        case (.resolvingMatch, .playingActive): return true
        case (.resolvingMatch, .endingGame): return true
        case (.pausingGame, .playingActive): return true
        case (.pausingGame, .endingGame): return true
        case (.endingGame, .playingActive): return true
        case (.enteringMenu, .pausingGame): return false
        case (.playingActive, .playingActive): return true
        default: return false
        }
    }

    private func executeMakeStateObject(for state: GameState) -> GameStateProtocol {
        switch state {
        case .enteringMenu: return EnteringMenuState()
        case .playingActive: return PlayingActiveState()
        case .resolvingMatch(let chain): return ResolvingMatchState(chain: chain)
        case .pausingGame: return PausingGameState()
        case .endingGame(let score): return EndingGameState(score: score)
        }
    }
}
