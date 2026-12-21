import XCTest

final class DrawerUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testEveryTabHasTheMenuAndItCloses() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        for tab in ["Hoyga", "Salaad", "Quraan", "Dua", "Magacyada Alle"] {
            app.tabBars.buttons[tab].tap()
            XCTAssertTrue(app.buttons["drawer.open"].waitForExistence(timeout: 10), "Missing menu on \(tab)")
        }

        app.buttons["drawer.open"].tap()
        XCTAssertTrue(app.buttons["drawer.location"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["drawer.version"].exists)
        app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        XCTAssertTrue(app.buttons["drawer.location"].waitForNonExistence(timeout: 5))
    }

    @MainActor
    func testChoosingACityUpdatesTheMenu() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.buttons["drawer.open"].tap()
        let location = app.buttons["drawer.location"]
        XCTAssertTrue(location.waitForExistence(timeout: 5))
        XCTAssertTrue(location.label.contains("Muqdisho"), location.label)
        location.tap()

        let hargeysa = app.buttons["location.hargeysa"]
        XCTAssertTrue(hargeysa.waitForExistence(timeout: 5))
        hargeysa.tap()
        app.buttons["drawer.page.close"].tap()

        app.buttons["drawer.open"].tap()
        XCTAssertTrue(location.waitForExistence(timeout: 5))
        XCTAssertTrue(location.label.contains("Hargeysa"), location.label)
    }
}
