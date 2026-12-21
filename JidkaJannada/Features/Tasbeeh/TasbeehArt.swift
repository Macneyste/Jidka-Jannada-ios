import SwiftUI

/// A curved string of beads above a wheel; each count moves both a little (Android: BeadString).
struct BeadString: View, Animatable {
    static let beads = 15
    static let degreesPerTap = 10.0

    /// The number of counts. Values in between are drawn while a tap is animated.
    var shift: Double
    let color: Color

    var animatableData: Double {
        get { shift }
        set { shift = newValue }
    }

    var body: some View {
        Canvas { context, size in
            var string = Path()
            string.addLines((0...40).map { Self.point(at: CGFloat($0) / 40, in: size) })
            context.stroke(string, with: .color(Palette.brownMid), lineWidth: 1)

            let radius = size.width / CGFloat(Self.beads * 3)
            let phase = CGFloat(shift - shift.rounded(.down))
            for index in 0..<Self.beads {
                let center = Self.point(at: (CGFloat(index) + phase) / CGFloat(Self.beads), in: size)
                Bead.draw(in: context, center: center, radius: radius, color: color, shine: 0.45)
            }
            drawWheel(in: context, size: size)
        }
        .accessibilityHidden(true)
    }

    /// The place of a bead between 0 (left end) and 1 (right end) of the string.
    static func point(at t: CGFloat, in size: CGSize) -> CGPoint {
        CGPoint(x: size.width * (0.04 + 0.92 * t), y: size.height * (0.08 + 1.2 * t * (1 - t)))
    }

    private func drawWheel(in context: GraphicsContext, size: CGSize) {
        let radius = min(size.height * 0.25, size.width * 0.16)
        let circle = Path(ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2))
        var wheel = context.translated(x: size.width / 2, y: size.height * 0.72)
        wheel.fill(circle, with: .color(.white))
        wheel.stroke(circle, with: .color(Palette.brownMid), lineWidth: 2)
        wheel.rotate(by: .degrees(shift * Self.degreesPerTap))
        for index in 0..<8 {
            let angle = CGFloat(index) * .pi / 4
            wheel.stroke(
                Path(polygon: [.zero, CGPoint(x: radius * 0.88 * sin(angle), y: -radius * 0.88 * cos(angle))]),
                with: .color(Palette.sand), lineWidth: 1.5
            )
        }
        let ink = GraphicsContext.Shading.color(Color(rgb: 0x2F2418))
        wheel.stroke(
            Path(polygon: [CGPoint(x: 0, y: radius * 0.3), CGPoint(x: 0, y: -radius * 0.68)]), with: ink, lineWidth: 3
        )
        wheel.fill(
            Path(polygon: [
                CGPoint(x: 0, y: -radius * 0.92), CGPoint(x: -radius * 0.16, y: -radius * 0.62),
                CGPoint(x: radius * 0.16, y: -radius * 0.62),
            ]),
            with: ink
        )
        wheel.disc(center: .zero, radius: radius * 0.14, colors: [color, color])
    }
}

/// A glass jar that fills with beads, five in a row; the last bead drops in (Android: JarArt).
struct JarArt: View, Animatable {
    let count: Int
    let goal: Int
    let color: Color
    /// Follows `count` with a bounce.
    var drop: Double

    var animatableData: Double {
        get { drop }
        set { drop = newValue }
    }

    var body: some View {
        Canvas { context, size in
            let neck = size.height * 0.12
            let glass = CGRect(x: size.width * 0.04, y: neck, width: size.width * 0.92, height: size.height - neck - 1)
            let jar = Path(roundedRect: glass, cornerRadius: size.width * 0.22)
            context.fill(
                Path(roundedRect: CGRect(x: size.width * 0.22, y: 0, width: size.width * 0.56, height: neck * 0.7), cornerRadius: 3),
                with: .color(color)
            )
            context.fill(jar, with: .color(color.opacity(0.14)))
            context.stroke(jar, with: .color(color), lineWidth: 1.5)

            for index in 0..<count {
                var center = Self.restingPlace(of: index, goal: goal, in: glass)
                if index == count - 1 {
                    let fallen = min(max(drop - Double(count - 1), 0), 1.15)
                    center.y = neck + (center.y - neck) * CGFloat(fallen)
                }
                let row = Self.rowHeight(goal: goal, in: glass)
                Bead.draw(in: context, center: center, radius: row * 0.45, color: color, shine: 0.4)
            }
            context.stroke(
                Path(polygon: [
                    CGPoint(x: size.width * 0.14, y: neck + size.height * 0.12), CGPoint(x: size.width * 0.14, y: size.height * 0.7),
                ]),
                with: .color(.white.opacity(0.7)), lineWidth: 2
            )
        }
    }

    static let beadsPerRow = 5

    static func rowHeight(goal: Int, in glass: CGRect) -> CGFloat {
        let rows = CGFloat((goal + beadsPerRow - 1) / beadsPerRow)
        return min(glass.width * 0.8 / CGFloat(beadsPerRow), glass.height * 0.9 / rows)
    }

    /// Where a bead lies when it has landed, from the bottom row up.
    static func restingPlace(of index: Int, goal: Int, in glass: CGRect) -> CGPoint {
        let column = CGFloat(index % beadsPerRow) + 0.5
        let row = CGFloat(index / beadsPerRow) + 0.5
        return CGPoint(
            x: glass.minX + glass.width * 0.1 + glass.width * 0.8 / CGFloat(beadsPerRow) * column,
            y: glass.maxY - rowHeight(goal: goal, in: glass) * row - glass.height * 0.04
        )
    }
}

private enum Bead {
    static func draw(in context: GraphicsContext, center: CGPoint, radius: CGFloat, color: Color, shine: Double) {
        context.disc(center: center, radius: radius, colors: [color, color])
        let light = CGPoint(x: center.x - radius * 0.3, y: center.y - radius * 0.3)
        context.disc(center: light, radius: radius * 0.35, colors: [.white.opacity(shine), .white.opacity(shine)])
    }
}
