import Foundation
import Observation

/// General app preferences (Android key names).
@MainActor
@Observable
final class AppSettings {
    private enum Key {
        static let haptics = "haptics_enabled"
    }

    private let defaults: UserDefaults

    /// Vibration while counting. On by default on iOS; Android starts with it off.
    private(set) var hapticsOn: Bool

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        hapticsOn = defaults.object(forKey: Key.haptics) as? Bool ?? true
    }

    func setHaptics(_ on: Bool) {
        hapticsOn = on
        defaults.set(on, forKey: Key.haptics)
    }
}
