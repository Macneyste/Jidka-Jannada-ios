import XCTest

extension XCUIApplication {
    /// Scrolls in small steps until the whole element lies between the navigation bar and the tab bar.
    /// `isHittable` alone is not enough: a row under the tab bar counts as hittable, but the tap goes to a tab.
    /// A full swipe can also carry a list row past the top, where the list removes it.
    @MainActor
    @discardableResult
    func reveal(_ element: XCUIElement, steps: Int = 20) -> Bool {
        for step in 0...steps {
            let bar = navigationBars.firstMatch, tabs = tabBars.firstMatch
            let top = bar.exists ? bar.frame.maxY : frame.minY
            let bottom = tabs.exists ? tabs.frame.minY : frame.maxY
            let found = element.exists
            if found, element.isHittable, element.frame.minY >= top - 1, element.frame.maxY <= bottom + 1 { return true }
            guard step < steps else { break }
            let up = found && element.frame.midY < (top + bottom) / 2
            coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: up ? 0.45 : 0.62))
                .press(forDuration: 0.05, thenDragTo: coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: up ? 0.62 : 0.45)))
        }
        return false
    }
}
