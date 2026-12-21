import XCTest
@testable import JidkaJannada

@MainActor
final class DrawerTests: XCTestCase {
    func testShowingAPageClosesTheMenu() {
        let drawer = DrawerState()
        XCTAssertFalse(drawer.isOpen)
        drawer.open()
        XCTAssertTrue(drawer.isOpen)
        drawer.show(.settings)
        XCTAssertFalse(drawer.isOpen)
        XCTAssertEqual(drawer.destination, .settings)
    }

    func testHapticsStartOnAndPersist() {
        let suite = "DrawerTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertTrue(AppSettings(defaults: defaults).hapticsOn)
        AppSettings(defaults: defaults).setHaptics(false)
        XCTAssertFalse(AppSettings(defaults: defaults).hapticsOn)
    }

    func testAppearanceFollowsThePhoneUntilChosenAndCompletesTheThemeTask() {
        let suite = "DrawerTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        let settings = AppSettings(defaults: defaults)
        XCTAssertEqual(settings.appearance, .system)
        XCTAssertNil(settings.appearance.colorScheme)
        settings.setAppearance(.system)
        XCTAssertEqual(JourneyStore(defaults: defaults).dayData().flags, [], "No change is not a theme try")

        settings.setAppearance(.dark)
        XCTAssertEqual(defaults.object(forKey: "dark_mode") as? Bool, true)
        XCTAssertEqual(AppSettings(defaults: defaults).appearance, .dark)
        XCTAssertEqual(JourneyStore(defaults: defaults).dayData().flags, [JourneyKeys.theme])

        settings.setAppearance(.light)
        XCTAssertEqual(AppSettings(defaults: defaults).appearance, .light)
        settings.setAppearance(.system)
        XCTAssertNil(defaults.object(forKey: "dark_mode"))
    }

    func testContactLinksFillInTheSubject() {
        XCTAssertEqual(AppLinks.email(subject: "Jidka Jannada").absoluteString,
                       "mailto:hello@macneyste.com?subject=Jidka%20Jannada")
        let report = AppLinks.email(subject: "Jidka Jannada: Soo sheeg dhibaatada")
        XCTAssertEqual(URLComponents(url: report, resolvingAgainstBaseURL: false)?.queryItems?.first?.value,
                       "Jidka Jannada: Soo sheeg dhibaatada")
    }

    func testPublicLinksUseHTTPS() {
        for url in [AppLinks.website, AppLinks.privacy, AppLinks.androidApps] {
            XCTAssertEqual(url.scheme, "https")
        }
        XCTAssertTrue(AppLinks.shareText.contains(AppLinks.website.absoluteString))
    }

    func testSkylineStaysInsideItsWidthAndTouchesTheGround() {
        let size = CGSize(width: 300, height: 120)
        let bounds = MosqueSkyline.path(in: size).boundingRect
        XCTAssertGreaterThanOrEqual(bounds.minX, 0)
        XCTAssertLessThanOrEqual(bounds.maxX, size.width)
        XCTAssertEqual(bounds.maxY, size.height, accuracy: 0.5)
    }
}
