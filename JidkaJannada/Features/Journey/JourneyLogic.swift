import Foundation

/// Daily tasks; `target` completes a task. All tasks start again at midnight in Mogadishu (Android: DailyTask).
enum DailyTask: CaseIterable, Sendable {
    case checkIn, tenMinutes, shareAyah, shareAchievement, memorize, bookmark, tasbeeh, theme
    /// Open 5 duas and choose one as a favourite.
    case duas

    var target: Int {
        switch self {
        case .tenMinutes: 10
        case .memorize: 3
        case .duas: 6
        case .checkIn, .shareAyah, .shareAchievement, .bookmark, .tasbeeh, .theme: 1
        }
    }

    /// Somali titles from the Android `strings.xml` (task_*).
    var title: String {
        switch self {
        case .checkIn: tr("Silsilad maalinle ah")
        case .tenMinutes: tr("Ku qaado 10 daqiiqo app-ka")
        case .shareAyah: tr("Wadaag aayad maalinle ah")
        case .shareAchievement: tr("Wadaag guushaadii ugu horreysay")
        case .memorize: tr("Xifdi 3 aayadood maanta")
        case .bookmark: tr("Ku dar calaamad cusub")
        case .tasbeeh: tr("Tijaabi Tasbeeh")
        case .theme: tr("Tijaabi muuqaal (theme) cusub")
        case .duas: tr("Sahamiso 5 duco oo dooro mid")
        }
    }

    var systemImage: String {
        switch self {
        case .checkIn: "flame.fill"
        case .tenMinutes: "clock.arrow.circlepath"
        case .shareAyah: "square.and.arrow.up"
        case .shareAchievement: "star"
        case .memorize: "book"
        case .bookmark: "bookmark"
        case .tasbeeh: "circle.hexagongrid"
        case .theme: "circle.lefthalf.filled"
        case .duas: "hands.sparkles"
        }
    }

    /// Identifier used in tests and accessibility.
    var key: String { String(describing: self) }
}

/// What happened today, to work out task progress (Android: DayData).
struct DayData: Equatable, Sendable {
    var checkedIn = false
    var appSeconds = 0
    /// `JourneyKeys` flags: share_ayah, share_achievement, bookmark, theme, favorite.
    var flags: Set<String> = []
    var memorized: Set<String> = []
    var duasSeen: Set<String> = []
    var tasbeehCount = 0
}

/// Storage names shared with Android (`journey_<date>_<name>` string sets).
enum JourneyKeys {
    static let flags = "flags"
    static let ayat = "ayat"
    static let duas = "duas"

    static let shareAyah = "share_ayah"
    static let shareAchievement = "share_achievement"
    static let bookmark = "bookmark"
    static let theme = "theme"
    static let favorite = "favorite"
}

/// Pure port of Android `JourneyCalc`.
enum JourneyCalc {
    /// The journey day follows Mogadishu time.
    static var zone: TimeZone { UsageCalc.journeyZone }

    static let milestones = [1, 3, 7, 14, 30, 100]

    static func today(_ now: Date) -> CivilDate { CivilDate(now, in: zone) }

    static func todayKey(_ now: Date) -> String { StatsCalc.dateKey(today(now)) }

    /// Whole minutes left until midnight in Mogadishu.
    static func minutesUntilMidnight(_ now: Date) -> Int {
        guard let midnight = today(now).adding(days: 1).date(atMinute: 0, in: zone) else { return 0 }
        return max(Int(midnight.timeIntervalSince(now) / 60), 0)
    }

    /// Check-in streak: a missed day resets it.
    static func streak(_ days: Set<String>, today: CivilDate) -> StatsSummary {
        StatsCalc.visits(days, today: today)
    }

    /// The 10-box window holding the streak: 1...10, 11...20, ...
    static func stripWindow(streak: Int) -> ClosedRange<Int> {
        let start = max(streak - 1, 0) / 10 * 10 + 1
        return start...(start + 9)
    }

    static func progress(_ task: DailyTask, _ day: DayData) -> Int {
        func flag(_ key: String) -> Int { day.flags.contains(key) ? 1 : 0 }
        let raw: Int
        switch task {
        case .checkIn: raw = day.checkedIn ? 1 : 0
        case .tenMinutes: raw = day.appSeconds / 60
        case .shareAyah: raw = flag(JourneyKeys.shareAyah)
        case .shareAchievement: raw = flag(JourneyKeys.shareAchievement)
        case .memorize: raw = day.memorized.count
        case .bookmark: raw = flag(JourneyKeys.bookmark)
        case .tasbeeh: raw = day.tasbeehCount > 0 ? 1 : 0
        case .theme: raw = flag(JourneyKeys.theme)
        case .duas: raw = min(day.duasSeen.count, 5) + flag(JourneyKeys.favorite)
        }
        return min(max(raw, 0), task.target)
    }

    /// Share text for an unlocked streak (Android: journey_share_text).
    static func shareText(days: Int) -> String {
        tr("Alxamdulillaah, \(days) maalmood oo isku xiga ayaan ku jiray Safarka Maalinlaha ah ee Jidka Jannada.")
    }
}
