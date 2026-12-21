import SwiftUI
import UIKit

/// Colours of the system bars (Android: navigation/PremiumNavBar.kt).
/// The tab bar stays the native one, so VoiceOver, iPad and landscape layouts keep working.
enum AppBars {
    static let barTop = UIColor(rgb: 0x00281C)
    static let barBottom = UIColor(rgb: 0x001B14)
    static let topLine = UIColor(rgb: 0xD4AF37).withAlphaComponent(1.0 / 3)
    static let idle = UIColor(rgb: 0xCDB57A)
    static let active = UIColor(rgb: 0x3DDB9A)

    @MainActor
    static func apply() {
        let tabBar = tabBarAppearance()
        UITabBar.appearance().standardAppearance = tabBar
        UITabBar.appearance().scrollEdgeAppearance = tabBar
        // Page titles are green, as on Android.
        UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: UIColor(Palette.green)]
    }

    static func tabBarAppearance() -> UITabBarAppearance {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = barBottom
        appearance.backgroundImage = gradient()
        appearance.backgroundImageContentMode = .scaleToFill
        appearance.shadowColor = topLine

        let item = UITabBarItemAppearance()
        item.normal.iconColor = idle
        item.normal.titleTextAttributes = [.foregroundColor: idle]
        item.selected.iconColor = active
        item.selected.titleTextAttributes = [.foregroundColor: active]
        appearance.stackedLayoutAppearance = item
        appearance.inlineLayoutAppearance = item
        appearance.compactInlineLayoutAppearance = item
        return appearance
    }

    private static func gradient() -> UIImage {
        let size = CGSize(width: 1, height: 64)
        return UIGraphicsImageRenderer(size: size).image { context in
            let colors = [barTop.cgColor, barBottom.cgColor] as CFArray
            guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) else { return }
            context.cgContext.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: size.height), options: [])
        }
    }
}
