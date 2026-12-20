import Foundation
import Observation
import SwiftUI

/// Seconds spent per area and in the whole app, kept on the device only (Android: SettingsStore.addUsage / dailyUsage).
@MainActor
@Observable
final class UsageStore {
    private let defaults: UserDefaults
    private let now: () -> Date
    /// Bumped on every write so screens showing totals refresh.
    private(set) var revision = 0

    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init) {
        self.defaults = defaults
        self.now = now
    }

    /// Area time is filed under the device's local date, as on Android.
    func add(seconds: Int, area: UsageArea) {
        add(seconds: seconds, name: area.rawValue, dateKey: StatsCalc.dateKey(CivilDate(now(), in: .current)))
    }

    /// Whole app time is filed under the Mogadishu date of the daily journey.
    func addAppTime(seconds: Int) {
        add(seconds: seconds, name: UsageCalc.appTime, dateKey: StatsCalc.dateKey(CivilDate(now(), in: UsageCalc.journeyZone)))
    }

    func daily() -> [String: [String: Int]] {
        UsageCalc.dailyUsage(from: defaults.dictionaryRepresentation())
    }

    func summary() -> UsageSummary {
        UsageCalc.summarize(daily(), today: CivilDate(now(), in: .current))
    }

    func weekAppMinutes() -> Int {
        UsageCalc.weekAppMinutes(daily(), today: CivilDate(now(), in: UsageCalc.journeyZone))
    }

    private func add(seconds: Int, name: String, dateKey: String) {
        guard seconds > 0 else { return }
        let key = "\(UsageCalc.timePrefix)\(dateKey)_\(name)"
        defaults.set(defaults.integer(forKey: key) + seconds, forKey: key)
        revision += 1
    }
}

/// Times the open area and the whole app while the app is active (Android: TrackUsage / TrackAppTime).
/// Screens call `enter` and `leave`; the app calls `setActive` on scene changes and `flush` every 15 seconds.
@MainActor
@Observable
final class UsageTracker {
    private let store: UsageStore
    private let uptime: () -> TimeInterval
    @ObservationIgnored private(set) var area: UsageArea?
    @ObservationIgnored private var areaStart: TimeInterval?
    @ObservationIgnored private var appStart: TimeInterval?
    @ObservationIgnored private(set) var isActive = false

    static let flushInterval: Duration = .seconds(15)

    init(store: UsageStore, uptime: @escaping () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }) {
        self.store = store
        self.uptime = uptime
    }

    func setActive(_ active: Bool) {
        guard active != isActive else { return }
        if active {
            isActive = true
            appStart = uptime()
            areaStart = area == nil ? nil : appStart
        } else {
            flush()
            isActive = false
            appStart = nil
            areaStart = nil
        }
    }

    func enter(_ newArea: UsageArea) {
        guard newArea != area else { return }
        flushArea()
        area = newArea
        areaStart = isActive ? uptime() : nil
    }

    /// Ignored unless `oldArea` is still the open one, so a new screen that appeared first keeps counting.
    func leave(_ oldArea: UsageArea) {
        guard oldArea == area else { return }
        flushArea()
        area = nil
        areaStart = nil
    }

    func flush() {
        flushArea()
        if let start = appStart, isActive {
            appStart = start + Double(record(since: start) { store.addAppTime(seconds: $0) })
        }
    }

    private func flushArea() {
        guard isActive, let current = area, let start = areaStart else { return }
        areaStart = start + Double(record(since: start) { store.add(seconds: $0, area: current) })
    }

    /// Stores the whole seconds since `start` and returns them; the remainder keeps counting.
    private func record(since start: TimeInterval, _ save: (Int) -> Void) -> Int {
        let seconds = Int(uptime() - start)
        guard seconds > 0 else { return 0 }
        save(seconds)
        return seconds
    }
}

private struct UsageTracking: ViewModifier {
    let area: UsageArea
    @Environment(UsageTracker.self) private var tracker

    func body(content: Content) -> some View {
        content
            .onAppear { tracker.enter(area) }
            .onDisappear { tracker.leave(area) }
    }
}

extension View {
    /// Counts the time this screen is open towards `area` (Android: UsageCalc.areaOf(route)).
    func tracksUsage(_ area: UsageArea) -> some View {
        modifier(UsageTracking(area: area))
    }
}
