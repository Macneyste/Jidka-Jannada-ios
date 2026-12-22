import XCTest
@testable import JidkaJannada

@MainActor
final class PrayerCalendarTests: XCTestCase {
    private var suiteName = ""
    private var defaults: UserDefaults!

    override func setUp() async throws {
        suiteName = "PrayerCalendarTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func date(hour: Int, minute: Int = 0, zone: TimeZone) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        return calendar.date(from: DateComponents(year: 2026, month: 12, day: 21, hour: hour, minute: minute))!
    }

    func testBeforeDawnAddsTheFivePrayersWithoutSunrise() {
        let settings = PrayerSettings(defaults: defaults)
        let events = PrayerCalendar.events(settings: settings, days: 1, now: date(hour: 1, zone: settings.zone))
        XCTAssertEqual(events.map(\.prayer), Prayer.allCases.filter(\.isSalah))
        XCTAssertEqual(events.count, 5)
        XCTAssertEqual(events[0].end.timeIntervalSince(events[0].start), 1800)
        XCTAssertTrue(events[0].title.hasSuffix("· Jidka Jannada"), events[0].title)
    }

    func testPassedPrayersAreLeftOutAndSevenDaysAreCovered() {
        let settings = PrayerSettings(defaults: defaults)
        let night = date(hour: 23, minute: 30, zone: settings.zone)
        XCTAssertEqual(PrayerCalendar.events(settings: settings, days: 1, now: night), [])
        XCTAssertEqual(PrayerCalendar.events(settings: settings, days: 7, now: night).count, 30)
        XCTAssertEqual(PrayerCalendar.events(settings: settings, days: 0, now: night), [])
    }

    func testManualTimesAreUsed() {
        let settings = PrayerSettings(defaults: defaults)
        let now = date(hour: 1, zone: settings.zone)
        settings.setAuto(false, now: now)
        settings.setTime(.duhur, minute: 13 * 60 + 5)
        let duhur = PrayerCalendar.events(settings: settings, days: 1, now: now).first { $0.prayer == .duhur }
        XCTAssertEqual(duhur?.start, date(hour: 13, minute: 5, zone: settings.zone))
    }

    func testPermissionTextIsInTheInfoPlist() {
        let text = Bundle.main.object(forInfoDictionaryKey: "NSCalendarsWriteOnlyAccessUsageDescription") as? String
        XCTAssertFalse(text?.isEmpty ?? true)
    }
}
