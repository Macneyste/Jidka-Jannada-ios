import CoreLocation
import Observation

/// Device heading from the magnetometer. Uses true north when iOS can provide it,
/// otherwise magnetic north. No location permission is requested.
@MainActor
@Observable
final class CompassHeading: NSObject, CLLocationManagerDelegate {
    enum Status: Equatable {
        case unavailable
        case waiting
        case needsCalibration
        case ready
    }

    private(set) var heading: Double?
    private(set) var status: Status
    private let manager = CLLocationManager()

    /// Readings less accurate than this ask the user to calibrate.
    static let maximumAccuracy = 25.0

    override init() {
        status = CLLocationManager.headingAvailable() ? .waiting : .unavailable
        super.init()
        manager.delegate = self
        manager.headingFilter = 1
    }

    func start() {
        guard CLLocationManager.headingAvailable() else {
            status = .unavailable
            return
        }
        manager.startUpdatingHeading()
    }

    func stop() {
        manager.stopUpdatingHeading()
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        let value = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
        let accuracy = newHeading.headingAccuracy
        Task { @MainActor in
            self.heading = value
            self.status = Self.status(forAccuracy: accuracy)
        }
    }

    nonisolated func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool {
        true
    }

    static func status(forAccuracy accuracy: Double) -> Status {
        accuracy < 0 || accuracy > maximumAccuracy ? .needsCalibration : .ready
    }
}
