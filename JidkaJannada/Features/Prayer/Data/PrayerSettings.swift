import Foundation
import Observation

/// Chosen city, calculation method and optional manual times, stored on the device (Android key names).
@MainActor
@Observable
final class PrayerSettings {
    private enum Key {
        static let city = "prayer_city"
        static let method = "calc_method"
        static let auto = "prayer_auto"
        static func time(_ prayer: Prayer) -> String { "prayer_time_\(prayer.rawValue)" }
    }

    private let defaults: UserDefaults

    private(set) var city: City
    private(set) var method: CalcMethod
    /// On: times are calculated. Off: the manual times below repeat every day (Android: prayer_auto).
    private(set) var isAuto: Bool
    private(set) var manualTimes: [Prayer: Int]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        city = Cities.byID(defaults.string(forKey: Key.city))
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

    var zone: TimeZone { PrayerTimesCalc.zone(for: city) }

    func select(city: City) {
        self.city = city
        defaults.set(city.id, forKey: Key.city)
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
