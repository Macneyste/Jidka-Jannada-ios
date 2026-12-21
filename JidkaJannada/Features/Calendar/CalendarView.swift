import SwiftUI

/// Explains the calendar export and adds today's or the next seven days' prayers (Android: "Ku dar Google Calendar").
struct CalendarView: View {
    @Environment(PrayerSettings.self) private var settings
    @State private var days = 1
    @State private var busy = false
    @State private var outcome: PrayerCalendar.Outcome?

    var body: some View {
        let events = PrayerCalendar.events(settings: settings, days: days)
        List {
            Section {
                Picker(tr("Maalmaha"), selection: $days) {
                    Text(tr("Maanta")).tag(1)
                    Text(tr("7 maalmood")).tag(7)
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
                ForEach(events.prefix(5), id: \.start) { event in
                    HStack {
                        Text(event.prayer.name).foregroundStyle(Palette.brownInk)
                        Spacer()
                        Text(time(event.start)).font(.body.monospacedDigit()).foregroundStyle(Palette.green)
                    }
                    .accessibilityElement(children: .combine)
                }
                if events.isEmpty {
                    Text(tr("Salaadaha maanta way wada dhammaadeen. Dooro 7 maalmood.")).foregroundStyle(Palette.brownMid)
                }
            } header: {
                Text(settings.city.nameSomali)
            } footer: {
                Text(tr("Waqtiyada salaadda waxaa lagu darayaa kalandarka iPhone-kaaga. App-ku kalandarkaaga ma akhriyo; wuxuu kaliya ku darayaa salaadaha. Haddii aad mar kale ku darto, way soo labanlaabmayaan."))
            }

            Section {
                Button {
                    Task { await add(events) }
                } label: {
                    HStack {
                        Label(tr("Ku dar \(events.count) salaadood"), systemImage: "calendar.badge.plus")
                        Spacer()
                        if busy { ProgressView() }
                    }
                }
                .disabled(busy || events.isEmpty)
                .accessibilityIdentifier("calendar.add")
                result
            }
        }
        .tint(Palette.green)
        .scrollContentBackground(.hidden)
        .background(Palette.creamPanel)
        .navigationTitle(tr("Ku dar Calendar"))
        .onChange(of: days) { outcome = nil }
    }

    @ViewBuilder
    private var result: some View {
        switch outcome {
        case .added(let count):
            Label(tr("\(count) salaadood ayaa lagu daray kalandarka."), systemImage: "checkmark.circle.fill")
                .foregroundStyle(Palette.green)
        case .denied:
            Text(tr("Kalandarka lama oggolaan. Ka oggolow dejimaha app-ka.")).foregroundStyle(Palette.errorRed)
            Button(tr("Fur dejimaha app-ka")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
            }
        case .failed:
            Text(tr("Lama gelin karin kalandarka. Isku day mar kale.")).foregroundStyle(Palette.errorRed)
        case .nothingToAdd, nil:
            EmptyView()
        }
    }

    private func add(_ events: [PrayerEvent]) async {
        busy = true
        outcome = await PrayerCalendar.add(events, zone: settings.zone)
        busy = false
    }

    private func time(_ date: Date) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = settings.zone
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return PrayerMath.format((parts.hour ?? 0) * 60 + (parts.minute ?? 0))
    }
}
