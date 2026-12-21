import XCTest

final class NamesUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testRevealMeaningAndMarkLearned() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.tabBars.buttons["Magacyada Alle"].tap()
        let first = app.buttons["name.1"]
        XCTAssertTrue(first.waitForExistence(timeout: 10))
        first.tap()

        let meaning = app.buttons["name.meaning"]
        XCTAssertTrue(meaning.waitForExistence(timeout: 5))
        XCTAssertFalse(meaning.label.contains("Naxariistaha guud"), "Meaning is hidden until tapped")
        meaning.tap()
        XCTAssertTrue(meaning.label.contains("Naxariistaha guud"), meaning.label)

        app.buttons["name.learned"].tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()
        let progress = app.staticTexts["names.progress"]
        XCTAssertTrue(progress.waitForExistence(timeout: 5))
        XCTAssertTrue(progress.label.contains("1 / 99"), progress.label)

        // Learning continues with the first name that is not learned yet, and goes round at the end of the list.
        app.buttons["names.start"].tap()
        XCTAssertTrue(meaning.waitForExistence(timeout: 5))
        XCTAssertTrue(meaning.label.contains("2 / 99"), meaning.label)
        app.buttons["name.previous"].tap()
        app.buttons["name.previous"].tap()
        XCTAssertTrue(meaning.label.contains("99 / 99"), meaning.label)
        app.buttons["name.next"].tap()
        XCTAssertTrue(meaning.label.contains("1 / 99"), meaning.label)
    }
}
