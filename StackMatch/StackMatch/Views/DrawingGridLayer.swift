import UIKit

final class DrawingGridLayer: CALayer {
    var columns: Int = 0
    var rows: Int = 0
    var gap: CGFloat = 0
    var cellColor = UIColor.white.withAlphaComponent(0.08).cgColor
    var dangerColor = UIColor.red.withAlphaComponent(0.2).cgColor
    var isDanger = false

    override init() {
        super.init()
        contentsScale = UIScreen.main.scale
        needsDisplayOnBoundsChange = true
    }

    override init(layer: Any) {
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) { nil }

    override func draw(in ctx: CGContext) {
        guard columns > 0, rows > 0 else { return }
        let cellSide = (bounds.width - CGFloat(columns - 1) * gap) / CGFloat(columns)
        let panel = bounds.insetBy(dx: -gap * 1.2, dy: -gap * 1.2)
        let panelPath = UIBezierPath(roundedRect: panel, cornerRadius: cellSide * 0.28)
        ctx.addPath(panelPath.cgPath)
        ctx.setFillColor(UIColor.white.withAlphaComponent(0.055).cgColor)
        ctx.fillPath()
        ctx.addPath(panelPath.cgPath)
        ctx.setStrokeColor(UIColor.white.withAlphaComponent(0.10).cgColor)
        ctx.setLineWidth(1)
        ctx.strokePath()

        for column in 0..<columns {
            for row in 0..<rows {
                let x = CGFloat(column) * (cellSide + gap)
                let y = bounds.height - CGFloat(row + 1) * cellSide - CGFloat(row) * gap
                let rect = CGRect(x: x, y: y, width: cellSide, height: cellSide)
                let path = UIBezierPath(roundedRect: rect, cornerRadius: cellSide * 0.18)
                ctx.addPath(path.cgPath)
                ctx.setFillColor(isDanger ? dangerColor : cellColor)
                ctx.fillPath()
                ctx.addPath(path.cgPath)
                ctx.setStrokeColor(UIColor.white.withAlphaComponent(0.055).cgColor)
                ctx.setLineWidth(1)
                ctx.strokePath()
            }
        }
    }
}
