import Foundation
import Observation

/// A place found from the device location (Android: loc_* keys). Kept on the device only.
struct DeviceLocation: Equatable, Sendable {
    let latitude: Double
    let longitude: Double
    var name: String?
    var country: String?
}

/// Chosen city or device location, calculation method and optional manual times, stored on the device (Android key names).
@MainActor
@Observable
final class PrayerSettings {
    private enum Key {
        static let city = "prayer_city"
        static let method = "calc_method"
        static let auto = "prayer_auto"
        static let placeMode = "place_mode"
        static let latitude = "loc_lat"
        static let longitude = "loc_lng"
        static let name = "loc_name"
        static let country = "loc_country"
        static func time(_ prayer: Prayer) -> String { "prayer_time_\(prayer.rawValue)" }
    }

    /// Shown when the device location has no place name (Android: City.GPS_FALLBACK).
    static var deviceLocationFallbackName: String { tr("Goobtaada") }

    private let defaults: UserDefaults

    private(set) var selectedCity: City
    private(set) var deviceLocation: DeviceLocation?
    /// True when prayer times follow the device location rather than a chosen city (Android: place_mode "gps").
    private(set) var usesDeviceLocation: Bool
    private(set) var method: CalcMethod
    /// On: times are calculated. Off: the manual times below repeat every day (Android: prayer_auto).
    private(set) var isAuto: Bool
    private(set) var manualTimes: [Prayer: Int]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let storedCity = defaults.string(forKey: Key.city)
        selectedCity = Cities.byID(storedCity)
        var location: DeviceLocation?
        if let latitude = defaults.object(forKey: Key.latitude) as? Double,
           let longitude = defaults.object(forKey: Key.longitude) as? Double {
            location = DeviceLocation(
                latitude: latitude,
                longitude: longitude,
                name: defaults.string(forKey: Key.name),
                country: defaults.string(forKey: Key.country)
            )
        }
        deviceLocation = location
        // Same default as Android: GPS when a location is stored or no city was ever chosen.
        let mode = defaults.string(forKey: Key.placeMode) ?? (location != nil || storedCity == nil ? "gps" : "manual")
        usesDeviceLocation = mode == "gps"
        method = CalcMethod.byKey(defaults.string(forKey: Key.method))
        isAuto = defaults.object(forKey: Key.auto) as? Bool ?? true
        var manual: [Prayer: Int] = [:]
        for prayer in Prayer.allCases {
            if let minute = defaults.object(forKey: Key.time(prayer)) as? Int, (0..<1440).contains(minute) {
                manual[prayer] = minute
            }
        }
        manualTimes = manual
    }

    /// Turning automatic times off copies today's shown times so they can be edited (Android: setPrayerAuto).
    func setAuto(_ auto: Bool, now: Date = Date()) {
        if !auto && isAuto {
            for (prayer, minute) in calculatedTimes(on: CivilDate(now, in: zone)) {
                manualTimes[prayer] = minute
                defaults.set(minute, forKey: Key.time(prayer))
            }
        }
        isAuto = auto
        defaults.set(auto, forKey: Key.auto)
    }

    func setTime(_ prayer: Prayer, minute: Int) {
        guard (0..<1440).contains(minute) else { return }
        manualTimes[prayer] = minute
        defaults.set(minute, forKey: Key.time(prayer))
    }

    /// The place used for prayer times and Qibla (Android: SettingsStore.effectiveCity).
    var city: City {
        if usesDeviceLocation, let location = deviceLocation {
            return City(
                id: "gps",
                nameSomali: location.name ?? Self.deviceLocationFallbackName,
                latitude: location.latitude,
                longitude: location.longitude,
                country: location.country
            )
        }
        return selectedCity
    }

    /// Device location follows the device time zone; built-in cities use Africa/Mogadishu.
    var zone: TimeZone { PrayerTimesCalc.zone(for: city) }

    /// A chosen city takes priority over the device location, which is kept (Android: setPrayerCity).
    func select(city: City) {
        selectedCity = city
        usesDeviceLocation = false
        defaults.set(city.id, forKey: Key.city)
        defaults.set("manual", forKey: Key.placeMode)
    }

    /// Stores a newly found device location and switches to it (Android: setLocation).
    func setDeviceLocation(_ location: DeviceLocation) {
        guard (-90...90).contains(location.latitude), (-180...180).contains(location.longitude) else { return }
        deviceLocation = location
        usesDeviceLocation = true
        defaults.set(location.latitude, forKey: Key.latitude)
        defaults.set(location.longitude, forKey: Key.longitude)
        if let name = location.name { defaults.set(name, forKey: Key.name) } else { defaults.removeObject(forKey: Key.name) }
        if let country = location.country {
            defaults.set(country, forKey: Key.country)
        } else {
            defaults.removeObject(forKey: Key.country)
        }
        defaults.set("gps", forKey: Key.placeMode)
        if !isAuto {
            isAuto = true
            defaults.set(true, forKey: Key.auto)
        }
    }

    /// Switches back to the last stored device location, if there is one.
    func useStoredDeviceLocation() {
        guard deviceLocation != nil else { return }
        usesDeviceLocation = true
        defaults.set("gps", forKey: Key.placeMode)
    }

    func select(method: CalcMethod) {
        self.method = method
        defaults.set(method.rawValue, forKey: Key.method)
    }

    /// The times shown and used for reminders on `date`.
    func times(on date: CivilDate) -> [Prayer: Int] {
        isAuto ? calculatedTimes(on: date) : manualTimes
    }

    private func calculatedTimes(on date: CivilDate) -> [Prayer: Int] {
        PrayerTimesCalc.compute(
            date: date,
            city: city,
            utcOffsetHours: PrayerTimesCalc.utcOffsetHours(zone, on: date),
            method: method
        )
    }

    /// Next prayer after `now`, using the city's own time zone.
    func upcoming(now: Date) -> UpcomingPrayer? {
        let today = CivilDate(now, in: zone)
        return PrayerMath.upcoming(
            now: now,
            zone: zone,
            today: PrayerMath.entries(times(on: today)),
            tomorrow: PrayerMath.entries(times(on: today.adding(days: 1)))
        )
    }
}
