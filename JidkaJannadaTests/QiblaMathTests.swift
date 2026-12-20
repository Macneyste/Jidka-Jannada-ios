import XCTest
@testable import JidkaJannada

final class QiblaMathTests: XCTestCase {
    func testQiblaFromMogadishuIsNorthNorthWest() {
        let bearing = QiblaMath.bearing(latitude: 2.0469, longitude: 45.3182)
        XCTAssertTrue((343.0...347.0).contains(bearing), "bearing=\(bearing)")
    }

    func testQiblaFromLondon() {
        let bearing = QiblaMath.bearing(latitude: 51.5074, longitude: -0.1278)
        XCTAssertTrue((117.0...120.0).contains(bearing), "bearing=\(bearing)")
    }

    func testBearingStaysInRangeForAllCities() {
        for city in Cities.all {
            let bearing = QiblaMath.bearing(latitude: city.latitude, longitude: city.longitude)
            XCTAssertTrue((0..<360).contains(bearing), "\(city.id) \(bearing)")
        }
    }

    @MainActor
    func testInaccurateHeadingAsksForCalibration() {
        XCTAssertEqual(CompassHeading.status(forAccuracy: -1), .needsCalibration)
        XCTAssertEqual(CompassHeading.status(forAccuracy: 40), .needsCalibration)
        XCTAssertEqual(CompassHeading.status(forAccuracy: 10), .ready)
    }

    func testRelativeWrapsAround() {
        XCTAssertEqual(QiblaMath.relative(qibla: 5, heading: 355), 10, accuracy: 1e-9)
        XCTAssertEqual(QiblaMath.relative(qibla: 355, heading: 5), -10, accuracy: 1e-9)
        XCTAssertEqual(QiblaMath.relative(qibla: 90, heading: 90), 0, accuracy: 1e-9)
        XCTAssertEqual(QiblaMath.relative(qibla: 0, heading: 180), -180, accuracy: 1e-9)
    }
}
