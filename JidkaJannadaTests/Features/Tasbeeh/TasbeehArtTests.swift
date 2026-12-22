import SwiftUI
import XCTest
@testable import JidkaJannada

@MainActor
final class TasbeehArtTests: XCTestCase {
    private let green = Color(rgb: 0x4CAF7A)

    private func isGreen(_ color: (red: Int, green: Int, blue: Int)) -> Bool {
        abs(color.red - 0x4C) < 30 && abs(color.green - 0xAF) < 30 && abs(color.blue - 0x7A) < 30
    }

    func testAllThirtyThreeBeadsRestInsideTheJar() {
        let glass = CGRect(x: 4, y: 20, width: 92, height: 140)
        let places = (0..<33).map { JarArt.restingPlace(of: $0, goal: 33, in: glass) }
        XCTAssertTrue(places.allSatisfy(glass.contains))
        XCTAssertEqual(Set(places.map { "\($0.x) \($0.y)" }).count, 33)
        XCTAssertGreaterThan(places[0].y, places[32].y, "The jar fills from the bottom")
        XCTAssertEqual(places[0].y, places[4].y)
    }

    func testJarFillsWithTheColourOfTheDhikr() throws {
        func share(_ count: Int) throws -> Double {
            let jar = JarArt(count: count, goal: 33, color: green, drop: Double(count)).background(.white)
            let image = try XCTUnwrap(ViewSnapshot.image(jar, width: 100, height: 160))
            return ViewSnapshot.share(in: image, region: CGRect(x: 15, y: 100, width: 70, height: 50), where: isGreen)
        }
        XCTAssertLessThan(try share(0), 0.05)
        XCTAssertGreaterThan(try share(15), 0.3)
    }

    func testBeadsLieOnTheStringAboveTheWheel() throws {
        let size = CGSize(width: 340, height: 160)
        for index in 0...BeadString.beads {
            let point = BeadString.point(at: CGFloat(index) / CGFloat(BeadString.beads), in: size)
            XCTAssertTrue(CGRect(origin: .zero, size: size).contains(point))
        }
        let image = try XCTUnwrap(ViewSnapshot.image(BeadString(shift: 0, color: green).background(.black), width: 340, height: 160))
        let first = BeadString.point(at: 0, in: size)
        let bead = try XCTUnwrap(ViewSnapshot.color(in: image, x: first.x + 2, y: first.y + 2))
        XCTAssertTrue(isGreen(bead), "\(bead)")
        // White wheel between two spokes.
        let wheel = try XCTUnwrap(ViewSnapshot.color(in: image, x: 170 + 9, y: 160 * 0.72 + 22))
        XCTAssertGreaterThan(min(wheel.red, wheel.green, wheel.blue), 220, "\(wheel)")
    }

    func testTreeIsAlwaysTheSameAndGrowsUpwards() {
        let tree = TreeShape(), again = TreeShape()
        XCTAssertEqual(tree.branches.map(\.end), again.branches.map(\.end))
        XCTAssertGreaterThan(tree.branches.count, 200)
        XCTAssertGreaterThan(tree.leaves.count, 500)
        XCTAssertGreaterThan(tree.bounds.height, 2)
        XCTAssertTrue(tree.leaves.allSatisfy { TreeShape.leafColors.indices.contains($0.color) })
        XCTAssertNotEqual(tree.branches.map(\.end), TreeShape(seed: 8).branches.map(\.end))
    }

    func testTreeAppearsWithProgress() throws {
        func leaves(_ progress: Double) throws -> Double {
            let view = TreeCanvas(shape: TreeShape(), progress: progress).background(.white)
            let image = try XCTUnwrap(ViewSnapshot.image(view, width: 300, height: 240))
            return ViewSnapshot.share(in: image, region: CGRect(x: 60, y: 20, width: 180, height: 120)) { $0.green > $0.red + 25 }
        }
        XCTAssertEqual(try leaves(0), 0)
        XCTAssertGreaterThan(try leaves(1), 0.1)
    }
}
