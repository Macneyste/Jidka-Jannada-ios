import CoreLocation
import XCTest
@testable import JidkaJannada

@MainActor
final class MosqueSearchTests: XCTestCase {
    private let mogadishu = CLLocationCoordinate2D(latitude: 2.0469, longitude: 45.3182)

    func testNearestFirstWithoutUnnamedOrFarResults() {
        let result = MosqueSearch.nearest([
            (name: "Fog", coordinate: CLLocationCoordinate2D(latitude: 2.10, longitude: 45.3182), item: nil),
            (name: nil, coordinate: mogadishu, item: nil),
            (name: "Dhow", coordinate: CLLocationCoordinate2D(latitude: 2.05, longitude: 45.3182), item: nil),
            (name: "Hargeysa", coordinate: CLLocationCoordinate2D(latitude: 9.56, longitude: 44.065), item: nil),
        ], to: mogadishu)
        XCTAssertEqual(result.map(\.name), ["Dhow", "Fog"])
        XCTAssertEqual(result[0].meters, 343, accuracy: 10)
    }

    func testDistanceText() {
        func text(_ meters: Double) -> String {
            Mosque(name: "M", coordinate: mogadishu, meters: meters, mapItem: nil).distanceText
        }
        XCTAssertEqual(text(343), "340 m")
        XCTAssertEqual(text(2345), "2.3 km")
    }
}
