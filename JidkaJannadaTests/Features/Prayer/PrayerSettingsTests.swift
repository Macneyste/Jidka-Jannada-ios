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

    func testTurningAutoOffCopiesTodayAndManualTimesRepeatDaily() {
        let settings = PrayerSettings(defaults: defaults)
        XCTAssertTrue(settings.isAuto)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = settings.zone
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 9))!
        let today = CivilDate(year: 2026, month: 12, day: 20)
        let calculated = settings.times(on: today)
        XCTAssertEqual(calculated.count, Prayer.allCases.count)

        settings.setAuto(false, now: now)
        XCTAssertFalse(settings.isAuto)
        XCTAssertEqual(settings.times(on: today), calculated)
        XCTAssertEqual(settings.times(on: today.adding(days: 30)), calculated, "Manual times repeat every day")

        settings.setTime(.duhur, minute: 750)
        settings.setTime(.casar, minute: 1440)
        let reloaded = PrayerSettings(defaults: defaults)
        XCTAssertFalse(reloaded.isAuto)
        XCTAssertEqual(reloaded.times(on: today)[.duhur], 750)
        XCTAssertEqual(reloaded.times(on: today)[.casar], calculated[.casar], "Out-of-range minutes are ignored")

        reloaded.setAuto(true)
        XCTAssertEqual(reloaded.times(on: today), calculated)
        reloaded.setAuto(false, now: now)
        XCTAssertEqual(reloaded.times(on: today)[.duhur], calculated[.duhur], "Turning auto off again copies the calculated times")
    }

    func testPickerTimeRoundTrip() {
        for minute in [0, 1, 299, 720, 1439] {
            XCTAssertEqual(PickerTime.minute(of: PickerTime.date(minute: minute)), minute)
        }
    }
}
