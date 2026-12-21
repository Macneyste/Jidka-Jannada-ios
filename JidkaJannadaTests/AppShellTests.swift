import UIKit
import XCTest
@testable import JidkaJannada

final class AppShellTests: XCTestCase {
    func testTabsMatchAndroidOrderAndSomaliLabels() {
        XCTAssertEqual(AppTab.allCases, [.home, .prayer, .quran, .dua, .names])
        XCTAssertEqual(AppTab.allCases.map(\.title), ["Hoyga", "Salaad", "Quraan", "Dua", "Magacyada Alle"])
    }

    func testTabBarIsDarkGreenWithGoldAndMintItems() {
        let bar = AppBars.tabBarAppearance()
        XCTAssertNotNil(bar.backgroundImage)
        for item in [bar.stackedLayoutAppearance, bar.inlineLayoutAppearance, bar.compactInlineLayoutAppearance] {
            XCTAssertEqual(item.normal.iconColor, UIColor(rgb: 0xCDB57A))
            XCTAssertEqual(item.selected.iconColor, UIColor(rgb: 0x3DDB9A))
            XCTAssertEqual(item.selected.titleTextAttributes[.foregroundColor] as? UIColor, UIColor(rgb: 0x3DDB9A))
        }
    }

    func testRGBInitializerDecodesComponents() {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        XCTAssertTrue(UIColor(rgb: 0x0E5236).getRed(&red, green: &green, blue: &blue, alpha: &alpha))
        XCTAssertEqual(red * 255, 0x0E, accuracy: 0.01)
        XCTAssertEqual(green * 255, 0x52, accuracy: 0.01)
        XCTAssertEqual(blue * 255, 0x36, accuracy: 0.01)
        XCTAssertEqual(alpha, 1)
    }
}
