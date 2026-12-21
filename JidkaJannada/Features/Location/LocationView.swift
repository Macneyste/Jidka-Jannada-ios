import SwiftUI

/// "Isticmaal goobtayda" and its result; asks for location only when tapped (Android: loc_* strings).
struct LocationControls: View {
    let onChange: () -> Void

    @Environment(PrayerSettings.self) private var settings
    @Environment(DeviceLocator.self) private var locator

    var body: some View {
        Group {
            Button {
                Task {
                    if await locator.locate(into: settings) { onChange() }
                }
            } label: {
                HStack {
                    Label(locator.status == .busy ? tr("Waa la raadinayaa…") : tr("Isticmaal goobtayda"), systemImage: "location.fill")
                    Spacer()
                    if locator.status == .busy { ProgressView() }
                }
            }
            .disabled(locator.status == .busy)
            .accessibilityIdentifier("prayer.locate")

            if settings.usesDeviceLocation, let location = settings.deviceLocation {
                Text(([tr("Waqtiyada waxaa lagu xisaabiyay goobtaada hadda.")] + [location.name, location.country].compactMap { $0 }).joined(separator: " · "))
                    .font(.footnote)
                    .foregroundStyle(Palette.brownMid)
            }
            switch locator.status {
            case .denied:
                Text(tr("Goobta lama oggolaan. Dooro magaalo, ama u oggolow Location dejimaha app-ka."))
                    .font(.footnote)
                    .foregroundStyle(Palette.errorRed)
                Button(tr("Fur dejimaha app-ka")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                }
            case .failed:
                Text(tr("Goobta lama helin. Hubi inuu Location shidan yahay, ama dooro magaalo."))
                    .font(.footnote)
                    .foregroundStyle(Palette.errorRed)
            case .idle, .busy:
                EmptyView()
            }
        }
    }
}

/// Choose the place used for prayer times and Qibla (Android: LocationPickerScreen, without place search).
struct LocationView: View {
    @Environment(PrayerSettings.self) private var settings
    @Environment(PrayerReminders.self) private var reminders

    private var usesGPS: Bool { settings.usesDeviceLocation && settings.deviceLocation != nil }

    var body: some View {
        List {
            Section {
                LocationControls(onChange: reschedule)
            } footer: {
                Text(tr("Goobtaadu waxay ka caawinaysaa in si sax ah loo xisaabiyo waqtiga salaadda."))
            }
            Section(tr("Dooro magaalada")) {
                ForEach(Cities.all) { city in
                    let selected = !usesGPS && city.id == settings.selectedCity.id
                    Button {
                        settings.select(city: city)
                        reschedule()
                    } label: {
                        HStack {
                            Text(city.nameSomali).foregroundStyle(Palette.brownInk)
                            Spacer()
                            if selected { Image(systemName: "checkmark").foregroundStyle(Palette.green) }
                        }
                        .contentShape(Rectangle())
                    }
                    .accessibilityAddTraits(selected ? .isSelected : [])
                    .accessibilityIdentifier("location.\(city.id)")
                }
            }
        }
        .tint(Palette.green)
        .scrollContentBackground(.hidden)
        .background(Palette.creamPanel)
        .navigationTitle(tr("Dooro Goobtaada"))
    }

    private func reschedule() {
        Task { await reminders.reschedule(settings: settings) }
    }
}
