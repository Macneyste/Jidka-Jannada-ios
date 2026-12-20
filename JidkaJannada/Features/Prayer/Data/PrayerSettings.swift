import Foundation
import Observation

/// Chosen city and calculation method for automatic prayer times, stored on the device.
@MainActor
@Observable
final class PrayerSettings {
    private enum Key {
        static let city = "prayer_city"
        static let method = "calc_method"
    }

    private let defaults: UserDefaults

    private(set) var city: City
    private(set) var method: CalcMethod

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        city = Cities.byID(defaults.string(forKey: Key.city))
        method = CalcMethod.byKey(defaults.string(forKey: Key.method))
    }

    var zone: TimeZone { PrayerTimesCalc.zone(for: city) }

    func select(city: City) {
        self.city = city
        defaults.set(city.id, forKey: Key.city)
    }

    func select(method: CalcMethod) {
        self.method = method
        defaults.set(method.rawValue, forKey: Key.method)
    }

    func times(on date: CivilDate) -> [Prayer: Int] {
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
