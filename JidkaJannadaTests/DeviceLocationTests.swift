import XCTest
@testable import JidkaJannada

@MainActor
final class DeviceLocationTests: XCTestCase {
    private var suiteName = ""
    private var defaults: UserDefaults!

    override func setUp() async throws {
        suiteName = "DeviceLocationTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
    }

    private let nairobi = DeviceLocation(latitude: -1.2864, longitude: 36.8172, name: "Nairobi", country: "Kenya")

    func testFreshInstallUsesMogadishuUntilALocationIsFound() {
        let settings = PrayerSettings(defaults: defaults)
        XCTAssertTrue(settings.usesDeviceLocation, "Android default: GPS mode when no city was chosen")
        XCTAssertNil(settings.deviceLocation)
        XCTAssertEqual(settings.city.id, "muqdisho")
    }

    func testDeviceLocationIsUsedPersistedAndFollowsTheDeviceZone() {
        let settings = PrayerSettings(defaults: defaults)
        settings.setDeviceLocation(nairobi)
        XCTAssertEqual(settings.city.id, "gps")
        XCTAssertEqual(settings.city.nameSomali, "Nairobi")
        XCTAssertEqual(settings.city.latitude, nairobi.latitude)
        XCTAssertEqual(settings.zone, TimeZone.current)

        let reloaded = PrayerSettings(defaults: defaults)
        XCTAssertTrue(reloaded.usesDeviceLocation)
        XCTAssertEqual(reloaded.deviceLocation, nairobi)
        XCTAssertEqual(reloaded.city.id, "gps")
    }

    func testChoosingACityKeepsTheLocationAndSwitchingBackUsesIt() {
        let settings = PrayerSettings(defaults: defaults)
        settings.setDeviceLocation(nairobi)
        settings.select(city: Cities.byID("hargeysa"))
        XCTAssertFalse(settings.usesDeviceLocation)
        XCTAssertEqual(settings.city.id, "hargeysa")
        XCTAssertEqual(settings.zone.identifier, "Africa/Mogadishu")

        let reloaded = PrayerSettings(defaults: defaults)
        XCTAssertEqual(reloaded.city.id, "hargeysa", "A chosen city wins over the stored location")
        XCTAssertEqual(reloaded.deviceLocation, nairobi)
        reloaded.useStoredDeviceLocation()
        XCTAssertEqual(reloaded.city.id, "gps")
    }

    func testLocationWithoutNameUsesTheFallbackAndTurnsAutoBackOn() {
        let settings = PrayerSettings(defaults: defaults)
        settings.setAuto(false)
        settings.setDeviceLocation(DeviceLocation(latitude: 9.56, longitude: 44.065))
        XCTAssertEqual(settings.city.nameSomali, PrayerSettings.deviceLocationFallbackName)
        XCTAssertTrue(settings.isAuto, "Android: setLocation turns automatic times back on")
    }

    func testInvalidCoordinatesAreIgnored() {
        let settings = PrayerSettings(defaults: defaults)
        settings.setDeviceLocation(DeviceLocation(latitude: 120, longitude: 10))
        XCTAssertNil(settings.deviceLocation)
    }

    func testOlderInstallWithAChosenCityStaysOnThatCity() {
        defaults.set("boorama", forKey: "prayer_city")
        let settings = PrayerSettings(defaults: defaults)
        XCTAssertFalse(settings.usesDeviceLocation)
        XCTAssertEqual(settings.city.id, "boorama")
    }
}
