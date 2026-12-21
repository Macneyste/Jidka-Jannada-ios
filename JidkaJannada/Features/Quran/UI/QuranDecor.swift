import SwiftUI

/// Colours of the Quran index. It is dark green and gold in light and dark mode (Android: quran/QuranHomeDecor.kt).
enum QuranColors {
    static let background = Color(rgb: 0x001B14)
    static let highlight = Color(rgb: 0x00875A)
    static let gold = Color(rgb: 0xD4AF37)
    static let lightGold = Color(rgb: 0xF5D778)
    static let secondary = Color(rgb: 0xD8C6A5)
    static let arabic = Color(rgb: 0x3DDB9A)
    static let border = Color(rgb: 0x00D28C).opacity(0.3)
    static let goldLine = LinearGradient(colors: [gold, lightGold, gold], startPoint: .leading, endPoint: .trailing)
}

/// Behind the page title: a golden arch, a mosque with light behind it and a hanging lantern.
struct QuranHeaderBackdrop: View {
    var body: some View {
        Canvas { context, size in
            let width = size.width, height = size.height
            context.fill(
                Path(CGRect(origin: .zero, size: size)),
                with: .linearGradient(
                    Gradient(colors: [Color(rgb: 0x00402D), Color(rgb: 0x002A1F), QuranColors.background.opacity(0)]),
                    startPoint: .zero, endPoint: CGPoint(x: 0, y: height)
                )
            )
            Self.drawStars(in: context, size: size, outer: 16, inner: 10, step: CGSize(width: 64, height: 32), opacity: 0.05)

            let arch = Self.arch(in: size)
            context.stroke(arch, with: .color(QuranColors.gold.opacity(0.85)), lineWidth: 2.2)
            context.stroke(arch.offsetBy(dx: 0, dy: 9), with: .color(QuranColors.gold.opacity(0.35)), lineWidth: 1)

            // Reaches past the right edge as on Android; on wide screens it is limited by the height.
            let bottom = height * 0.84
            let mosqueWidth = min(width * 0.82, bottom * 2.6)
            let origin = CGPoint(x: width * 1.09 - mosqueWidth, y: bottom - MosqueShape.height(forWidth: mosqueWidth))
            context.glow(
                center: CGPoint(x: origin.x + mosqueWidth / 2, y: origin.y + 70), radius: 190,
                color: QuranColors.gold.opacity(0.34)
            )
            let scale = mosqueWidth / MosqueShape.size.width
            let moon = CGPoint(
                x: origin.x + MosqueShape.topCrescentCenter.x * scale,
                y: origin.y + MosqueShape.topCrescentCenter.y * scale
            )
            context.glow(center: moon, radius: 60, color: QuranColors.lightGold.opacity(0.55))
            MosqueShape.draw(
                in: context, origin: origin, width: mosqueWidth,
                color: Color(rgb: 0x012B20), crescentColor: QuranColors.lightGold
            )
            Lantern.draw(in: context, top: CGPoint(x: width * 0.94, y: 0), cord: 56, height: 46)
        }
        .mirroredArtwork()
    }

    /// Rows of thin stars, every second row moved by half a step.
    static func drawStars(in context: GraphicsContext, size: CGSize, outer: CGFloat, inner: CGFloat, step: CGSize, opacity: Double) {
        let star = Path.octagram(outer: outer, inner: inner)
        for (row, y) in stride(from: step.height * 0.7, to: size.height, by: step.height).enumerated() {
            let start = step.width * (row.isMultiple(of: 2) ? 0.44 : 0.94)
            for x in stride(from: start, to: size.width, by: step.width) {
                context.translated(x: x, y: y).stroke(star, with: .color(QuranColors.gold.opacity(opacity)), lineWidth: 1)
            }
        }
    }

    private static func arch(in size: CGSize) -> Path {
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: size.width * x, y: size.height * y) }
        var path = Path()
        path.move(to: point(0, 0.78))
        path.addCurve(to: point(0.26, 0.34), control1: point(0.10, 0.72), control2: point(0.20, 0.55))
        path.addCurve(to: point(0.44, 0.03), control1: point(0.31, 0.18), control2: point(0.36, 0.08))
        path.addCurve(to: point(0.78, 0.10), control1: point(0.54, 0.00), control2: point(0.66, 0.04))
        path.addCurve(to: point(1.00, 0.42), control1: point(0.90, 0.16), control2: point(0.98, 0.30))
        return path
    }
}

/// Left side of the "Sii wad akhriska" card: an arch, an open Quran on its stand and a small lantern.
struct ContinueCardArt: View {
    var body: some View {
        Canvas { context, size in
            let height = size.height, center: CGFloat = 62
            QuranHeaderBackdrop.drawStars(in: context, size: size, outer: 14, inner: 9, step: CGSize(width: 56, height: 28), opacity: 0.06)

            var arch = Path()
            arch.move(to: CGPoint(x: center - 42, y: height))
            arch.addLine(to: CGPoint(x: center - 42, y: height * 0.42))
            arch.addCurve(
                to: CGPoint(x: center, y: height * 0.06),
                control1: CGPoint(x: center - 42, y: height * 0.26), control2: CGPoint(x: center - 14, y: height * 0.20)
            )
            arch.addCurve(
                to: CGPoint(x: center + 42, y: height * 0.42),
                control1: CGPoint(x: center + 14, y: height * 0.20), control2: CGPoint(x: center + 42, y: height * 0.26)
            )
            arch.addLine(to: CGPoint(x: center + 42, y: height))
            context.stroke(arch, with: .color(QuranColors.gold.opacity(0.6)), lineWidth: 1.4)

            context.glow(center: CGPoint(x: center, y: height * 0.55), radius: 50, color: QuranColors.highlight.opacity(0.5))
            Self.drawQuranOnStand(in: context, center: CGPoint(x: center, y: height * 0.62), scale: 0.66)
            Lantern.draw(in: context, top: CGPoint(x: center - 30, y: 0), cord: 10, height: 28)
        }
        .mirroredArtwork()
    }

