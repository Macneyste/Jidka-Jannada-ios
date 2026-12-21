import Foundation
import UserNotifications

/// Shared services, created once at launch and passed down to the screens.
@MainActor
final class AppContainer {
    let quran: QuranRepository
    let reading: ReadingStore
    let prayer: PrayerSettings
    let tasbeeh: TasbeehStore
    let names: NamesProgress
    let dua: DuaStore
    let adhkar: AdhkarStore
    let reminders: PrayerReminders
    let locator: DeviceLocator
    let usage: UsageStore
    let tracker: UsageTracker
    let journey: JourneyStore
    let settings: AppSettings
    let drawer: DrawerState

    init(
        defaults: UserDefaults,
        bundle: Bundle = .main,
        notifications: UNUserNotificationCenter? = .current(),
        phoneLanguage: AppLanguage? = nil
    ) {
        reminders = PrayerReminders(defaults: defaults, center: notifications)
        locator = DeviceLocator()
        usage = UsageStore(defaults: defaults)
        tracker = UsageTracker(store: usage)
        journey = JourneyStore(defaults: defaults)
        settings = AppSettings(defaults: defaults, phoneLanguage: phoneLanguage)
        drawer = DrawerState()
        names = NamesProgress(defaults: defaults)
        dua = DuaStore(defaults: defaults)
        adhkar = AdhkarStore(defaults: defaults)
        quran = QuranRepository(bundle: bundle)
        reading = ReadingStore(defaults: defaults)
        prayer = PrayerSettings(defaults: defaults)
        tasbeeh = TasbeehStore(defaults: defaults)
    }

    /// UI tests launch with `-ui-testing` and get empty, throw-away settings and no notification prompts.
    static func live(arguments: [String] = ProcessInfo.processInfo.arguments) -> AppContainer {
        guard arguments.contains("-ui-testing") else {
            return AppContainer(defaults: .standard, phoneLanguage: AppSettings.phoneLanguage())
        }
        let suite = "com.jidkajannada.ui-testing"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        defaults.removePersistentDomain(forName: suite)
        return AppContainer(defaults: defaults, notifications: nil)
    }
}
