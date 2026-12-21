import Foundation

enum Prayer: String, CaseIterable, Codable, Sendable {
    case subax, sunrise, duhur, casar, maghrib, cishe

    /// Names from the Android `strings.xml` (prayer_*).
    var name: String {
        switch self {
        case .subax: tr("Subax")
        case .sunrise: tr("Qorrax soo bax")
        case .duhur: tr("Duhur")
        case .casar: tr("Casar")
        case .maghrib: tr("Maghrib")
        case .cishe: tr("Cishe")
        }
    }

    /// Sunrise is shown but is not a prayer.
    var isSalah: Bool { self != .sunrise }
}

/// Twilight angles for Fajr and Isha (Android: CalcMethod).
enum CalcMethod: String, CaseIterable, Identifiable, Sendable {
    case mwl, fr12, fr15, egypt, karachi

    var id: String { rawValue }

    var fajrAngle: Double {
        switch self {
        case .mwl: 18
        case .fr12: 12
        case .fr15: 15
        case .egypt: 19.5
        case .karachi: 18
        }
    }

    var ishaAngle: Double {
        switch self {
        case .mwl: 17
        case .fr12: 12
        case .fr15: 15
        case .egypt: 17.5
        case .karachi: 18
        }
    }

    var label: String {
        switch self {
        case .mwl: tr("Muslim World League (18° / 17°)")
        case .fr12: tr("Faransiis 12° (12° / 12°)")
        case .fr15: tr("Faransiis 15° / ISNA (15° / 15°)")
        case .egypt: tr("Masar (19.5° / 17.5°)")
        case .karachi: tr("Karachi (18° / 18°)")
        }
    }

    static func byKey(_ key: String?) -> CalcMethod {
        key.flatMap(CalcMethod.init(rawValue:)) ?? .mwl
    }
}

/// A place for prayer times. `zoneID` is set for searched places; the built-in cities use Africa/Mogadishu.
struct City: Identifiable, Hashable, Sendable {
    let id: String
    let nameSomali: String
    let latitude: Double
    let longitude: Double
    var country: String?
    var zoneID: String?
}

/// Built-in cities (Android: Cities).
enum Cities {
    static let all: [City] = [
        City(id: "muqdisho", nameSomali: "Muqdisho", latitude: 2.0469, longitude: 45.3182),
        City(id: "hargeysa", nameSomali: "Hargeysa", latitude: 9.5600, longitude: 44.0650),
        City(id: "boosaaso", nameSomali: "Boosaaso", latitude: 11.2842, longitude: 49.1816),
        City(id: "kismaayo", nameSomali: "Kismaayo", latitude: -0.3582, longitude: 42.5454),
        City(id: "baydhabo", nameSomali: "Baydhabo", latitude: 3.1138, longitude: 43.6469),
        City(id: "garoowe", nameSomali: "Garoowe", latitude: 8.4054, longitude: 48.4845),
        City(id: "gaalkacyo", nameSomali: "Gaalkacyo", latitude: 6.7697, longitude: 47.4308),
        City(id: "berbera", nameSomali: "Berbera", latitude: 10.4396, longitude: 45.0143),
        City(id: "beledweyne", nameSomali: "Beledweyne", latitude: 4.7358, longitude: 45.2036),
        City(id: "jowhar", nameSomali: "Jowhar", latitude: 2.7809, longitude: 45.5005),
        City(id: "laascaanood", nameSomali: "Laascaanood", latitude: 8.4778, longitude: 47.3589),
        City(id: "burco", nameSomali: "Burco", latitude: 9.5221, longitude: 45.5336),
        City(id: "boorama", nameSomali: "Boorama", latitude: 9.9361, longitude: 43.1828),
        City(id: "marka", nameSomali: "Marka", latitude: 1.7167, longitude: 44.7706),
        City(id: "jabuuti", nameSomali: "Jabuuti", latitude: 11.5721, longitude: 43.1456),
    ]

