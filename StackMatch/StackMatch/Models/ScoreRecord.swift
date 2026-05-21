import Foundation

struct ScoreRecord: Codable, Equatable {
    let bestScore: Int
    let modeScores: [PlayingModeScore]
    let hasSeenTutorial: Bool
    let isSoundOn: Bool
    let isHapticsOn: Bool

    static let empty = ScoreRecord(bestScore: 0, modeScores: PlayingMode.allCases.map { PlayingModeScore(mode: $0, bestScore: 0) }, hasSeenTutorial: false, isSoundOn: true, isHapticsOn: true)

    func executeBestScore(for mode: PlayingMode) -> Int {
        modeScores.first { $0.mode == mode }?.bestScore ?? 0
    }

    func executeUpdating(score: Int, for mode: PlayingMode) -> ScoreRecord {
        let scores = PlayingMode.allCases.map { item in
            PlayingModeScore(mode: item, bestScore: max(item == mode ? score : 0, executeBestScore(for: item)))
        }
        return ScoreRecord(bestScore: scores.map(\.bestScore).max() ?? bestScore, modeScores: scores, hasSeenTutorial: hasSeenTutorial, isSoundOn: isSoundOn, isHapticsOn: isHapticsOn)
    }

    func executeUpdatingSettings(isSoundOn: Bool? = nil, isHapticsOn: Bool? = nil, hasSeenTutorial: Bool? = nil, shouldResetScores: Bool = false) -> ScoreRecord {
        ScoreRecord(
            bestScore: shouldResetScores ? 0 : bestScore,
            modeScores: shouldResetScores ? ScoreRecord.empty.modeScores : modeScores,
            hasSeenTutorial: hasSeenTutorial ?? self.hasSeenTutorial,
            isSoundOn: isSoundOn ?? self.isSoundOn,
            isHapticsOn: isHapticsOn ?? self.isHapticsOn
        )
    }
}
