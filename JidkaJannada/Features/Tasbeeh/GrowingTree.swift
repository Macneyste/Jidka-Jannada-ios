import SwiftUI

/// The shape of a tree in units of its trunk length, with the root at the origin (Android: GrowingTree.kt).
struct TreeShape {
    struct Branch {
        let start, control, end: CGPoint
        let width: CGFloat
        let depth: Int
    }

    struct Leaf {
        let center: CGPoint
        let size, angle, delay: CGFloat
        let color: Int
    }

    static let maxDepth = 7
    static let leafColors: [UInt32] = [0x2E6B33, 0x3F8A3C, 0x5AA648, 0x7DBB55, 0x255A2D]

    private(set) var branches: [Branch] = []
    private(set) var leaves: [Leaf] = []
    private(set) var fruits: [CGPoint] = []
    private(set) var bounds = CGRect.zero
    private var random: Randomness

    /// The same seed always grows the same tree.
    init(seed: UInt64 = 7) {
        random = Randomness(state: seed)
        grow(from: .zero, angle: -.pi / 2, length: 1, width: 0.2, depth: 0)
        let points = branches.map(\.end) + leaves.map(\.center) + [.zero]
        let xs = points.map(\.x), ys = points.map(\.y)
        let left = xs.min() ?? 0, top = ys.min() ?? 0
        bounds = CGRect(x: left, y: top, width: (xs.max() ?? 0) - left, height: -top)
    }

    private mutating func grow(from start: CGPoint, angle: CGFloat, length: CGFloat, width: CGFloat, depth: Int) {
        let end = CGPoint(x: start.x + cos(angle) * length, y: start.y + sin(angle) * length)
        let bend = (random.next() - 0.5) * length * 0.25
        let control = CGPoint(x: (start.x + end.x) / 2 + bend, y: (start.y + end.y) / 2)
        branches.append(Branch(start: start, control: control, end: end, width: width, depth: depth))
        if depth >= 4 {
            for _ in 0..<(depth == Self.maxDepth ? 9 : 3) {
                let center = CGPoint(x: end.x + (random.next() - 0.5) * 0.2, y: end.y + (random.next() - 0.5) * 0.2)
                leaves.append(Leaf(
                    center: center, size: 0.055 + random.next() * 0.045, angle: random.next() * 2 * .pi,
                    delay: random.next() * 0.18, color: Int(random.next() * CGFloat(Self.leafColors.count))
                ))
            }
        }
        guard depth < Self.maxDepth else {
            if random.next() < 0.12 { fruits.append(end) }
            return
        }
        let spread = 0.38 + random.next() * 0.28
        let left = length * (0.70 + random.next() * 0.12)
        grow(from: end, angle: angle - spread, length: left, width: width * 0.66, depth: depth + 1)
        let turn = spread * (0.8 + random.next() * 0.4), right = length * (0.70 + random.next() * 0.12)
        grow(from: end, angle: angle + turn, length: right, width: width * 0.66, depth: depth + 1)
        // Sometimes a branch in the middle, so the crown fills up.
        if (1...3).contains(depth), random.next() < 0.6 {
            let lean = (random.next() - 0.5) * 0.3
            grow(from: end, angle: angle + lean, length: length * 0.6, width: width * 0.5, depth: depth + 2)
        }
    }

    /// Small repeatable number source (SplitMix64) with values from 0 up to 1.
    private struct Randomness {
        var state: UInt64

        mutating func next() -> CGFloat {
            state &+= 0x9E37_79B9_7F4A_7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            z ^= z >> 31
            return CGFloat(z >> 11) / CGFloat(UInt64(1) << 53)
        }
    }
}

/// A tree that grows in about five seconds when the tasbeeh is complete.
struct GrowingTree: View {
    private static let shape = TreeShape()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress = 0.0

    var body: some View {
        TreeCanvas(shape: Self.shape, progress: progress)
            .onAppear {
                if reduceMotion { progress = 1 } else { withAnimation(.linear(duration: 5)) { progress = 1 } }
            }
            .accessibilityElement()
            .accessibilityLabel(tr("Geed koraya, calaamad dhammaystirka tasbeexda"))
            .accessibilityAddTraits(.isImage)
    }
}

struct TreeCanvas: View, Animatable {
    let shape: TreeShape
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    /// How far a part that starts at `start` and takes `length` has come, from 0 to 1.
    private func phase(_ start: Double, _ length: Double) -> CGFloat {
        CGFloat(min(max((progress - start) / length, 0), 1))
    }

    var body: some View {
        Canvas { context, size in
            let ground = size.height * 0.93
            let unit = min(size.width * 0.96 / (shape.bounds.width + 0.2), ground * 0.96 / (shape.bounds.height + 0.2))
            let origin = CGPoint(x: size.width / 2 - shape.bounds.midX * unit, y: ground)
            func place(_ point: CGPoint) -> CGPoint { CGPoint(x: origin.x + point.x * unit, y: origin.y + point.y * unit) }
            func oval(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) -> Path {
                Path(ellipseIn: CGRect(x: size.width * x, y: ground + size.height * y, width: size.width * width, height: size.height * height))
            }

            context.fill(oval(x: 0.18, y: -0.015, width: 0.64, height: 0.06), with: .color(Color(rgb: 0x7A5A3A)))
            context.fill(oval(x: 0.22, y: -0.022, width: 0.56, height: 0.035), with: .color(Color(rgb: 0x6C9E45)))

            for branch in shape.branches {
                let begin = Double(branch.depth) * 0.075
                let grown = phase(begin, 0.16)
                guard grown > 0 else { continue }
                var path = Path()
                path.move(to: place(branch.start))
                path.addQuadCurve(to: place(branch.end), control: place(branch.control))
                if grown < 1 { path = path.trimmedPath(from: 0, to: grown) }
                let width = branch.width * unit * (0.45 + 0.55 * phase(begin, 0.5))
                context.stroke(path, with: .color(Color(rgb: 0x4E3524)), style: StrokeStyle(lineWidth: width, lineCap: .round))
                if branch.depth < 3 {
                    context.stroke(path, with: .color(Color(rgb: 0x8A6444)), style: StrokeStyle(lineWidth: width * 0.35, lineCap: .round))
                }
            }

            for leaf in shape.leaves {
                let grown = phase(0.55 + Double(leaf.delay), 0.25)
                guard grown > 0 else { continue }
                let center = place(leaf.center)
                let width = leaf.size * unit * 1.5 * grown, height = width * 0.58
                let turn = CGAffineTransform(translationX: center.x, y: center.y).rotated(by: leaf.angle)
                let oval = Path(ellipseIn: CGRect(x: -width / 2, y: -height / 2, width: width, height: height)).applying(turn)
                context.fill(oval, with: .color(Color(rgb: TreeShape.leafColors[leaf.color])))
            }

            let ripe = phase(0.88, 0.12)
            if ripe > 0 {
                let orange = Color(rgb: 0xE08A1E)
                for fruit in shape.fruits {
                    context.disc(center: place(fruit), radius: unit * 0.045 * ripe, colors: [orange, orange])
                }
            }
        }
    }
}
