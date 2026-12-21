import SwiftUI

/// Detailed mosque silhouette on a 2000 × 667 grid: a central dome, two tall and two short minarets, side domes,
/// windows and doors (Android: core/ui/MosqueSilhouette.kt).
enum MosqueShape {
    static let size = CGSize(width: 2000, height: 667)
    static let topCrescentCenter = CGPoint(x: 1005, y: 64)
    static let topCrescent = crescent(x: 1005, y: 64, radius: 50)

    static func height(forWidth width: CGFloat) -> CGFloat { width * size.height / size.width }

    static func draw(in context: GraphicsContext, origin: CGPoint, width: CGFloat, color: Color, crescentColor: Color) {
        var context = context
        context.translateBy(x: origin.x, y: origin.y)
        context.scaleBy(x: width / size.width, y: width / size.width)
        // The openings are cut out of a layer, so the light behind the mosque shines through them.
        context.drawLayer { layer in
            for part in body { layer.fill(part, with: .color(color)) }
            layer.blendMode = .destinationOut
            for opening in openings { layer.fill(opening, with: .color(.black)) }
        }
        context.fill(topCrescent, with: .color(crescentColor))
    }

    private static let body: [Path] = {
        var parts = [
            rect(215, 575, 1785, 645), rect(512, 482, 1488, 645), rect(825, 405, 1175, 500),
            onion(x: 1000, base: 415, half: 170, top: 178), rect(984, 150, 1016, 200),
            circle(1000, 152, 17), rect(997, 104, 1003, 150),
        ]
        for x: CGFloat in [560, 1440] {
            parts += [
                rect(x - 48, 275, x + 48, 582), rect(x - 54, 262, x + 54, 282), rect(x - 56, 236, x + 56, 264),
                onion(x: x, base: 226, half: 47, top: 168), rect(x - 3, 134, x + 3, 174), circle(x, 148, 8),
            ]
        }
        for x: CGFloat in [427, 1573] {
            parts += [
                rect(x - 34, 396, x + 34, 582), rect(x - 40, 372, x + 40, 398),
                onion(x: x, base: 368, half: 35, top: 326), rect(x - 2.5, 296, x + 2.5, 332), circle(x, 306, 6),
            ]
        }
        for x: CGFloat in [730, 1270] {
            parts += [
                onion(x: x, base: 492, half: 86, top: 346), rect(x - 4, 322, x + 4, 352), circle(x, 322, 8),
                crescent(x: x + 4, y: 312, radius: 13),
            ]
        }
        for x: CGFloat in [305, 1695] {
            parts += [
                onion(x: x, base: 570, half: 70, top: 462), rect(x - 3, 440, x + 3, 468),
                crescent(x: x + 3, y: 438, radius: 10),
            ]
        }
        return parts
    }()

    private static let openings: [Path] = {
        var parts: [Path] = []
        for x: CGFloat in [560, 1440] { parts += ([-33, -9, 15] as [CGFloat]).map { arch(left: x + $0, top: 240, width: 18, bottom: 262) } }
        for x: CGFloat in [427, 1573] { parts += ([-20, -4, 12] as [CGFloat]).map { arch(left: x + $0, top: 376, width: 12, bottom: 396) } }
        parts += (0..<8).map { arch(left: 872 + CGFloat($0) * 36.5, top: 434, width: 17, bottom: 462) }
        for index in 0..<5 {
            let left = 588 + CGFloat(index) * 49.5
            parts.append(arch(left: left, top: 545, width: 30, bottom: 598))
            parts.append(arch(left: 2000 - left - 30, top: 545, width: 30, bottom: 598))
        }
        parts.append(arch(left: 962, top: 514, width: 88, bottom: 648))
        parts.append(arch(left: 898, top: 536, width: 46, bottom: 648))
        parts.append(arch(left: 1056, top: 536, width: 46, bottom: 648))
        return parts
    }()

    private static func rect(_ left: CGFloat, _ top: CGFloat, _ right: CGFloat, _ bottom: CGFloat) -> Path {
        Path(CGRect(x: left, y: top, width: right - left, height: bottom - top))
    }

    private static func circle(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
    }

    private static func onion(x: CGFloat, base: CGFloat, half: CGFloat, top: CGFloat) -> Path {
        let height = base - top
        var path = Path()
        path.move(to: CGPoint(x: x - half, y: base))
        path.addCurve(
            to: CGPoint(x: x, y: top),
            control1: CGPoint(x: x - half * 1.08, y: base - height * 0.55),
            control2: CGPoint(x: x - half * 0.30, y: base - height * 0.74)
        )
        path.addCurve(
            to: CGPoint(x: x + half, y: base),
            control1: CGPoint(x: x + half * 0.30, y: base - height * 0.74),
            control2: CGPoint(x: x + half * 1.08, y: base - height * 0.55)
        )
        path.closeSubpath()
        return path
    }

    /// A circle with a slightly smaller one cut out towards the top right.
    private static func crescent(x: CGFloat, y: CGFloat, radius: CGFloat) -> Path {
        circle(x, y, radius).subtracting(circle(x + radius * 0.276, y - radius * 0.25, radius * 0.86))
    }

    private static func arch(left: CGFloat, top: CGFloat, width: CGFloat, bottom: CGFloat) -> Path {
        let height = bottom - top
        var path = Path()
        path.move(to: CGPoint(x: left, y: bottom))
        path.addLine(to: CGPoint(x: left, y: top + height * 0.38))
        path.addQuadCurve(to: CGPoint(x: left + width / 2, y: top), control: CGPoint(x: left, y: top + height * 0.04))
        path.addQuadCurve(to: CGPoint(x: left + width, y: top + height * 0.38), control: CGPoint(x: left + width, y: top + height * 0.04))
        path.addLine(to: CGPoint(x: left + width, y: bottom))
        path.closeSubpath()
        return path
    }
}
