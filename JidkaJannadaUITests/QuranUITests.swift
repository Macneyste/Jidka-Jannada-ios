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

        app.buttons["Dib"].tap()
        XCTAssertTrue(app.buttons["quran.continue"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSearchFindsSurahBySomaliName() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.tabBars.buttons["Quraan"].tap()
        XCTAssertTrue(app.buttons["surah.1"].waitForExistence(timeout: 10))
        let search = app.searchFields["Raadi suurad"]
        if !search.exists { app.swipeDown() }
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("kahf")
        XCTAssertTrue(app.buttons["surah.18"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["surah.1"].exists)
    }
}
