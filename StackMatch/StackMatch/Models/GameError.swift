import Foundation

enum GameError: LocalizedError {
    case missingConfigurationResource(String)
    case invalidConfigurationData(String)
    case invalidMove(String)
    case invalidStateTransition(from: GameState, to: GameState)
    case storageWriteFailed(String)
    case storageReadFailed(String)
    case audioEngineFailed(String)

    var errorDescription: String? {
        switch self {
        case .missingConfigurationResource(let name): return "Missing configuration resource: \(name)."
        case .invalidConfigurationData(let reason): return "Invalid configuration data: \(reason)."
        case .invalidMove(let reason): return "Invalid move: \(reason)."
        case .invalidStateTransition(let from, let to): return "Invalid state transition from \(from) to \(to)."
        case .storageWriteFailed(let reason): return "Storage write failed: \(reason)."
        case .storageReadFailed(let reason): return "Storage read failed: \(reason)."
        case .audioEngineFailed(let reason): return "Audio engine failed: \(reason)."
        }
    }
}
