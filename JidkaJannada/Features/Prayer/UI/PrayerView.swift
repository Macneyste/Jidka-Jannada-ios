import SwiftUI

/// Automatic or manual prayer times, next prayer, countdown and reminders (Android: PrayerScreen).
struct PrayerView: View {
    @Environment(PrayerSettings.self) private var settings
    @Environment(PrayerReminders.self) private var reminders
    @State private var editing: Prayer?
    @State private var testSent = 0

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            content(now: context.date)
        }
        .background(Palette.creamPanel)
        .navigationTitle(tr("Waqtiyada salaadda"))
        .tracksUsage(.prayer)
        .sheet(item: $editing) { prayer in
            PrayerTimeEditor(prayer: prayer, initialMinute: settings.manualTimes[prayer] ?? 12 * 60) { minute in
                settings.setTime(prayer, minute: minute)
                rescheduleReminders()
            }
        }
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
                    let isCurrent = entry.prayer == current?.prayer
                    Group {
                        if settings.isAuto {
                            PrayerRow(entry: entry, isCurrent: isCurrent, editable: false)
                        } else {
                            Button { editing = entry.prayer } label: {
                                PrayerRow(entry: entry, isCurrent: isCurrent, editable: true)
                            }
                            .accessibilityHint(tr("Taabo si aad u beddesho waqtiga"))
                        }
                    }
                    .listRowBackground(isCurrent ? Palette.sand : Palette.cardCream)
                    .accessibilityIdentifier("prayer.\(entry.prayer.rawValue)")
                }
            } header: {
                Text("\(HijriDate.of(now, in: zone).formatted) · \(now.formatted(.dateTime.day().month(.wide).year().locale(L10n.locale)))")
            } footer: {
                if settings.isAuto {
                    Text(tr("Waqtiyadu waa xisaab offline ah (\(settings.method.label)), ma aha waqtiyada rasmiga ah ee masaajidka."))
                } else {
                    Text(tr("Waqtiyada gacanta lagu geliyay maalin kasta waa lagu celinayaa. Taabo waqti si aad u beddesho."))
                }
            }

            Section(tr("Goobta iyo waqtiyada")) {
                Toggle(tr("Si toos ah u xisaabi"), isOn: Binding(
                    get: { settings.isAuto },
                    set: {
                        settings.setAuto($0)
                        rescheduleReminders()
                    }
                ))
                .accessibilityIdentifier("prayer.auto")
                if settings.isAuto {
                    LocationControls(onChange: rescheduleReminders)
                    Picker(tr("Dooro magaalada"), selection: Binding(
                        get: { settings.usesDeviceLocation && settings.deviceLocation != nil ? "gps" : settings.selectedCity.id },
                        set: { id in
                            if id == "gps" {
                                settings.useStoredDeviceLocation()
                            } else {
                                settings.select(city: Cities.byID(id))
                            }
                            rescheduleReminders()
                        }
                    )) {
                        if let location = settings.deviceLocation {
                            Text("\(tr("Goobtayda")) (\(location.name ?? PrayerSettings.deviceLocationFallbackName))").tag("gps")
                        }
                        ForEach(Cities.all) { Text($0.nameSomali).tag($0.id) }
                    }
                    Picker(tr("Habka xisaabinta"), selection: Binding(
                        get: { settings.method },
                        set: {
                            settings.select(method: $0)
                            rescheduleReminders()
                        }
                    )) {
                        ForEach(CalcMethod.allCases) { Text($0.label).tag($0) }
                    }
                }
            }

            remindersSection
        }
        .scrollContentBackground(.hidden)
    }

    private var remindersSection: some View {
        Section {
            Toggle(tr("Ogeysiisyada salaadda"), isOn: Binding(
                get: { reminders.isEnabled },
                set: { on in Task { await reminders.setEnabled(on, settings: settings) } }
            ))
            .accessibilityIdentifier("prayer.reminders")

            if reminders.authorization == .denied {
                Text(tr("App-ku wuu shaqeeyaa, laakiin ogeysiin lama diri karo. Si aad u daarto: Settings → Jidka Jannada → Notifications."))
                    .font(.footnote)
                    .foregroundStyle(Palette.errorRed)
                Button(tr("Fur dejimaha app-ka")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                }
            }

            if reminders.isEnabled {
                VStack(alignment: .leading, spacing: 8) {
                    ChoiceChips(
                        options: NotifyMode.allCases,
                        selection: reminders.mode,
                        title: \.title,
                        identifier: { "prayer.mode.\($0.rawValue)" },
                        onSelect: { mode in Task { await reminders.setMode(mode, settings: settings) } }
                    )
                    if reminders.mode == .adhan {
                        Text(tr("Duubista aadaanka weli laguma darin app-ka iPhone-ka. Hadda waxaa dhawaaqaya codka caadiga ah."))
                            .font(.footnote)
                            .foregroundStyle(Palette.brownMid)
                    }
                    Text(tr("Xasuusin ka hor")).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.brownInk)
                        .padding(.top, 4)
                    ChoiceChips(
                        options: ReminderPlan.earlyOptions,
                        selection: reminders.earlyMinutes,
                        title: { $0 == 0 ? tr("Maya") : tr("\($0) daq") },
                        identifier: { "prayer.early.\($0)" },
                        onSelect: { minutes in Task { await reminders.setEarlyMinutes(minutes, settings: settings) } }
                    )
                    Button {
                        testSent += 1
                        Task { await reminders.sendTest(settings: settings) }
                    } label: {
                        Text(tr("Tijaabi hadda")).font(.headline).frame(maxWidth: .infinity, minHeight: 36)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Palette.green)
                    .padding(.top, 4)
                    .accessibilityIdentifier("prayer.test")
                    if testSent > 0 {
                        Text(tr("Ogeysiis tijaabo ah ayaa iman doona 5 ilbiriqsi gudahood."))
                            .font(.footnote)
                            .foregroundStyle(Palette.brownMid)
                    }
                }
                .padding(.vertical, 4)
                ForEach(Prayer.allCases.filter(\.isSalah), id: \.self) { prayer in
                    Toggle(prayer.name, isOn: Binding(
                        get: { reminders.isOn(prayer) },
                        set: { on in Task { await reminders.setPrayer(prayer, on: on, settings: settings) } }
                    ))
                }
            }
        } header: {
            Text(tr("Xusuusinta salaadda"))
        } footer: {
            if reminders.isEnabled {
                Text(tr("Qorrax soo bax had iyo jeer waa la xasuusiyaa. \(reminders.scheduledCount) ogeysiis ayaa la jadwaleeyay; liiska waa la cusbooneysiiyaa marka app-ka la furo."))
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
            Text(tr("Salaadda soo socota").uppercased()).font(.caption.weight(.bold)).foregroundStyle(Palette.sun)
            if let upcoming, let minute = upcoming.entry.minuteOfDay {
                HStack(alignment: .firstTextBaseline) {
                    Text(upcoming.entry.prayer.name).font(.largeTitle.bold())
                    Spacer()
                    Text(PrayerMath.format(minute)).font(.title.monospacedDigit().weight(.semibold))
                }
                Text(tr("Waxaa ka hadhay \(PrayerMath.formatCountdown(upcoming.seconds))"))
                    .font(.headline.monospacedDigit())
                    .accessibilityIdentifier("prayer.countdown")
            } else {
                Text(tr("Geli waqtiga salaadda si aad u aragto tan xigta."))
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
    let editable: Bool

    var body: some View {
        HStack {
            Text(entry.prayer.name)
                .font(isCurrent ? .headline : .body)
            if isCurrent {
                Text(tr("HADDA"))
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(Capsule().fill(Palette.sun))
                    .foregroundStyle(Palette.brownInk)
            }
            Spacer()
            Text(entry.minuteOfDay.map(PrayerMath.format) ?? "--:--")
                .font(.body.monospacedDigit())
                .foregroundStyle(editable ? Palette.green : (entry.prayer.isSalah ? Palette.brownInk : Palette.brownMid))
            if editable {
                Image(systemName: "pencil").foregroundStyle(Palette.green).accessibilityHidden(true)
            }
        }
        .foregroundStyle(entry.prayer.isSalah ? Palette.brownInk : Palette.brownMid)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Converts a minute of the day to and from the `Date` shown by a UTC time picker.
enum PickerTime {
    static let zone = TimeZone(identifier: "UTC")!

    static func date(minute: Int) -> Date {
        Date(timeIntervalSince1970: TimeInterval(minute * 60))
    }

    static func minute(of date: Date) -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }
}

/// 24-hour time picker for one manual prayer time (Android: TimeDialog).
private struct PrayerTimeEditor: View {
    let prayer: Prayer
    let onSave: (Int) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selection: Date

    init(prayer: Prayer, initialMinute: Int, onSave: @escaping (Int) -> Void) {
        self.prayer = prayer
        self.onSave = onSave
        _selection = State(initialValue: PickerTime.date(minute: initialMinute))
    }

    var body: some View {
        NavigationStack {
            DatePicker(tr("Geli waqtiga"), selection: $selection, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .environment(\.timeZone, PickerTime.zone)
                .environment(\.locale, Locale(identifier: "en_GB"))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Palette.creamPanel)
                .navigationTitle(tr("Dooro waqtiga \(prayer.name)"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(tr("Jooji")) { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(tr("Hagaag")) {
                            onSave(PickerTime.minute(of: selection))
                            dismiss()
                        }
                        .accessibilityIdentifier("prayer.time.save")
                    }
                }
        }
        .presentationDetents([.medium])
    }
}

extension Prayer: Identifiable {
    var id: String { rawValue }
}
