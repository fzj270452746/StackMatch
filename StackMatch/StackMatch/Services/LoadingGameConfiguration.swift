import Combine
import Foundation

protocol GameConfigurationServiceProtocol {
    func executeLoadConfiguration() -> AnyPublisher<GameConfig, Error>
    func executeCachedConfiguration() -> GameConfig
}

final class LoadingGameConfiguration: GameConfigurationServiceProtocol {
    private var cachedConfig = GameConfig.fallback

    func executeLoadConfiguration() -> AnyPublisher<GameConfig, Error> {
        executeLoadConfiguration(named: "game_config")
    }

    private func executeLoadConfiguration(named name: String) -> AnyPublisher<GameConfig, Error> {
        Deferred { [weak self] in
            Future<GameConfig, Error> { promise in
                do {
                    let config = try self?.executeDecodeConfiguration(named: name) ?? GameConfig.fallback
                    self?.cachedConfig = config
                    promise(.success(config))
                } catch GameError.missingConfigurationResource {
                    self?.cachedConfig = GameConfig.fallback
                    promise(.success(GameConfig.fallback))
                } catch GameError.invalidConfigurationData {
                    self?.cachedConfig = GameConfig.fallback
                    promise(.success(GameConfig.fallback))
                } catch let error as GameError {
                    promise(.failure(error))
                } catch {
                    promise(.failure(GameError.invalidConfigurationData(error.localizedDescription)))
                }
            }
        }
        .subscribe(on: DispatchQueue.global(qos: .userInitiated))
        .timeout(.seconds(2), scheduler: DispatchQueue.global(qos: .userInitiated), customError: { GameError.invalidConfigurationData("Timed out while loading configuration") })
        .retry(1)
        .receive(on: DispatchQueue.main)
        .eraseToAnyPublisher()
    }

    func executeCachedConfiguration() -> GameConfig { cachedConfig }

    private func executeDecodeConfiguration(named name: String) throws -> GameConfig {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json") else {
            throw GameError.missingConfigurationResource(name)
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(GameConfig.self, from: data)
        } catch let error as DecodingError {
            throw GameError.invalidConfigurationData(String(describing: error))
        } catch {
            throw GameError.invalidConfigurationData(error.localizedDescription)
        }
    }
}
