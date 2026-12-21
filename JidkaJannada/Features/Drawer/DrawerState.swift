import Observation

/// Pages opened from the side menu.
enum DrawerDestination: String, Identifiable {
    case location, language, volume, settings, mosques, calendar, about

    var id: String { rawValue }
}

/// Whether the side menu is open, and the page it opened.
@MainActor
@Observable
final class DrawerState {
    private(set) var isOpen = false
    var destination: DrawerDestination?

    func open() { isOpen = true }

    func close() { isOpen = false }

    /// Closes the menu and shows the page (Android: onClose, then navigate).
    func show(_ destination: DrawerDestination) {
        isOpen = false
        self.destination = destination
    }
}
