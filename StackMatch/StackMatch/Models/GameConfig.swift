import Foundation
import CoreGraphics

struct GameConfig: Codable {
    let gridColumns: Int
    let gridRows: Int
    let queueSize: Int
    let matchLength: Int
    let baseScore: Int
    let chainMultiplier: Int
    let initialColorCount: Int
    let middleScoreThreshold: Int
    let lateScoreThreshold: Int
    let dangerOccupiedCount: Int
    let wildChance: Double
    let obstacleMinCount: Int
    let obstacleMaxCount: Int
    let obstacleSpawnEveryMoves: Int
    let obstacleSpawnCount: Int
    let timedDurationSeconds: Int
    let colors: [String: String]
    let layout: GameLayoutConfig
    let animation: GameAnimationConfig
    let audio: GameAudioConfig

    static var fallback: GameConfig {
        GameConfig(
            gridColumns: 5,
            gridRows: 5,
            queueSize: 3,
            matchLength: 3,
            baseScore: 10,
            chainMultiplier: 2,
            initialColorCount: 7,
            middleScoreThreshold: 200,
            lateScoreThreshold: 500,
            dangerOccupiedCount: 21,
            wildChance: 0.08,
            obstacleMinCount: 3,
            obstacleMaxCount: 6,
            obstacleSpawnEveryMoves: 5,
            obstacleSpawnCount: 1,
            timedDurationSeconds: 90,
            colors: ["ruby": "#FF416C", "cobalt": "#4776E6", "emerald": "#38EF7D", "amber": "#F6D365", "violet": "#8E2DE2", "cyan": "#22D3EE", "orange": "#FB923C"],
            layout: GameLayoutConfig(screenPadding: 18, gridGap: 6, blockCornerRadius: 10, queueGap: 16, hudTopInset: 58, messageTopInset: 112, queueBottomInset: 84),
            animation: GameAnimationConfig(placeDuration: 0.18, removeDuration: 0.24, pulseDuration: 0.16, frameRate: 60),
            audio: GameAudioConfig(sampleRate: 44100, placeFrequency: 440, matchFrequency: 660, failFrequency: 180, duration: 0.08)
        )
    }
}

struct GameLayoutConfig: Codable {
    let screenPadding: CGFloat
    let gridGap: CGFloat
    let blockCornerRadius: CGFloat
    let queueGap: CGFloat
    let hudTopInset: CGFloat
    let messageTopInset: CGFloat
    let queueBottomInset: CGFloat
}

struct GameAnimationConfig: Codable {
    let placeDuration: CFTimeInterval
    let removeDuration: CFTimeInterval
    let pulseDuration: CFTimeInterval
    let frameRate: Int
}

struct GameAudioConfig: Codable {
    let sampleRate: Double
    let placeFrequency: Double
    let matchFrequency: Double
    let failFrequency: Double
    let duration: Double
}
