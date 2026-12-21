import CoreLocation
import MapKit
import Observation

struct Mosque: Identifiable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
    /// Straight-line distance from the place searched.
    let meters: Double
    let mapItem: MKMapItem?

    var distanceText: String {
        meters < 1000 ? "\(Int((meters / 10).rounded()) * 10) m" : String(format: "%.1f km", meters / 1000)
    }
}

/// Finds mosques near a place with Apple Maps. Runs only while the page is open.
@MainActor
@Observable
final class MosqueSearch {
    enum Phase: Equatable {
        case loading, loaded, failed
    }

    /// Results further away than this are not "near".
    static let maximumMeters = 50_000.0

    private(set) var phase: Phase = .loading
    private(set) var mosques: [Mosque] = []

    func search(near place: CLLocationCoordinate2D) async {
        phase = .loading
        mosques = []
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = "mosque"
        request.resultTypes = .pointOfInterest
        request.region = MKCoordinateRegion(center: place, latitudinalMeters: 10_000, longitudinalMeters: 10_000)
        do {
            let response = try await MKLocalSearch(request: request).start()
            guard !Task.isCancelled else { return }
            mosques = Self.nearest(response.mapItems.map { ($0.name, $0.placemark.coordinate, $0) }, to: place)
            phase = .loaded
        } catch {
            guard !Task.isCancelled else { return }
            // "Nothing found" is an answer, not a failure.
            phase = (error as? MKError)?.code == .placemarkNotFound ? .loaded : .failed
        }
    }

    /// Named results within range, nearest first.
    static func nearest(
        _ items: [(name: String?, coordinate: CLLocationCoordinate2D, item: MKMapItem?)],
        to place: CLLocationCoordinate2D
    ) -> [Mosque] {
        let origin = CLLocation(latitude: place.latitude, longitude: place.longitude)
        return items.compactMap { entry -> Mosque? in
            guard let name = entry.name, !name.isEmpty else { return nil }
            let meters = origin.distance(from: CLLocation(latitude: entry.coordinate.latitude, longitude: entry.coordinate.longitude))
            guard meters <= maximumMeters else { return nil }
            return Mosque(name: name, coordinate: entry.coordinate, meters: meters, mapItem: entry.item)
        }
        .sorted { $0.meters < $1.meters }
    }
}
