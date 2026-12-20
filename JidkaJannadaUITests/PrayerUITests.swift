import XCTest

final class PrayerUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testPrayerTabShowsTimesAndCountdown() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.tabBars.buttons["Salaad"].tap()
        XCTAssertTrue(app.staticTexts["prayer.countdown"].waitForExistence(timeout: 10))
        for key in ["subax", "sunrise", "duhur", "casar", "maghrib", "cishe"] {
            XCTAssertTrue(app.descendants(matching: .any)["prayer.\(key)"].waitForExistence(timeout: 5), "Missing \(key)")
        }
    }

    /// The reminders switch starts off; turning it on is left to manual testing because it opens the permission prompt.
    @MainActor
    func testRemindersSwitchStartsOff() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.tabBars.buttons["Salaad"].tap()
        let toggle = app.switches["prayer.reminders"]
        var swipes = 0
        while !toggle.exists && swipes < 6 {
            app.swipeUp()
            swipes += 1
        }
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        XCTAssertEqual(toggle.value as? String, "0")
    }
}
