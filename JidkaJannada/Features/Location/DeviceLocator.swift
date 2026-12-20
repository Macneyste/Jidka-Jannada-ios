import CoreLocation
import Observation

/// Finds the approximate device location for prayer times and Qibla (Android: LocationProvider + LocationViewModel).
/// Permission is requested only when the user taps "Isticmaal goobtayda"; the coordinates stay on the device.
@MainActor
@Observable
final class DeviceLocator: NSObject, CLLocationManagerDelegate {
    enum Status: Equatable {
        case idle
        case busy
        /// Location permission was refused or is restricted.
        case denied
        /// Location services are off or no fix arrived.
        case failed
    }

    private(set) var status: Status = .idle
    private let manager = CLLocationManager()
    private var authorizationContinuation: CheckedContinuation<Void, Never>?
    private var locationContinuation: CheckedContinuation<CLLocation?, Never>?

    override init() {
        super.init()
        manager.delegate = self
        // A city-level fix is enough for prayer times and Qibla.
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    var isAuthorized: Bool {
        manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways
    }

    /// Finds the location and stores it in `settings`.
    /// - Parameter prompt: false when the app refreshes on opening, so no permission dialog appears then.
    @discardableResult
    func locate(into settings: PrayerSettings, prompt: Bool = true) async -> Bool {
        guard status != .busy else { return false }
        if manager.authorizationStatus == .notDetermined {
            guard prompt else { return false }
            status = .busy
            await withCheckedContinuation { continuation in
                authorizationContinuation = continuation
                manager.requestWhenInUseAuthorization()
            }
        }
        guard isAuthorized else {
            status = .denied
            return false
        }
        status = .busy
        let location = await withCheckedContinuation { continuation in
            locationContinuation = continuation
            manager.requestLocation()
        }
        guard let location else {
            status = .failed
            return false
        }
        let placemark = try? await CLGeocoder()
            .reverseGeocodeLocation(location, preferredLocale: Locale(identifier: "so"))
            .first
        settings.setDeviceLocation(DeviceLocation(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            name: placemark?.locality ?? placemark?.administrativeArea,
            country: placemark?.country
        ))
        status = .idle
        return true
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            guard self.manager.authorizationStatus != .notDetermined else { return }
            self.authorizationContinuation?.resume()
            self.authorizationContinuation = nil
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let latest = locations.last
        Task { @MainActor in
            self.locationContinuation?.resume(returning: latest)
            self.locationContinuation = nil
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            self.locationContinuation?.resume(returning: nil)
            self.locationContinuation = nil
        }
    }
}
