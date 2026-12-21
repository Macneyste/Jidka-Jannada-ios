import Foundation
import Observation
import SwiftUI

/// App-wide appearance. The choice is stored under Android's `dark_mode` key; no value means "follow the phone".
enum AppAppearance: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "Sida telefoonka"
        case .light: "Iftiin"
        case .dark: "Madow"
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
    }

    private let defaults: UserDefaults
    private let now: () -> Date

    /// Vibration while counting. On by default on iOS; Android starts with it off.
    private(set) var hapticsOn: Bool
    private(set) var appearance: AppAppearance

    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init) {
        self.defaults = defaults
        self.now = now
        hapticsOn = defaults.object(forKey: Key.haptics) as? Bool ?? true
        switch defaults.object(forKey: Key.dark) as? Bool {
        case .some(true): appearance = .dark
        case .some(false): appearance = .light
        case .none: appearance = .system
        }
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
