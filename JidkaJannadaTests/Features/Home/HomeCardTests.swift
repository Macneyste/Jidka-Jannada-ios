import SwiftUI
import XCTest
@testable import JidkaJannada

@MainActor
final class HomeCardTests: XCTestCase {
    private let entries = PrayerMath.entries([.subax: 300, .duhur: 710, .casar: 921, .maghrib: 1070, .cishe: 1140]).filter { $0.prayer.isSalah }

    private func card(next: UpcomingPrayer?) -> PrayerHeroCard {
        PrayerHeroCard(date: "Isniin, 21 Diseembar 2026", hijri: "12 Rajab 1448 H", current: entries[2], next: next, entries: entries)
    }

    func testCardShowsTheSunAndAGoldNextPrayer() throws {
        let next = UpcomingPrayer(entry: entries[3], date: CivilDate(year: 2026, month: 12, day: 21), seconds: 3600)
        let image = try XCTUnwrap(ViewSnapshot.image(card(next: next), width: 360))
        XCTAssertGreaterThan(image.size.height, 230, "Dates and prayer on top of the row with the five times")

        func isGold(_ color: (red: Int, green: Int, blue: Int)) -> Bool { color.red > 180 && color.green > 130 && color.blue < 190 }
        // The sun stands right of the middle, above the mosque.
        let sun = ViewSnapshot.share(in: image, region: CGRect(x: 230, y: 70, width: 60, height: 40), where: isGold)
        XCTAssertGreaterThan(sun, 0.3)
        // Only the next prayer, the fourth of five, is gold in the bottom row.
        let bottom = image.size.height - 40
        let column = (image.size.width - 24) / 5
        let shares = (0..<5).map { index in
            ViewSnapshot.share(in: image, region: CGRect(x: 12 + CGFloat(index) * column, y: bottom, width: column, height: 36), where: isGold)
        }
        XCTAssertEqual(shares.firstIndex(of: shares.max() ?? 0), 3, "\(shares)")
    }

    func testCardWithoutTimesHasNoTimesRow() throws {
        let image = try XCTUnwrap(ViewSnapshot.image(card(next: nil), width: 360))
        XCTAssertEqual(image.size.height, 190, accuracy: 1)
    }
}
