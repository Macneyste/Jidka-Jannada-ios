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

    @MainActor
    func testAboutShowsBundledLicence() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        let about = app.buttons["home.about"]
        XCTAssertTrue(about.waitForExistence(timeout: 10))
        about.tap()

        let link = app.buttons["about.license.OFL-Amiri"]
        var swipes = 0
        while !link.exists && swipes < 6 {
            app.swipeUp()
            swipes += 1
        }
        XCTAssertTrue(link.waitForExistence(timeout: 5))
        link.tap()
        let text = app.staticTexts["about.licenseText"]
        XCTAssertTrue(text.waitForExistence(timeout: 5))
        XCTAssertTrue(text.label.contains("SIL OPEN FONT LICENSE"))
    }
}