    static var defaultCity: City { all[0] }

    static func byID(_ id: String?) -> City {
        all.first { $0.id == id } ?? defaultCity
    }
}

/// A calendar day without time or zone.
struct CivilDate: Hashable, Comparable, Sendable {
    let year: Int
    let month: Int
    let day: Int

    /// Days since 1970-01-01 (proleptic Gregorian).
    var epochDay: Int {
        let y = month <= 2 ? year - 1 : year
        let era = (y >= 0 ? y : y - 399) / 400
        let yoe = y - era * 400
        let mp = (month + 9) % 12
        let doy = (153 * mp + 2) / 5 + day - 1
        let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
        return era * 146_097 + doe - 719_468
    }

    init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    init(epochDay: Int) {
        let z = epochDay + 719_468
        let era = (z >= 0 ? z : z - 146_096) / 146_097
        let doe = z - era * 146_097
        let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146_096) / 365
        let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
        let mp = (5 * doy + 2) / 153
        let day = doy - (153 * mp + 2) / 5 + 1
        let month = mp < 10 ? mp + 3 : mp - 9
        self.init(year: yoe + era * 400 + (month <= 2 ? 1 : 0), month: month, day: day)
    }

    init(_ date: Date, in zone: TimeZone) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        self.init(year: parts.year ?? 1970, month: parts.month ?? 1, day: parts.day ?? 1)
    }

    func adding(days: Int) -> CivilDate {
        CivilDate(epochDay: epochDay + days)
    }

    /// The moment `minuteOfDay` minutes after local midnight in `zone`.
    func date(atMinute minuteOfDay: Int, in zone: TimeZone) -> Date? {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        return calendar.date(from: DateComponents(
            year: year, month: month, day: day, hour: minuteOfDay / 60, minute: minuteOfDay % 60
        ))
    }

    static func < (lhs: CivilDate, rhs: CivilDate) -> Bool {
        lhs.epochDay < rhs.epochDay
    }
}

/// Offline astronomical prayer times (Android: PrayerTimesCalc).
/// Asr uses shadow factor 1; Maghrib is sunset (0.833°). Results are minutes after local midnight.
enum PrayerTimesCalc {
    static func zone(for city: City) -> TimeZone {
        if city.id == "gps" { return .current }
        if let id = city.zoneID { return TimeZone(identifier: id) ?? estimatedZone(longitude: city.longitude) }
        if city.id == "custom" { return estimatedZone(longitude: city.longitude) }
        return TimeZone(identifier: "Africa/Mogadishu") ?? TimeZone(secondsFromGMT: 3 * 3600)!
    }

    /// UTC offset of the zone at local noon of the date, in hours.
    static func utcOffsetHours(_ zone: TimeZone, on date: CivilDate) -> Double {
        guard let noon = date.date(atMinute: 12 * 60, in: zone) else { return 3 }
        return Double(zone.secondsFromGMT(for: noon)) / 3600
    }

    static func compute(
        date: CivilDate,
        city: City,
        utcOffsetHours: Double = 3,
        method: CalcMethod = .mwl
    ) -> [Prayer: Int] {
        let jd = Double(date.epochDay) + 2_440_588.0
        let d = jd - 2_451_545.0
        let g = rad(357.529 + 0.98560028 * d)
        let q = 280.459 + 0.98564736 * d
        let l = rad(q + 1.915 * sin(g) + 0.020 * sin(2 * g))
        let e = rad(23.439 - 0.00000036 * d)
        let ra = fix(deg(atan2(cos(e) * sin(l), cos(l))) / 15)
        let decl = asin(sin(e) * sin(l))
        let eqt = q / 15 - ra
        let dhuhr = 12 + utcOffsetHours - city.longitude / 15 - normalizeEqt(eqt)
        let lat = rad(city.latitude)

        func hourAngle(_ angle: Double) -> Double {
            let x = (-sin(rad(angle)) - sin(decl) * sin(lat)) / (cos(decl) * cos(lat))
            return deg(acos(min(max(x, -1), 1))) / 15
        }
        func minutes(_ hours: Double) -> Int {
            Int((fix(hours) * 60).rounded()) % (24 * 60)
        }

        let asrAngle = -deg(atan(1 / (1 + tan(abs(lat - decl)))))
        return [
            .subax: minutes(dhuhr - hourAngle(method.fajrAngle)),
            .sunrise: minutes(dhuhr - hourAngle(0.833)),
            .duhur: minutes(dhuhr),
            .casar: minutes(dhuhr + hourAngle(asrAngle)),
            .maghrib: minutes(dhuhr + hourAngle(0.833)),
            .cishe: minutes(dhuhr + hourAngle(method.ishaAngle)),
        ]
    }

