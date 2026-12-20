import XCTest

final class HomeUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testHomeShowsPrayerCardAndOpensQibla() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        XCTAssertTrue(app.buttons["home.prayer"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["home.continue"].exists)
        app.buttons["home.qibla"].tap()
        XCTAssertTrue(app.staticTexts["qibla.bearing"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testPrayerCardOpensPrayerTab() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        let card = app.buttons["home.prayer"]
        XCTAssertTrue(card.waitForExistence(timeout: 10))
        card.tap()
        XCTAssertTrue(app.staticTexts["prayer.countdown"].waitForExistence(timeout: 5))
    }
}
