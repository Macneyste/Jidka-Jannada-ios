import XCTest
@testable import JidkaJannada

final class AppFontsTests: XCTestCase {
    func testBundledAmiriFontsRegister() {
        XCTAssertEqual(AppFonts.registerAll(bundle: .main), [])
        XCTAssertTrue(AppFonts.isAvailable(AppFonts.quran))
        XCTAssertTrue(AppFonts.isAvailable(AppFonts.arabic))
    }

    func testRegisteringTwiceIsHarmless() {
        AppFonts.registerAll(bundle: .main)
        XCTAssertEqual(AppFonts.registerAll(bundle: .main), [])
    }

    func testMissingFontFilesAreReported() {
        let failed = AppFonts.registerAll(bundle: Bundle(for: AppFontsTests.self))
        XCTAssertEqual(Set(failed), ["AmiriQuran", "Amiri-Regular"])
    }
}
