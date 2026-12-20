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
    func testDuaTileOpensDuaTab() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        let dua = app.buttons["home.dua"]
        XCTAssertTrue(dua.waitForExistence(timeout: 10))
        if !dua.isHittable { app.swipeUp() }
        dua.tap()
        XCTAssertTrue(app.buttons["dua.quran"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.tabBars.buttons["Dua"].isSelected)
    }

    @MainActor
    func testHistoryStartsEmptyAndCountsTasbeehTaps() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        let history = app.buttons["home.history"]
        XCTAssertTrue(history.waitForExistence(timeout: 10))
        if !history.isHittable { app.swipeUp() }
        history.tap()
        XCTAssertTrue(app.staticTexts["history.empty"].waitForExistence(timeout: 5))

        app.navigationBars.buttons.element(boundBy: 0).tap()
        let tasbeeh = app.buttons["home.tasbeeh"]
        XCTAssertTrue(tasbeeh.waitForExistence(timeout: 5))
        if !tasbeeh.isHittable { app.swipeUp() }
        tasbeeh.tap()
        let tap = app.buttons["tasbeeh.tap"]
        XCTAssertTrue(tap.waitForExistence(timeout: 5))
        tap.tap()

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(history.waitForExistence(timeout: 5))
        if !history.isHittable { app.swipeUp() }
        history.tap()
        let today = app.descendants(matching: .any)["history.today"]
        XCTAssertTrue(today.waitForExistence(timeout: 5))
        XCTAssertTrue(today.label.contains("1"), "Today's total should include the tap: \(today.label)")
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
