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
        meaning.tap()
        XCTAssertTrue(app.staticTexts["Naxariistaha guud"].waitForExistence(timeout: 5))

        app.buttons["name.learned"].tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()
        let progress = app.staticTexts["names.progress"]
        XCTAssertTrue(progress.waitForExistence(timeout: 5))
        XCTAssertTrue(progress.label.contains("1 / 99"), progress.label)
    }
}
