import XCTest

final class LaunchUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testLaunchShowsAllTabs() {
        let app = XCUIApplication()
        app.launch()
        for label in ["Hoyga", "Salaad", "Quraan", "Dua", "Magacyada Alle"] {
            XCTAssertTrue(app.tabBars.buttons[label].waitForExistence(timeout: 10), "Missing tab \(label)")
        }
    }
}
