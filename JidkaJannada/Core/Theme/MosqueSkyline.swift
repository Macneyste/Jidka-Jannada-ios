import SwiftUI

/// Mosque silhouette with domes, minarets and crescents, aligned to the trailing edge (Android: core/ui/Skyline.kt).
struct MosqueSkyline: View {
    let color: Color

    var body: some View {
        Canvas { context, size in
            context.fill(Self.path(in: size), with: .color(color))
        }
        .accessibilityHidden(true)
    }

    static func path(in size: CGSize) -> Path {
        let height = size.height
        let unit = min(size.width, height * 2.2)
        let left = size.width - unit
        func x(_ fraction: CGFloat) -> CGFloat { left + unit * fraction }

        var path = Path()
        path.addRect(CGRect(x: x(0.14), y: height * 0.78, width: unit * 0.74, height: height * 0.22))
        addDome(to: &path, centerX: x(0.50), baseY: height * 0.79, width: unit * 0.30, height: height * 0.42)
        addDome(to: &path, centerX: x(0.27), baseY: height * 0.79, width: unit * 0.17, height: height * 0.24)
        addDome(to: &path, centerX: x(0.73), baseY: height * 0.79, width: unit * 0.17, height: height * 0.24)
        addCrescent(to: &path, center: CGPoint(x: x(0.50), y: height * 0.30), radius: height * 0.055)

        let minarets: [(x: CGFloat, top: CGFloat)] = [(0.10, 0.40), (0.36, 0.30), (0.64, 0.30), (0.92, 0.20)]
        for minaret in minarets {
            let width = unit * 0.034
            let center = x(minaret.x)
            path.addRect(CGRect(x: center - width / 2, y: height * minaret.top, width: width, height: height * (1 - minaret.top)))
            path.addRect(CGRect(x: center - width * 0.85, y: height * (minaret.top + 0.10), width: width * 1.7, height: height * 0.025))
            addDome(to: &path, centerX: center, baseY: height * minaret.top, width: width * 1.35, height: height * 0.10)
            addCrescent(to: &path, center: CGPoint(x: center, y: height * (minaret.top - 0.135)), radius: height * 0.030)
        }
        return path
    }

    private static func addDome(to path: inout Path, centerX: CGFloat, baseY: CGFloat, width: CGFloat, height: CGFloat) {
        path.move(to: CGPoint(x: centerX - width / 2, y: baseY))
        path.addCurve(
            to: CGPoint(x: centerX, y: baseY - height),
            control1: CGPoint(x: centerX - width * 0.62, y: baseY - height * 0.6),
            control2: CGPoint(x: centerX - width * 0.12, y: baseY - height * 0.72)
        )
        path.addCurve(
            to: CGPoint(x: centerX + width / 2, y: baseY),
            control1: CGPoint(x: centerX + width * 0.12, y: baseY - height * 0.72),
            control2: CGPoint(x: centerX + width * 0.62, y: baseY - height * 0.6)
        )
        path.closeSubpath()
    }

    private static func addCrescent(to path: inout Path, center: CGPoint, radius r: CGFloat) {
        path.move(to: CGPoint(x: center.x, y: center.y - r))
        path.addCurve(
            to: CGPoint(x: center.x, y: center.y + r),
            control1: CGPoint(x: center.x - r * 1.35, y: center.y - r),
            control2: CGPoint(x: center.x - r * 1.35, y: center.y + r)
        )
        path.addCurve(
            to: CGPoint(x: center.x + r, y: center.y + r * 0.25),
            control1: CGPoint(x: center.x + r * 0.5, y: center.y + r),
            control2: CGPoint(x: center.x + r * 0.9, y: center.y + r * 0.6)
        )
        path.addCurve(
            to: CGPoint(x: center.x, y: center.y - r),
            control1: CGPoint(x: center.x - r * 0.55, y: center.y + r * 0.8),
            control2: CGPoint(x: center.x - r * 0.75, y: center.y - r * 0.55)
        )
        path.closeSubpath()
    }
}