    private static func drawQuranOnStand(in context: GraphicsContext, center: CGPoint, scale: CGFloat) {
        var context = context
        context.translateBy(x: center.x, y: center.y)
        context.scaleBy(x: scale, y: scale)
        // Every shape is mirrored to make the other plank or page.
        func pair(_ points: [(CGFloat, CGFloat)]) -> [Path] {
            ([1, -1] as [CGFloat]).map { side in Path(polygon: points.map { CGPoint(x: $0.0 * side, y: $0.1) }) }
        }
        let gold = GraphicsContext.Shading.color(QuranColors.gold)
        for plank in pair([(-52, 4), (-40, -2), (46, 38), (34, 44)]) {
            context.fill(plank, with: .linearGradient(
                Gradient(colors: [Color(rgb: 0xB9702B), Color(rgb: 0x7A4318)]),
                startPoint: CGPoint(x: -52, y: -2), endPoint: CGPoint(x: 52, y: 44)
            ))
            context.stroke(plank, with: .color(QuranColors.gold.opacity(0.6)), lineWidth: 1)
        }
        for page in pair([(0, -2), (-58, -16), (-52, 28), (0, 30)]) {
            context.fill(page, with: .linearGradient(
                Gradient(colors: [Color(rgb: 0xFBF3D8), Color(rgb: 0xE8D9A8)]),
                startPoint: CGPoint(x: 0, y: -16), endPoint: CGPoint(x: 0, y: 30)
            ))
            context.stroke(page, with: gold, lineWidth: 1.3)
        }
        for panel in pair([(-5, 2), (-48, -9), (-44, 22), (-5, 24)]) {
            context.fill(panel, with: .color(Color(rgb: 0x0A6B4B).opacity(0.85)))
            context.stroke(panel, with: gold, lineWidth: 1)
        }
        for x: CGFloat in [-26, 26] {
            context.translated(x: x, y: 8)
                .stroke(.octagram(outer: 9, inner: 6), with: .color(QuranColors.lightGold.opacity(0.85)), lineWidth: 1)
        }
    }
}

/// A glowing lantern on a cord.
enum Lantern {
    static func draw(in context: GraphicsContext, top: CGPoint, cord: CGFloat, height: CGFloat) {
        let y = top.y + cord, x = top.x, width = height * 0.62
        let gold = GraphicsContext.Shading.color(QuranColors.gold)
        func line(from start: CGFloat, to end: CGFloat) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: x, y: start))
            path.addLine(to: CGPoint(x: x, y: end))
            return path
        }
        context.stroke(line(from: top.y, to: y), with: .color(QuranColors.lightGold.opacity(0.7)), lineWidth: 1)
        context.glow(center: CGPoint(x: x, y: y + height * 0.55), radius: height * 0.9, color: Color(rgb: 0xFFC94D).opacity(0.8))
        context.fill(
            Path(polygon: [
                CGPoint(x: x - width * 0.35, y: y + height * 0.18), CGPoint(x: x, y: y),
                CGPoint(x: x + width * 0.35, y: y + height * 0.18),
            ]),
            with: gold
        )
        let glass = Path(polygon: [
            CGPoint(x: x - width * 0.35, y: y + height * 0.18), CGPoint(x: x + width * 0.35, y: y + height * 0.18),
            CGPoint(x: x + width / 2, y: y + height * 0.5), CGPoint(x: x + width * 0.3, y: y + height * 0.9),
            CGPoint(x: x - width * 0.3, y: y + height * 0.9), CGPoint(x: x - width / 2, y: y + height * 0.5),
        ])
        context.fill(glass, with: .linearGradient(
            Gradient(colors: [Color(rgb: 0xFFE08A), Color(rgb: 0xE59A24)]),
            startPoint: CGPoint(x: x, y: y), endPoint: CGPoint(x: x, y: y + height)
        ))
        context.stroke(glass, with: gold, lineWidth: 1.2)
        context.stroke(line(from: y + height * 0.18, to: y + height * 0.9), with: gold, lineWidth: 1)
        context.fill(Path(CGRect(x: x - width * 0.3, y: y + height * 0.9, width: width * 0.6, height: 4)), with: gold)
    }
}

/// Number inside a gold eight-pointed star (Android: OctagramBadge).
struct OctagramBadge: View {
    let number: Int
    @ScaledMetric(relativeTo: .title3) private var size: CGFloat = 52

    var body: some View {
        Text(String(number))
            .font(.title3.bold().monospacedDigit())
            .minimumScaleFactor(0.6)
            .lineLimit(1)
            .foregroundStyle(.white)
            .frame(width: size * 0.66)
            .frame(width: size, height: size)
            .background {
                Canvas { context, area in
                    let radius = min(area.width, area.height) / 2 - 1
                    let star = Path.octagram(outer: radius, inner: radius * 0.82)
                    let centered = context.translated(x: area.width / 2, y: area.height / 2)
                    centered.fill(star, with: .color(QuranColors.background.opacity(0.55)))
                    centered.stroke(star, with: .color(QuranColors.gold), lineWidth: 1.6)
                }
            }
            .accessibilityHidden(true)
    }
}
