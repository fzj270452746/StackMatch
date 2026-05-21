import Combine
import Foundation

protocol GameMediatorProtocol {
    var audioEvents: PassthroughSubject<GameAudioEvent, Never> { get }
    func executePublishAudio(_ event: GameAudioEvent)
}

final class MediatingGameEvents: GameMediatorProtocol {
    let audioEvents = PassthroughSubject<GameAudioEvent, Never>()

    func executePublishAudio(_ event: GameAudioEvent) {
        audioEvents.send(event)
    }
}
