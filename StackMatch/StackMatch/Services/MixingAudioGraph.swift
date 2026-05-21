import AVFoundation
import Combine
import Foundation

enum GameAudioEvent {
    case place
    case match(chain: Int)
    case fail
}

protocol AudioServiceProtocol {
    func executePrepareAudio(config: GameConfig) -> AnyPublisher<Void, Error>
    func executePlayAudio(_ event: GameAudioEvent) throws
}

final class MixingAudioGraph: AudioServiceProtocol {
    private let engine = AVAudioEngine()
    private let placeNode = AVAudioPlayerNode()
    private let matchNode = AVAudioPlayerNode()
    private let failNode = AVAudioPlayerNode()
    private let placeEqualizer = AVAudioUnitEQ(numberOfBands: 1)
    private let matchPitch = AVAudioUnitTimePitch()
    private let failEqualizer = AVAudioUnitEQ(numberOfBands: 1)
    private var buffers: [String: AVAudioPCMBuffer] = [:]
    private var isPrepared = false

    func executePrepareAudio(config: GameConfig) -> AnyPublisher<Void, Error> {
        Deferred { [weak self] in
            Future<Void, Error> { promise in
                do {
                    try self?.executeBuildGraph(config: config)
                    promise(.success(()))
                } catch let error as GameError {
                    promise(.failure(error))
                } catch {
                    promise(.failure(GameError.audioEngineFailed(error.localizedDescription)))
                }
            }
        }
        .subscribe(on: DispatchQueue.global(qos: .userInitiated))
        .timeout(.seconds(2), scheduler: DispatchQueue.global(qos: .userInitiated), customError: { GameError.audioEngineFailed("Timed out while preparing audio") })
        .retry(1)
        .receive(on: DispatchQueue.main)
        .eraseToAnyPublisher()
    }

    func executePlayAudio(_ event: GameAudioEvent) throws {
        guard isPrepared else { return }
        switch event {
        case .place:
            try executeSchedule(node: placeNode, key: "place")
        case .match(let chain):
            matchPitch.pitch = Float(chain) * 80
            try executeSchedule(node: matchNode, key: "match")
        case .fail:
            try executeSchedule(node: failNode, key: "fail")
        }
    }

    private func executeBuildGraph(config: GameConfig) throws {
        if isPrepared { return }
        try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
        try AVAudioSession.sharedInstance().setActive(true)

        [placeNode, matchNode, failNode].forEach { engine.attach($0) }
        engine.attach(placeEqualizer)
        engine.attach(matchPitch)
        engine.attach(failEqualizer)

        let format = AVAudioFormat(standardFormatWithSampleRate: config.audio.sampleRate, channels: 1)
        guard let audioFormat = format else { throw GameError.audioEngineFailed("Unable to create audio format") }
        engine.connect(placeNode, to: placeEqualizer, format: audioFormat)
        engine.connect(placeEqualizer, to: engine.mainMixerNode, format: audioFormat)
        engine.connect(matchNode, to: matchPitch, format: audioFormat)
        engine.connect(matchPitch, to: engine.mainMixerNode, format: audioFormat)
        engine.connect(failNode, to: failEqualizer, format: audioFormat)
        engine.connect(failEqualizer, to: engine.mainMixerNode, format: audioFormat)

        buffers["place"] = try executeMakeBuffer(frequency: config.audio.placeFrequency, config: config, format: audioFormat)
        buffers["match"] = try executeMakeBuffer(frequency: config.audio.matchFrequency, config: config, format: audioFormat)
        buffers["fail"] = try executeMakeBuffer(frequency: config.audio.failFrequency, config: config, format: audioFormat)

        try engine.start()
        isPrepared = true
    }

    private func executeMakeBuffer(frequency: Double, config: GameConfig, format: AVAudioFormat) throws -> AVAudioPCMBuffer {
        let frameCount = AVAudioFrameCount(config.audio.sampleRate * config.audio.duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount), let channel = buffer.floatChannelData?[0] else {
            throw GameError.audioEngineFailed("Unable to create audio buffer")
        }
        buffer.frameLength = frameCount
        for index in 0..<Int(frameCount) {
            let progress = Double(index) / Double(frameCount)
            let envelope = Float(1 - progress)
            channel[index] = sin(Float(2 * Double.pi * frequency * progress * config.audio.duration)) * envelope * 0.28
        }
        return buffer
    }

    private func executeSchedule(node: AVAudioPlayerNode, key: String) throws {
        guard let buffer = buffers[key] else { throw GameError.audioEngineFailed("Missing audio buffer: \(key)") }
        node.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
        if !node.isPlaying { node.play() }
    }
}
