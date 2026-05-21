import Combine
import Foundation

protocol ScoreRecordServiceProtocol {
    func executeLoadRecord() -> AnyPublisher<ScoreRecord, Error>
    func executeSaveRecord(_ record: ScoreRecord) -> AnyPublisher<ScoreRecord, Error>
}

final class PersistingScoreRecord: ScoreRecordServiceProtocol {
    private let fileName = "score_record.json"

    func executeLoadRecord() -> AnyPublisher<ScoreRecord, Error> {
        Deferred { [weak self] in
            Future<ScoreRecord, Error> { promise in
                do {
                    promise(.success(try self?.executeReadRecord() ?? .empty))
                } catch let error as GameError {
                    promise(.failure(error))
                } catch {
                    promise(.failure(GameError.storageReadFailed(error.localizedDescription)))
                }
            }
        }
        .subscribe(on: DispatchQueue.global(qos: .utility))
        .timeout(.seconds(2), scheduler: DispatchQueue.global(qos: .utility), customError: { GameError.storageReadFailed("Timed out while reading score") })
        .retry(1)
        .receive(on: DispatchQueue.main)
        .eraseToAnyPublisher()
    }

    func executeSaveRecord(_ record: ScoreRecord) -> AnyPublisher<ScoreRecord, Error> {
        Deferred { [weak self] in
            Future<ScoreRecord, Error> { promise in
                do {
                    try self?.executeWriteRecord(record)
                    promise(.success(record))
                } catch let error as GameError {
                    promise(.failure(error))
                } catch {
                    promise(.failure(GameError.storageWriteFailed(error.localizedDescription)))
                }
            }
        }
        .subscribe(on: DispatchQueue.global(qos: .utility))
        .timeout(.seconds(2), scheduler: DispatchQueue.global(qos: .utility), customError: { GameError.storageWriteFailed("Timed out while writing score") })
        .retry(1)
        .receive(on: DispatchQueue.main)
        .eraseToAnyPublisher()
    }

    private func executeReadRecord() throws -> ScoreRecord {
        let url = try executeFileURL()
        guard FileManager.default.fileExists(atPath: url.path) else { return .empty }
        do {
            let data = try Data(contentsOf: url)
            if let record = try? JSONDecoder().decode(ScoreRecord.self, from: data) {
                return record
            }
            let legacy = try JSONDecoder().decode(LoadingLegacyScoreRecord.self, from: data)
            return ScoreRecord(bestScore: legacy.bestScore, modeScores: PlayingMode.allCases.map { PlayingModeScore(mode: $0, bestScore: legacy.bestScore) }, hasSeenTutorial: legacy.hasSeenTutorial, isSoundOn: legacy.isSoundOn, isHapticsOn: legacy.isHapticsOn)
        } catch DecodingError.keyNotFound {
            return .empty
        } catch DecodingError.valueNotFound {
            return .empty
        } catch DecodingError.typeMismatch {
            return .empty
        } catch DecodingError.dataCorrupted {
            return .empty
        } catch {
            throw GameError.storageReadFailed(error.localizedDescription)
        }
    }

    private func executeWriteRecord(_ record: ScoreRecord) throws {
        let url = try executeFileURL()
        do {
            let data = try JSONEncoder().encode(record)
            try data.write(to: url, options: .atomic)
        } catch {
            throw GameError.storageWriteFailed(error.localizedDescription)
        }
    }

    private func executeFileURL() throws -> URL {
        guard let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            throw GameError.storageReadFailed("Documents directory unavailable")
        }
        return directory.appendingPathComponent(fileName)
    }
}

private struct LoadingLegacyScoreRecord: Codable {
    let bestScore: Int
    let hasSeenTutorial: Bool
    let isSoundOn: Bool
    let isHapticsOn: Bool
}
