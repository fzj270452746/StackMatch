import UIKit

final class DrawingBlockLayer: CALayer {
    private static let obstacleImage = UIImage(named: "stack-mou")

    var blockColor = UIColor.white.cgColor
    var cornerRadiusValue: CGFloat = 0
    var isWild = false
    var isObstacle = false

    override init() {
        super.init()
        contentsScale = UIScreen.main.scale
        needsDisplayOnBoundsChange = true
    }

    override init(layer: Any) {
        super.init(layer: layer)
        if let layer = layer as? DrawingBlockLayer {
            blockColor = layer.blockColor
            cornerRadiusValue = layer.cornerRadiusValue
            isWild = layer.isWild
            isObstacle = layer.isObstacle
        }
    }

    required init?(coder: NSCoder) { nil }

    override func draw(in ctx: CGContext) {
        let rect = bounds.insetBy(dx: bounds.width * 0.08, dy: bounds.height * 0.08)
        let path = UIBezierPath(roundedRect: rect, cornerRadius: cornerRadiusValue)
        let baseColor = isObstacle ? UIColor(white: 0.32, alpha: 1) : UIColor(cgColor: blockColor)
        let topColor = baseColor.withAlphaComponent(0.96)
        let bottomColor = baseColor.withAlphaComponent(0.70)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let gradient = CGGradient(colorsSpace: colorSpace, colors: [topColor.cgColor, bottomColor.cgColor] as CFArray, locations: [0, 1])

        ctx.saveGState()
        ctx.addPath(path.cgPath)
        ctx.clip()
        if let gradient = gradient {
            ctx.drawLinearGradient(gradient, start: CGPoint(x: rect.midX, y: rect.minY), end: CGPoint(x: rect.midX, y: rect.maxY), options: [])
        } else {
            ctx.setFillColor(blockColor)
            ctx.fillPath()
        }
        ctx.restoreGState()

        ctx.addPath(path.cgPath)
        ctx.setStrokeColor(UIColor.white.withAlphaComponent(0.24).cgColor)
        ctx.setLineWidth(max(1, bounds.width * 0.025))
        ctx.strokePath()

        if isObstacle {
            if let obstacleImage = Self.obstacleImage, let cgImage = obstacleImage.cgImage {
                let imageArea = CGRect(
                    x: rect.minX + rect.width * 0.24,
                    y: rect.minY + rect.height * 0.30,
                    width: rect.width * 0.52,
                    height: rect.height * 0.58
                )
                let imageFrame = executeAspectFitFrame(
                    for: obstacleImage.size,
                    inside: imageArea
                )
                ctx.saveGState()
                ctx.translateBy(x: 0, y: bounds.height)
                ctx.scaleBy(x: 1, y: -1)
                let drawingFrame = CGRect(
                    x: imageFrame.minX,
                    y: bounds.height - imageFrame.maxY,
                    width: imageFrame.width,
                    height: imageFrame.height
                )
                ctx.draw(cgImage, in: drawingFrame)
                ctx.restoreGState()
            }
        } else if isWild {
            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = .center
            let text = "★" as NSString
            text.draw(in: CGRect(x: 0, y: bounds.midY - bounds.width * 0.19, width: bounds.width, height: bounds.width * 0.38), withAttributes: [.font: UIFont.systemFont(ofSize: bounds.width * 0.34, weight: .black), .foregroundColor: UIColor.white, .paragraphStyle: paragraph])
        }

        let shine = rect.insetBy(dx: rect.width * 0.18, dy: rect.height * 0.18)
        let shinePath = UIBezierPath(roundedRect: CGRect(x: shine.minX, y: shine.minY, width: shine.width, height: shine.height * 0.36), cornerRadius: shine.height * 0.18)
        ctx.addPath(shinePath.cgPath)
        ctx.setFillColor(UIColor.white.withAlphaComponent(0.28).cgColor)
        ctx.fillPath()
    }

    private func executeAspectFitFrame(for imageSize: CGSize, inside rect: CGRect) -> CGRect {
        guard imageSize.width > 0, imageSize.height > 0 else { return rect }

        let scale = min(rect.width / imageSize.width, rect.height / imageSize.height)
        let size = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
        return CGRect(
            x: rect.midX - size.width / 2,
            y: rect.midY - size.height / 2,
            width: size.width,
            height: size.height
        )
    }

    func animatePlacement(duration: CFTimeInterval) {
        let scale = CABasicAnimation(keyPath: "transform.scale")
        scale.fromValue = 0.72
        scale.toValue = 1
        scale.duration = duration
        scale.timingFunction = CAMediaTimingFunction(name: .easeOut)
        add(scale, forKey: "placeScale")
    }

    func animateRemoval(duration: CFTimeInterval) {
        let fade = CABasicAnimation(keyPath: "opacity")
        fade.fromValue = 1
        fade.toValue = 0
        fade.duration = duration
        fade.timingFunction = CAMediaTimingFunction(name: .easeIn)
        add(fade, forKey: "removeFade")
    }
}
