import Foundation
import Observation
import SwiftUI

/// App-wide appearance. The choice is stored under Android's `dark_mode` key; no value means "follow the phone".
enum AppAppearance: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: tr("Sida telefoonka")
        case .light: tr("Iftiin")
        case .dark: tr("Madow")
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

/// General app preferences (Android key names).
@MainActor
@Observable
final class AppSettings {
    private enum Key {
        static let haptics = "haptics_enabled"
        static let dark = "dark_mode"
        static let language = "app_language"
        /// iOS reads the language of its own controls from here at the next launch.
        static let phoneLanguages = "AppleLanguages"
    }

    private let defaults: UserDefaults
    private let now: () -> Date

    /// Vibration while counting. On by default on iOS; Android starts with it off.
    private(set) var hapticsOn: Bool
    private(set) var appearance: AppAppearance
    private(set) var language: AppLanguage

    /// `phoneLanguage` is the language chosen for this app in the iPhone settings; it wins, as on Android.
    init(defaults: UserDefaults = .standard, phoneLanguage: AppLanguage? = nil, now: @escaping () -> Date = Date.init) {
        self.defaults = defaults
        self.now = now
        hapticsOn = defaults.object(forKey: Key.haptics) as? Bool ?? true
        switch defaults.object(forKey: Key.dark) as? Bool {
        case .some(true): appearance = .dark
        case .some(false): appearance = .light
        case .none: appearance = .system
        }
        language = phoneLanguage ?? AppLanguage(identifier: defaults.string(forKey: Key.language)) ?? .somali
    }

    /// The language set for this app only, never the general language of the phone.
    static func phoneLanguage(bundle: Bundle = .main) -> AppLanguage? {
        guard let id = bundle.bundleIdentifier,
              let own = UserDefaults.standard.persistentDomain(forName: id)?[Key.phoneLanguages] as? [String] else { return nil }
        return AppLanguage(identifier: own.first)
    }

    func setLanguage(_ new: AppLanguage) {
        language = new
        defaults.set(new.rawValue, forKey: Key.language)
        defaults.set([new.rawValue], forKey: Key.phoneLanguages)
    }

    func setHaptics(_ on: Bool) {
        hapticsOn = on
        defaults.set(on, forKey: Key.haptics)
    }

    /// Changing the appearance completes today's theme task (Android: setDarkMode).
    func setAppearance(_ new: AppAppearance) {
        guard new != appearance else { return }
        appearance = new
        switch new {
        case .system: defaults.removeObject(forKey: Key.dark)
        case .light: defaults.set(false, forKey: Key.dark)
        case .dark: defaults.set(true, forKey: Key.dark)
        }
        JourneyLog.add(JourneyKeys.theme, to: JourneyKeys.flags, in: defaults, now: now())
    }
}
