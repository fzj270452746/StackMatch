import Foundation
import CoreGraphics

enum GameState: Equatable {
    case enteringMenu
    case playingActive
    case resolvingMatch(chain: Int)
    case pausingGame
    case endingGame(score: Int)
}

enum BlockColor: String, Codable, CaseIterable, Equatable {
    case ruby
    case cobalt
    case emerald
    case amber
    case violet
    case cyan
    case orange
}

struct PlayingBlock: Codable, Equatable {
    let id: UUID
    let color: BlockColor
    let isWild: Bool
    let isObstacle: Bool
}

struct GridCoordinate: Codable, Hashable {
    let column: Int
    let row: Int
}

struct QueuedBlock: Codable, Equatable {
    let id: UUID
    let color: BlockColor
    let isWild: Bool
}

struct GameSnapshot: Equatable {
    let state: GameState
    let score: Int
    let bestScore: Int
    let mode: PlayingMode
    let remainingSeconds: Int?
    let leaderboard: [PlayingModeScore]
    let grid: [GridCoordinate: PlayingBlock]
    let queue: [QueuedBlock]
    let removed: Set<GridCoordinate>
    let message: String
    let isDanger: Bool
}

struct PlayingSceneDisplayModel: Equatable {
    let screen: PlayingScreen
    let title: String
    let scoreText: String
    let bestText: String
    let modeText: String
    let timerText: String?
    let leaderboard: [PlayingModeScore]
    let messageText: String
    let cells: [DrawingCellModel]
    let queue: [DrawingQueueModel]
    let isRestartVisible: Bool
    let isDanger: Bool
    let isSoundOn: Bool
    let isHapticsOn: Bool
    let tutorialPage: Int?
}

enum PlayingScreen: Equatable {
    case menu
    case modeSelect
    case leaderboard
    case tutorial
    case settings
    case game
    case paused
    case gameOver
}

enum PlayingMode: String, Codable, CaseIterable, Equatable {
    case classic
    case obstacle
    case timed

    var title: String {
        switch self {
        case .classic: return "Classic Mode"
        case .obstacle: return "Obstacle Mode"
        case .timed: return "Timed Challenge"
        }
    }

    var subtitle: String {
        switch self {
        case .classic: return "7-color strategy, no pressure"
        case .obstacle: return "Random obstacles keep occupying cells"
        case .timed: return "Score as high as possible before time runs out"
        }
    }
}

struct PlayingModeScore: Codable, Equatable {
    let mode: PlayingMode
    let bestScore: Int
}

struct DrawingCellModel: Equatable {
    let coordinate: GridCoordinate
    let color: BlockColor
    let isRemoving: Bool
    let isWild: Bool
    let isObstacle: Bool
}

struct DrawingQueueModel: Equatable {
    let index: Int
    let color: BlockColor
    let isWild: Bool
}
