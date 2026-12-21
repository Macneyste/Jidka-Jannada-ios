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
    func testReminderHintOpensPrayerTab() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        XCTAssertTrue(app.buttons["home.prayer"].waitForExistence(timeout: 10))
        let hint = app.buttons["home.remindersOff"]
        XCTAssertTrue(hint.exists)
        var swipes = 0
        while !hint.isHittable && swipes < 4 {
            app.swipeUp()
            swipes += 1
        }
        hint.tap()
        XCTAssertTrue(app.tabBars.buttons["Salaad"].isSelected)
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
    func testActivityCountsTimeSpentInAnArea() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.tabBars.buttons["Salaad"].tap()
        XCTAssertTrue(app.staticTexts["prayer.countdown"].waitForExistence(timeout: 10))
        sleep(3)
        app.tabBars.buttons["Hoyga"].tap()

        let activity = app.buttons["home.activity"]
        var swipes = 0
        while !(activity.exists && activity.isHittable) && swipes < 4 {
            app.swipeUp()
            swipes += 1
        }
        activity.tap()
        let today = app.descendants(matching: .any)["activity.today"]
        XCTAssertTrue(today.waitForExistence(timeout: 5))
        XCTAssertNotNil(today.label.range(of: "[1-9]", options: .regularExpression), "Expected time today: \(today.label)")
        XCTAssertTrue(app.descendants(matching: .any)["activity.area.prayer"].exists)
    }

    @MainActor
    func testJourneyCheckInStartsTheStreakAndUnlocksTheFirstReward() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        let journey = app.buttons["home.journey"]
        XCTAssertTrue(journey.waitForExistence(timeout: 10))
        var swipes = 0
        while !journey.isHittable && swipes < 4 {
            app.swipeUp()
            swipes += 1
        }
        journey.tap()

        let checkIn = app.buttons["journey.checkIn"]
        XCTAssertTrue(checkIn.waitForExistence(timeout: 5))
        XCTAssertEqual(checkIn.label, "Calaamadee Maanta")
        checkIn.tap()
        XCTAssertEqual(checkIn.label, "Maanta waa la calaamadeeyay")
        XCTAssertFalse(checkIn.isEnabled)
        XCTAssertEqual(app.staticTexts["journey.streak"].label, "1 maalmood")
        XCTAssertTrue(app.descendants(matching: .any)["journey.task.checkIn"].label.contains("La dhammaystiray"))

        app.buttons["Abaalmarino"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["journey.share.1"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.descendants(matching: .any)["journey.share.3"].exists)

        app.navigationBars.buttons.element(boundBy: 0).tap()
        let streak = app.buttons["home.streak"]
        XCTAssertTrue(streak.waitForExistence(timeout: 5))
        XCTAssertTrue(streak.label.contains("1 maalmood"), streak.label)
    }

    @MainActor
    func testAboutShowsBundledLicence() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        let menu = app.buttons["drawer.open"]
        XCTAssertTrue(menu.waitForExistence(timeout: 10))
        menu.tap()
        let about = app.buttons["drawer.about"]
        XCTAssertTrue(about.waitForExistence(timeout: 5))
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
