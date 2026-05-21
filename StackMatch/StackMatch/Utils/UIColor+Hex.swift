import UIKit

extension UIColor {
    static func executeHex(_ value: String, fallback: UIColor) -> UIColor {
        var hex = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if hex.hasPrefix("#") { hex.removeFirst() }
        guard hex.count == 6, let integer = Int(hex, radix: 16) else { return fallback }
        let red = CGFloat((integer >> 16) & 0xFF) / CGFloat(0xFF)
        let green = CGFloat((integer >> 8) & 0xFF) / CGFloat(0xFF)
        let blue = CGFloat(integer & 0xFF) / CGFloat(0xFF)
        return UIColor(red: red, green: green, blue: blue, alpha: 1)
    }
}
