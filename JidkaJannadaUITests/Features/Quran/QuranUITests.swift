import XCTest

final class QuranUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testOpenSurahBookmarkAndContinueReading() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.tabBars.buttons["Quraan"].tap()
        let baqara = app.buttons["surah.2"]
        XCTAssertTrue(baqara.waitForExistence(timeout: 10))
        baqara.tap()

        // A tap on the page shows the reader bars.
        let window = app.windows.firstMatch
        window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        let saveMark = app.buttons["Keydi calaamad"]
        XCTAssertTrue(saveMark.waitForExistence(timeout: 5))
        saveMark.tap()
        XCTAssertTrue(app.buttons["Tag calaamadda"].isEnabled)

        app.buttons["reader.back"].tap()
        XCTAssertTrue(app.buttons["quran.continue"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testMemorizedVerseAndThemeCountTowardsTodaysJourney() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.tabBars.buttons["Quraan"].tap()
        let fatiha = app.buttons["surah.1"]
        XCTAssertTrue(fatiha.waitForExistence(timeout: 10))
        fatiha.tap()

        app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        let memorize = app.buttons["reader.memorize"]
        XCTAssertTrue(memorize.waitForExistence(timeout: 5))
        memorize.tap()
        let verse = app.buttons["memorize.1.1"]
        XCTAssertTrue(verse.waitForExistence(timeout: 5))
        verse.tap()
        XCTAssertEqual(verse.value as? String, "La xifdiyay")
        app.buttons["Hagaag"].tap()

        app.buttons["Midabka"].tap()
        app.buttons["reader.back"].tap()

        app.tabBars.buttons["Hoyga"].tap()
        let journey = app.buttons["home.journey"]
        XCTAssertTrue(journey.waitForExistence(timeout: 10))
        app.reveal(journey)
        journey.tap()

        let memorized = app.descendants(matching: .any)["journey.task.memorize"]
        XCTAssertTrue(memorized.waitForExistence(timeout: 5))
        XCTAssertTrue(memorized.label.contains("1/3"), memorized.label)
        let theme = app.descendants(matching: .any)["journey.task.theme"]
        app.reveal(theme)
        XCTAssertTrue(theme.label.contains("La dhammaystiray"), theme.label)
    }

    /// Protected audio is not available on iOS yet, so the button explains that and plays nothing.
    @MainActor
    func testListenButtonExplainsThatAudioIsNotReady() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.tabBars.buttons["Quraan"].tap()
        let listen = app.buttons["quran.listen"]
        XCTAssertTrue(listen.waitForExistence(timeout: 10))
        XCTAssertEqual(listen.label, "Dhageyso")
        listen.tap()
        let message = app.staticTexts["quran.listen.message"]
        XCTAssertTrue(message.waitForExistence(timeout: 5))
        XCTAssertTrue(message.label.contains("weli kuma shaqeeyo iPhone-ka"), message.label)
        app.buttons["quran.listen.close"].tap()
        XCTAssertTrue(message.waitForNonExistence(timeout: 5))
    }

    @MainActor
    func testJuzTabListsTheThirtyParts() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.tabBars.buttons["Quraan"].tap()
        XCTAssertTrue(app.buttons["surah.1"].waitForExistence(timeout: 10))
        app.buttons["quran.tab.juz"].tap()
        let first = app.buttons["juz.1"]
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        XCTAssertTrue(first.label.contains("Juz 1"), first.label)
        XCTAssertFalse(app.textFields["quran.search"].exists)
        XCTAssertTrue(app.buttons["quran.tab.juz"].isSelected)
    }

    @MainActor
    func testSearchFindsSurahBySomaliName() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.tabBars.buttons["Quraan"].tap()
        XCTAssertTrue(app.buttons["surah.1"].waitForExistence(timeout: 10))
        let search = app.textFields["quran.search"]
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("kahf")
        XCTAssertTrue(app.buttons["surah.18"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["surah.1"].exists)
    }
}
