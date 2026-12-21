import SwiftUI

/// Small drawing helpers shared by the decorative canvases.
extension GraphicsContext {
    /// A disc whose colour changes from the centre to the edge.
    func disc(center: CGPoint, radius: CGFloat, colors: [Color]) {
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        fill(
            Path(ellipseIn: rect),
            with: .radialGradient(Gradient(colors: colors), center: center, startRadius: 0, endRadius: radius)
        )
    }

    /// Light that fades out towards the edge.
    func glow(center: CGPoint, radius: CGFloat, color: Color) {
        disc(center: center, radius: radius, colors: [color, color.opacity(0)])
    }

    func translated(x: CGFloat, y: CGFloat) -> GraphicsContext {
        var copy = self
        copy.translateBy(x: x, y: y)
        return copy
    }
}

extension Path {
    /// Closed shape through the given points.
    init(polygon points: [CGPoint]) {
        self.init()
        addLines(points)
        closeSubpath()
    }

    /// Eight-pointed star around the origin (Android: octagram).
    static func octagram(outer: CGFloat, inner: CGFloat) -> Path {
        Path(polygon: (0..<16).map { index in
            let radius = index.isMultiple(of: 2) ? outer : inner
            let angle = CGFloat(index) * .pi / 8 - .pi / 2
            return CGPoint(x: radius * cos(angle), y: radius * sin(angle))
        })
    }
}

extension View {
    /// Canvases are drawn for left-to-right pages; this mirrors them as a whole in Arabic.
    func mirroredArtwork() -> some View {
        environment(\.layoutDirection, .leftToRight)
            .flipsForRightToLeftLayoutDirection(true)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
