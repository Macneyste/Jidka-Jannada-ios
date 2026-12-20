import SwiftUI

/// Automatic prayer times for the chosen city, next prayer and countdown (Android: PrayerScreen).
struct PrayerView: View {
    @Environment(PrayerSettings.self) private var settings
    @Environment(PrayerReminders.self) private var reminders

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            content(now: context.date)
        }
        .background(Palette.creamPanel)
        .navigationTitle("Waqtiyada salaadda")
    }

    private func content(now: Date) -> some View {
        let zone = settings.zone
        let today = CivilDate(now, in: zone)
        let entries = PrayerMath.entries(settings.times(on: today))
        let upcoming = settings.upcoming(now: now)
        let nowMinute = minuteOfDay(now, zone: zone)
        let current = PrayerMath.current(entries.filter { $0.prayer.isSalah }, nowMinute: nowMinute)

        return List {
            Section {
                NextPrayerCard(upcoming: upcoming, cityName: settings.city.nameSomali)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }

            Section {
                ForEach(entries, id: \.prayer) { entry in
                    PrayerRow(entry: entry, isCurrent: entry.prayer == current?.prayer)
                }
            } header: {
                Text("\(HijriDate.of(now, in: zone).formatted) · \(now.formatted(.dateTime.day().month(.wide).year().locale(Locale(identifier: "so"))))")
            } footer: {
                Text("Waqtiyadu waa xisaab offline ah (\(settings.method.label)), ma aha waqtiyada rasmiga ah ee masaajidka.")
            }

            Section("Goobta iyo waqtiyada") {
                Picker("Dooro magaalada", selection: Binding(
                    get: { settings.city.id },
                    set: {
                        settings.select(city: Cities.byID($0))
                        rescheduleReminders()
                    }
                )) {
                    ForEach(Cities.all) { Text($0.nameSomali).tag($0.id) }
                }
                Picker("Habka xisaabinta", selection: Binding(
                    get: { settings.method },
                    set: {
                        settings.select(method: $0)
                        rescheduleReminders()
                    }
                )) {
                    ForEach(CalcMethod.allCases) { Text($0.label).tag($0) }
                }
            }

            remindersSection
        }
        .scrollContentBackground(.hidden)
    }

    private var remindersSection: some View {
        Section {
            Toggle("Daar ogeysiisyada", isOn: Binding(
                get: { reminders.isEnabled },
                set: { on in Task { await reminders.setEnabled(on, settings: settings) } }
            ))
            .accessibilityIdentifier("prayer.reminders")

            if reminders.authorization == .denied {
                Text("App-ku wuu shaqeeyaa, laakiin ogeysiin lama diri karo. Si aad u daarto: Settings → Jidka Jannada → Notifications.")
                    .font(.footnote)
                    .foregroundStyle(Palette.errorRed)
                Button("Fur dejimaha app-ka") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                }
            }

            if reminders.isEnabled {
                ForEach(Prayer.allCases.filter(\.isSalah), id: \.self) { prayer in
                    Toggle(prayer.nameSomali, isOn: Binding(
                        get: { reminders.isOn(prayer) },
                        set: { on in Task { await reminders.setPrayer(prayer, on: on, settings: settings) } }
                    ))
                }
                Picker("Xasuusin ka hor", selection: Binding(
                    get: { reminders.earlyMinutes },
                    set: { minutes in Task { await reminders.setEarlyMinutes(minutes, settings: settings) } }
                )) {
                    ForEach(ReminderPlan.earlyOptions, id: \.self) { minutes in
                        Text(minutes == 0 ? "Maya" : "\(minutes) daq").tag(minutes)
                    }
                }
            }
        } header: {
            Text("Ogeysiisyada salaadda")
        } footer: {
            if reminders.isEnabled {
                Text("Qorrax soo bax had iyo jeer waa la xasuusiyaa. \(reminders.scheduledCount) ogeysiis ayaa la jadwaleeyay; liiska waa la cusbooneysiiyaa marka app-ka la furo.")
            }
        }
    }

    private func rescheduleReminders() {
        Task { await reminders.reschedule(settings: settings) }
    }

    private func minuteOfDay(_ date: Date, zone: TimeZone) -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }
}

private struct NextPrayerCard: View {
    let upcoming: UpcomingPrayer?
    let cityName: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("SALAADDA SOO SOCOTA").font(.caption.weight(.bold)).foregroundStyle(Palette.sun)
            if let upcoming, let minute = upcoming.entry.minuteOfDay {
                HStack(alignment: .firstTextBaseline) {
                    Text(upcoming.entry.prayer.nameSomali).font(.largeTitle.bold())
                    Spacer()
                    Text(PrayerMath.format(minute)).font(.title.monospacedDigit().weight(.semibold))
                }
                Text("Waxaa ka hadhay \(PrayerMath.formatCountdown(upcoming.seconds))")
                    .font(.headline.monospacedDigit())
                    .accessibilityIdentifier("prayer.countdown")
            } else {
                Text("Geli waqtiga salaadda si aad u aragto tan xigta.")
            }
            Label(cityName, systemImage: "mappin.and.ellipse").font(.subheadline)
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 26).fill(Palette.green))
    }
}

private struct PrayerRow: View {
    let entry: PrayerEntry
    let isCurrent: Bool

    var body: some View {
        HStack {
            Text(entry.prayer.nameSomali)
                .font(isCurrent ? .headline : .body)
            if isCurrent {
                Text("HADDA")
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(Capsule().fill(Palette.sun))
                    .foregroundStyle(Palette.brownInk)
            }
            Spacer()
            Text(entry.minuteOfDay.map(PrayerMath.format) ?? "--:--")
                .font(.body.monospacedDigit())
        }
        .foregroundStyle(entry.prayer.isSalah ? Palette.brownInk : Palette.brownMid)
        .listRowBackground(isCurrent ? Palette.sand : Palette.cardCream)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("prayer.\(entry.prayer.rawValue)")
    }
}
