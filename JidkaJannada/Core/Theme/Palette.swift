import SwiftUI
import UIKit

/// Deep green, cream and gold palette from the Android theme (core/ui/theme/Color.kt),
/// with the same light and dark values.
enum Palette {
    static let creamPanel = adaptive(light: 0xF8F2E6, dark: 0x0F1512)
    static let cardCream = adaptive(light: 0xFCF9F2, dark: 0x18211C)
    static let sand = adaptive(light: 0xEFE3CB, dark: 0x263129)
    static let green = adaptive(light: 0x0E5236, dark: 0x3A9A6E)
    static let greenLight = Color(rgb: 0x4E9A74)
    static let greenDeep = Color(rgb: 0x063522)
    static let sun = Color(rgb: 0xF2C14E)
    static let brownInk = adaptive(light: 0x2F2418, dark: 0xF1EADB)
    static let brownMid = adaptive(light: 0x7A5A38, dark: 0xC2AE8C)
    static let line = adaptive(light: 0xE6D6B8, dark: 0x334038)
    static let skyline = adaptive(light: 0xE2CFAA, dark: 0x26352C)
    static let errorRed = adaptive(light: 0xB3261E, dark: 0xF2877F)
    static let jarGold = Color(rgb: 0xE0A526)

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(rgb: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

extension UIColor {
    /// Creates an opaque colour from a 0xRRGGBB value.
    convenience init(rgb: UInt32) {
        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: 1
        )
    }
}

extension Color {
    init(rgb: UInt32) {
        self.init(uiColor: UIColor(rgb: rgb))
    }
}
