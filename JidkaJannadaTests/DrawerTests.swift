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

    func testSkylineStaysInsideItsWidthAndTouchesTheGround() {
        let size = CGSize(width: 300, height: 120)
        let bounds = MosqueSkyline.path(in: size).boundingRect
        XCTAssertGreaterThanOrEqual(bounds.minX, 0)
        XCTAssertLessThanOrEqual(bounds.maxX, size.width)
        XCTAssertEqual(bounds.maxY, size.height, accuracy: 0.5)
    }
}
