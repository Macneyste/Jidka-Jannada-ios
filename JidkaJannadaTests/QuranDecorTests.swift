import SwiftUI
import XCTest
@testable import JidkaJannada

@MainActor
final class QuranDecorTests: XCTestCase {
    private func isGold(_ color: (red: Int, green: Int, blue: Int)) -> Bool {
        color.red > 150 && color.green > 110 && color.blue < 140 && color.red > color.blue + 60
    }

    func testBackdropDrawsTheLanternAndTheMosque() throws {
        let page = QuranHeaderBackdrop().background(QuranColors.background)
        let image = try XCTUnwrap(ViewSnapshot.image(page, width: 390, height: 320))
        // The lantern hangs at 94 % of the width, 56 points below the top, and is 46 points high.
        let lantern = CGRect(x: 390 * 0.94 - 8, y: 68, width: 16, height: 26)
        XCTAssertGreaterThan(ViewSnapshot.share(in: image, region: lantern, where: isGold), 0.6)
        // The hall of the mosque is darker than the lit page around it.
        let width = 390 * 0.82, left = 390 * 1.09 - width
        let bottom = 320 * 0.84
        let hall = try XCTUnwrap(ViewSnapshot.color(in: image, x: left + width * 0.36, y: bottom - 25))
        XCTAssertLessThan(hall.green, 60)
        XCTAssertLessThan(hall.red, 20, "\(hall)")
    }

    func testBadgeIsAGoldStarAroundTheNumber() throws {
        let image = try XCTUnwrap(ViewSnapshot.image(OctagramBadge(number: 114).background(QuranColors.background), width: 52, height: 52))
        // The top point of the star, and the empty corner next to it.
        XCTAssertGreaterThan(ViewSnapshot.share(in: image, region: CGRect(x: 22, y: 0, width: 8, height: 6), where: isGold), 0.05)
        XCTAssertEqual(ViewSnapshot.share(in: image, region: CGRect(x: 0, y: 0, width: 6, height: 6), where: isGold), 0)
    }

    func testMosqueKeepsItsProportions() {
        XCTAssertEqual(MosqueShape.height(forWidth: 2000), 667)
        XCTAssertFalse(MosqueShape.topCrescent.isEmpty)
        // A crescent: its middle is cut away.
        XCTAssertFalse(MosqueShape.topCrescent.contains(CGPoint(x: 1019, y: 52)))
        XCTAssertTrue(MosqueShape.topCrescent.contains(CGPoint(x: 962, y: 80)))
    }
}
