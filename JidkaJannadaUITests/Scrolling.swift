import XCTest

extension XCUIApplication {
    /// Scrolls down in small steps until the element can be tapped. A full swipe can carry a list row past the top,
    /// where the list removes it.
    @MainActor
    @discardableResult
    func reveal(_ element: XCUIElement, steps: Int = 15) -> Bool {
        for _ in 0..<steps {
            if element.exists && element.isHittable { return true }
            coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.65))
                .press(forDuration: 0.05, thenDragTo: coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45)))
        }
        return element.exists && element.isHittable
    }
}
