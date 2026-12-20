import XCTest
@testable import JidkaJannada

@MainActor
final class PrayerSettingsTests: XCTestCase {
    private var suiteName = ""
    private var defaults: UserDefaults!

    override func setUp() async throws {
        suiteName = "PrayerSettingsTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
    }

    func testDefaultsToMogadishuAndMWL() {
        let settings = PrayerSettings(defaults: defaults)
        XCTAssertEqual(settings.city.id, "muqdisho")
        XCTAssertEqual(settings.method, .mwl)
        XCTAssertEqual(settings.zone.identifier, "Africa/Mogadishu")
    }

    func testChoicesPersist() {
        let settings = PrayerSettings(defaults: defaults)
        settings.select(city: Cities.byID("hargeysa"))
        settings.select(method: .karachi)
        let reloaded = PrayerSettings(defaults: defaults)
        XCTAssertEqual(reloaded.city.id, "hargeysa")
        XCTAssertEqual(reloaded.method, .karachi)
    }

    func testUnknownStoredValuesFallBack() {
        defaults.set("atlantis", forKey: "prayer_city")
        defaults.set("bad", forKey: "calc_method")
        let settings = PrayerSettings(defaults: defaults)
        XCTAssertEqual(settings.city.id, "muqdisho")
        XCTAssertEqual(settings.method, .mwl)
    }

    func testUpcomingUsesCityZoneEvenWhenDeviceTravels() {
        let settings = PrayerSettings(defaults: defaults)
        // 23:00 in Mogadishu: the next prayer is tomorrow's Subax, whatever the device zone is.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Africa/Mogadishu")!
        let late = calendar.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 23))!
        let next = settings.upcoming(now: late)
        XCTAssertEqual(next?.entry.prayer, .subax)
        XCTAssertEqual(next?.date, CivilDate(year: 2026, month: 12, day: 21))
    }
}
