import SwiftUI
import XCTest
@testable import JidkaJannada

@MainActor
final class HistoryViewTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "HistoryViewTests.\(UUID().uuidString)"

    override func setUp() async throws {
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suite)
    }

    func testProgressBarIsFilledToItsShare() throws {
        let bar = ProgressView(value: 0.5).progressViewStyle(BarProgressStyle())
        let image = try XCTUnwrap(ViewSnapshot.image(bar, width: 200, height: 10))
        func isGreen(_ color: (red: Int, green: Int, blue: Int)) -> Bool { color.green > color.red + 40 }
        XCTAssertGreaterThan(ViewSnapshot.share(in: image, region: CGRect(x: 6, y: 3, width: 84, height: 4), where: isGreen), 0.95)
        XCTAssertEqual(ViewSnapshot.share(in: image, region: CGRect(x: 110, y: 3, width: 84, height: 4), where: isGreen), 0)
    }

    /// Three days in a row: the first challenge chip turns gold and the week chart has three bars.
    func testChallengeChipAndWeekChartFollowTheCounts() throws {
        let now = Date()
        for daysAgo in 0..<3 {
            let day = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -daysAgo, to: now))
            defaults.set(33, forKey: "day_\(TasbeehStore.dateKey(day))_subxaanallaah")
        }
        let store = TasbeehStore(defaults: defaults, now: { now })
        let summary = store.historySummary()
        XCTAssertEqual(summary.streak, 3)
        XCTAssertEqual(Challenges.achieved(bestStreak: summary.bestStreak), [3])
        XCTAssertEqual(summary.last7.filter { $0.total > 0 }.count, 3)
        XCTAssertEqual(summary.last7.count, 7)
    }
}
