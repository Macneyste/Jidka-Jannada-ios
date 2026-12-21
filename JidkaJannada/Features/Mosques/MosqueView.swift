import MapKit
import SwiftUI

/// "Masjidka ku dhow": map and list of mosques near the chosen place (Android opens the maps app instead).
struct MosqueView: View {
    @Environment(PrayerSettings.self) private var settings
    @State private var search = MosqueSearch()
    @State private var attempt = 0

    private var place: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: settings.city.latitude, longitude: settings.city.longitude)
    }

    var body: some View {
        List {
            Section {
                NavigationLink {
                    LocationView()
                } label: {
                    Label(settings.city.nameSomali, systemImage: "mappin.circle.fill")
                }
                .accessibilityIdentifier("mosque.place")
            } footer: {
                Text(tr("Raadintu internet ayay u baahan tahay. Goobtan waxaa loo diraa Apple Maps si masaajidda ku dhow loo helo."))
            }

            Section {
                switch search.phase {
                case .loading:
                    HStack {
                        ProgressView()
                        Text(tr("Waa la soo rarayaa…")).foregroundStyle(Palette.brownMid)
                    }
                case .failed:
                    Text(tr("Masaajidda lama soo heli karin. Hubi internetka.")).foregroundStyle(Palette.errorRed)
                    Button(tr("Isku day mar kale")) { attempt += 1 }
                case .loaded where search.mosques.isEmpty:
                    Text(tr("Masjid lagama helin agagaarka.")).foregroundStyle(Palette.brownMid)
                case .loaded:
                    map
                    ForEach(search.mosques) { row($0) }
                }
            }
        }
        .tint(Palette.green)
        .scrollContentBackground(.hidden)
        .background(Palette.creamPanel)
        .navigationTitle(tr("Masjidka ku dhow"))
        .task(id: "\(place.latitude),\(place.longitude),\(attempt)") {
            await search.search(near: place)
        }
    }

    private var map: some View {
        Map {
            ForEach(search.mosques) { mosque in
                Marker(mosque.name, systemImage: "moon.stars.fill", coordinate: mosque.coordinate)
                    .tint(Palette.green)
            }
        }
        .frame(height: 260)
        .listRowInsets(EdgeInsets())
        .id(search.mosques.first?.id)
    }

    private func row(_ mosque: Mosque) -> some View {
        Button {
            mosque.mapItem?.openInMaps()
        } label: {
            HStack {
                Text(mosque.name).foregroundStyle(Palette.brownInk)
                Spacer(minLength: 8)
                Text(mosque.distanceText).font(.subheadline.monospacedDigit()).foregroundStyle(Palette.brownMid)
                Image(systemName: "arrow.triangle.turn.up.right.diamond").foregroundStyle(Palette.green).accessibilityHidden(true)
            }
        }
        .accessibilityHint(tr("Ka fur Apple Maps"))
    }
}
