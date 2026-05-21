import UIKit

final class DrawingHudLayer: CALayer {
    private let topCardLayer = CALayer()
    private let messageCardLayer = CALayer()
    private let titleLayer = CATextLayer()
    private let scoreLayer = CATextLayer()
    private let bestLayer = CATextLayer()
    private let messageLayer = CATextLayer()
    private let restartButtonLayer = CALayer()
    private let restartLayer = CATextLayer()

    override init() {
        super.init()
        [topCardLayer, messageCardLayer, restartButtonLayer].forEach {
            $0.backgroundColor = UIColor.white.withAlphaComponent(0.10).cgColor
            $0.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
            $0.borderWidth = 1
            addSublayer($0)
        }
        [titleLayer, scoreLayer, bestLayer, messageLayer, restartLayer].forEach {
            $0.contentsScale = UIScreen.main.scale
            $0.alignmentMode = .center
            $0.foregroundColor = UIColor.white.cgColor
            addSublayer($0)
        }
        titleLayer.fontSize = 21
        titleLayer.font = UIFont.systemFont(ofSize: 21, weight: .heavy)
        scoreLayer.fontSize = 16
        scoreLayer.font = UIFont.monospacedDigitSystemFont(ofSize: 16, weight: .bold)
        bestLayer.fontSize = 12
        bestLayer.font = UIFont.monospacedDigitSystemFont(ofSize: 12, weight: .semibold)
        messageLayer.fontSize = 14
        messageLayer.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        messageLayer.foregroundColor = UIColor.white.withAlphaComponent(0.82).cgColor
        restartLayer.fontSize = 18
        restartLayer.font = UIFont.systemFont(ofSize: 18, weight: .bold)
    }

    override init(layer: Any) {
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) { nil }

    func render(model: PlayingSceneDisplayModel, restartFrame: CGRect, topInset: CGFloat) {
        titleLayer.string = model.timerText.map { "\(model.modeText) · \($0)" } ?? model.modeText
        scoreLayer.string = model.scoreText
        bestLayer.string = model.bestText
        messageLayer.string = model.messageText
        restartLayer.string = model.isRestartVisible ? "Play Again" : ""
        restartLayer.isHidden = !model.isRestartVisible
        restartButtonLayer.isHidden = !model.isRestartVisible

        topCardLayer.frame = CGRect(x: 16, y: topInset, width: bounds.width - 32, height: 58)
        topCardLayer.cornerRadius = 18
        topCardLayer.shadowColor = UIColor.black.cgColor
        topCardLayer.shadowOpacity = 0.16
        topCardLayer.shadowRadius = 14
        topCardLayer.shadowOffset = CGSize(width: 0, height: 8)

        titleLayer.frame = CGRect(x: 28, y: topInset + 8, width: bounds.width - 56, height: 24)
        scoreLayer.frame = CGRect(x: 28, y: topInset + 33, width: (bounds.width - 56) / 2, height: 20)
        bestLayer.frame = CGRect(x: bounds.midX, y: topInset + 36, width: (bounds.width - 56) / 2, height: 16)

        messageCardLayer.frame = CGRect(x: 34, y: topInset + 68, width: bounds.width - 68, height: 32)
        messageCardLayer.cornerRadius = 16
        messageLayer.frame = messageCardLayer.frame.insetBy(dx: 14, dy: 7)

        restartButtonLayer.frame = restartFrame
        restartButtonLayer.cornerRadius = 14
        restartButtonLayer.backgroundColor = UIColor.systemPink.withAlphaComponent(0.84).cgColor
        restartButtonLayer.shadowColor = UIColor.systemPink.cgColor
        restartButtonLayer.shadowOpacity = 0.26
        restartButtonLayer.shadowRadius = 14
        restartButtonLayer.shadowOffset = CGSize(width: 0, height: 8)
        restartLayer.frame = CGRect(x: restartFrame.minX, y: restartFrame.minY + 11, width: restartFrame.width, height: 22)
    }
}
