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
        for row in ["mosques", "share", "calendar", "email", "report", "suggest", "about", "rate", "invite", "privacy", "website", "androidApps"] {
            XCTAssertTrue(app.buttons["drawer.\(row)"].exists, "Missing menu row \(row)")
        }
        app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        XCTAssertTrue(app.buttons["drawer.location"].waitForNonExistence(timeout: 5))
    }

    @MainActor
    func testDarkModeSwitchTurnsOn() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        XCUIDevice.shared.appearance = .light
        app.launch()

        app.buttons["drawer.open"].tap()
        let dark = app.switches["drawer.dark"]
        XCTAssertTrue(dark.waitForExistence(timeout: 5))
        XCTAssertEqual(dark.value as? String, "0")
        dark.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        let on = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == '1'"), object: dark)
        XCTAssertEqual(XCTWaiter().wait(for: [on], timeout: 5), .completed)
    }

    @MainActor
    func testLanguageChangesAtOnce() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.buttons["drawer.open"].tap()
        let row = app.buttons["drawer.language"]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()
        let english = app.buttons["language.en"]
        XCTAssertTrue(english.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["language.so"].isSelected)
        english.tap()
        XCTAssertTrue(app.navigationBars["Choose language"].waitForExistence(timeout: 5))
        app.buttons["language.ar"].tap()
        XCTAssertTrue(app.buttons["language.ar"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["language.ar"].isSelected)
        app.buttons["drawer.page.close"].tap()

        XCTAssertTrue(app.tabBars.buttons["الرئيسية"].waitForExistence(timeout: 5))
        let first = app.buttons["home.adhkar"], second = app.buttons["home.qibla"]
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        XCTAssertGreaterThan(first.frame.midX, second.frame.midX, "Arabic starts on the right")
    }

    /// Search results depend on the network, so only the page and its place are checked.
    @MainActor
    func testMosquePageUsesTheChosenPlace() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.buttons["drawer.open"].tap()
        let mosques = app.buttons["drawer.mosques"]
        XCTAssertTrue(mosques.waitForExistence(timeout: 5))
        mosques.tap()
        let place = app.buttons["mosque.place"]
        XCTAssertTrue(place.waitForExistence(timeout: 5))
        XCTAssertTrue(place.label.contains("Muqdisho"), place.label)
    }

    /// The add button is not tapped: that opens the calendar permission prompt.
    @MainActor
    func testCalendarPageOffersSevenDays() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.buttons["drawer.open"].tap()
        let calendar = app.buttons["drawer.calendar"]
        XCTAssertTrue(calendar.waitForExistence(timeout: 5))
        calendar.tap()
        let add = app.buttons["calendar.add"]
        XCTAssertTrue(add.waitForExistence(timeout: 5))
        app.buttons["7 maalmood"].tap()
        XCTAssertTrue(add.isEnabled)
        XCTAssertTrue(add.label.contains("salaadood"), add.label)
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
