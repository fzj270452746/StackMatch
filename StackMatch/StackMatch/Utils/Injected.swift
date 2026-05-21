import Foundation

@propertyWrapper
struct Injected<T> {
    var wrappedValue: T { ResolvingInjection.resolve(T.self) }
}

enum ResolvingInjection {
    private static var factories: [ObjectIdentifier: () -> Any] = [:]

    static func register<T>(_ type: T.Type, factory: @escaping () -> T) {
        factories[ObjectIdentifier(type)] = factory
    }

    static func replace<T>(_ type: T.Type, factory: @escaping () -> T) {
        register(type, factory: factory)
    }

    static func resolve<T>(_ type: T.Type) -> T {
        guard let resolved = factories[ObjectIdentifier(type)]?() as? T else {
            preconditionFailure("Missing dependency registration for \(type)")
        }
        return resolved
    }
}

enum InjectingDependencies {
    static func executeRegistration() {
        let configurationService = LoadingGameConfiguration()
        let scoreService = PersistingScoreRecord()
        let audioService = MixingAudioGraph()
        let hapticsService = PlayingHaptics()
        let mediator = MediatingGameEvents()

        ResolvingInjection.register(GameConfigurationServiceProtocol.self) { configurationService }
        ResolvingInjection.register(ScoreRecordServiceProtocol.self) { scoreService }
        ResolvingInjection.register(AudioServiceProtocol.self) { audioService }
        ResolvingInjection.register(HapticsServiceProtocol.self) { hapticsService }
        ResolvingInjection.register(GameMediatorProtocol.self) { mediator }
    }
}
