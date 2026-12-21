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

    /// UI tests run without the notification center, so no permission prompt appears.
    @MainActor
    func testRemindersOfferModesAndEarlyAlerts() {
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
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()

        let vibrate = app.buttons["prayer.mode.vibrate"]
        XCTAssertTrue(vibrate.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["prayer.mode.sound"].isSelected)
        if !vibrate.isHittable { app.swipeUp() }
        vibrate.tap()
        XCTAssertTrue(vibrate.isSelected)
        XCTAssertFalse(app.buttons["prayer.mode.sound"].isSelected)

        let tenMinutes = app.buttons["prayer.early.10"]
        if !tenMinutes.isHittable { app.swipeUp() }
        tenMinutes.tap()
        XCTAssertTrue(tenMinutes.isSelected)
        XCTAssertTrue(app.buttons["prayer.test"].exists)
    }

    /// The location button is offered for automatic times. It is not tapped: that opens the permission prompt.
    @MainActor
    func testLocationButtonIsOffered() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.tabBars.buttons["Salaad"].tap()
        let locate = app.buttons["prayer.locate"]
        var swipes = 0
        while !locate.exists && swipes < 6 {
            app.swipeUp()
            swipes += 1
        }
        XCTAssertTrue(locate.waitForExistence(timeout: 5))
        XCTAssertTrue(locate.label.contains("Isticmaal goobtayda"), locate.label)
    }

    @MainActor
    func testManualTimesCanBeEdited() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.tabBars.buttons["Salaad"].tap()
        let auto = app.switches["prayer.auto"]
        var swipes = 0
        while !auto.exists && swipes < 6 {
            app.swipeUp()
            swipes += 1
        }
        XCTAssertTrue(auto.waitForExistence(timeout: 5))
        XCTAssertEqual(auto.value as? String, "1")
        auto.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        XCTAssertEqual(auto.value as? String, "0")

        let duhur = app.buttons["prayer.duhur"]
        swipes = 0
        while !(duhur.exists && duhur.isHittable) && swipes < 6 {
            app.swipeDown()
            swipes += 1
        }
        duhur.tap()
        let save = app.buttons["prayer.time.save"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        XCTAssertTrue(app.navigationBars["Dooro waqtiga Duhur"].exists)
        save.tap()
        let closed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: save)
        XCTAssertEqual(XCTWaiter().wait(for: [closed], timeout: 5), .completed)
        XCTAssertTrue(duhur.waitForExistence(timeout: 5))
    }
}
