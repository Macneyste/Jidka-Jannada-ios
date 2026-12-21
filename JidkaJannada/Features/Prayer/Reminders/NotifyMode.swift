import UserNotifications

/// How a prayer reminder alerts (Android: NotifyMode, same keys).
enum NotifyMode: String, CaseIterable, Identifiable, Sendable {
    case sound, adhan, vibrate, silent

    var id: String { rawValue }

    /// Somali labels from the Android `strings.xml` (notif_mode_*).
    var title: String {
        switch self {
        case .sound: tr("Cod")
        case .adhan: tr("Aadaan")
        case .vibrate: tr("Gariir")
        case .silent: tr("Aamus")
        }
    }

    /// iOS has no "vibrate only" setting, so that mode plays a silent file and the phone vibrates with it.
    static let silentFile = "silence.wav"

    /// The adhan plays the system sound until the owner approves a licensed recording.
    var notificationSound: UNNotificationSound? {
        switch self {
        case .sound, .adhan: .default
        case .vibrate: UNNotificationSound(named: UNNotificationSoundName(Self.silentFile))
        case .silent: nil
        }
    }
}

/// Shows reminders as banners while the app is open too.
final class ForegroundNotifications: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list, .sound])
    }
}
