import UIKit

protocol HapticsServiceProtocol {
    func executeImpact()
    func executeSuccess()
    func executeWarning()
}

final class PlayingHaptics: HapticsServiceProtocol {
    private let impact = UIImpactFeedbackGenerator(style: .medium)
    private let notification = UINotificationFeedbackGenerator()

    func executeImpact() { impact.impactOccurred() }
    func executeSuccess() { notification.notificationOccurred(.success) }
    func executeWarning() { notification.notificationOccurred(.warning) }
}