    private static func estimatedZone(longitude: Double) -> TimeZone {
        let hours = min(max(Int((longitude / 15).rounded()), -12), 14)
        return TimeZone(secondsFromGMT: hours * 3600) ?? .gmt
    }

    private static func rad(_ degrees: Double) -> Double { degrees * .pi / 180 }
    private static func deg(_ radians: Double) -> Double { radians * 180 / .pi }
    private static func fix(_ hours: Double) -> Double {
        (hours.truncatingRemainder(dividingBy: 24) + 24).truncatingRemainder(dividingBy: 24)
    }

    private static func normalizeEqt(_ x: Double) -> Double {
        var value = x.truncatingRemainder(dividingBy: 24)
        if value >= 12 { value -= 24 }
        if value < -12 { value += 24 }
        return value
    }
}

struct PrayerEntry: Equatable, Sendable {
    let prayer: Prayer
    /// Minutes after midnight (0...1439), or nil when not set.
    let minuteOfDay: Int?
}

struct UpcomingPrayer: Equatable, Sendable {
    let entry: PrayerEntry
    let date: CivilDate
    let seconds: Int
}

enum PrayerMath {
    static func format(_ minuteOfDay: Int) -> String {
        String(format: "%02d:%02d", minuteOfDay / 60, minuteOfDay % 60)
    }

    /// The latest prayer whose time has passed, or yesterday's last one before the first.
    static func current(_ entries: [PrayerEntry], nowMinute: Int) -> PrayerEntry? {
        let set = entries.filter { $0.minuteOfDay != nil }.sorted { $0.minuteOfDay! < $1.minuteOfDay! }
        return set.last { $0.minuteOfDay! <= nowMinute } ?? set.last
    }

    /// The next prayer after `now`, looking at today and tomorrow. Sunrise is skipped.
    static func upcoming(
        now: Date,
        zone: TimeZone,
        today: [PrayerEntry],
        tomorrow: [PrayerEntry]
    ) -> UpcomingPrayer? {
        let day = CivilDate(now, in: zone)
        let candidates = [(day, today), (day.adding(days: 1), tomorrow)].flatMap { date, entries in
            entries.compactMap { entry -> UpcomingPrayer? in
                guard entry.prayer.isSalah, let minute = entry.minuteOfDay,
                      let at = date.date(atMinute: minute, in: zone) else { return nil }
                let seconds = Int(at.timeIntervalSince(now).rounded(.down))
                return seconds > 0 ? UpcomingPrayer(entry: entry, date: date, seconds: seconds) : nil
            }
        }
        return candidates.min { $0.seconds < $1.seconds }
    }

    static func formatCountdown(_ seconds: Int) -> String {
        String(format: "%02d:%02d:%02d", seconds / 3600, (seconds % 3600) / 60, seconds % 60)
    }

    static func entries(_ times: [Prayer: Int]) -> [PrayerEntry] {
        Prayer.allCases.map { PrayerEntry(prayer: $0, minuteOfDay: times[$0]) }
    }
}
