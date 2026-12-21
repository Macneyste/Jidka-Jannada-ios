import SwiftUI

/// Home dashboard: dates, current and next prayer, continue reading and tools (Android: HomeScreen).
struct HomeView: View {
    let repository: QuranRepository
    let openTab: (AppTab) -> Void

    @Environment(ReadingStore.self) private var reading
    @Environment(PrayerSettings.self) private var prayer
    @Environment(UsageStore.self) private var usage
    @Environment(JourneyStore.self) private var journey
    @Environment(PrayerReminders.self) private var reminders
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var surahNames: [Int: String] = [:]

    enum Route: Hashable {
        case qibla
        case tasbeeh
        case adhkar
        case history
        case activity
        case journey
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    prayerCard(now: context.date)
                }
                tools
                engagement
                continueCard
                if !reminders.isEnabled { remindersOff }
            }
            .padding(20)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .background(Palette.creamPanel)
        .navigationTitle("Jidka Jannada")
        .navigationDestination(for: VerseRef.self) { ReaderView(repository: repository, start: $0) }
        .navigationDestination(for: Route.self) { route in
            switch route {
            case .qibla: QiblaView()
            case .tasbeeh: TasbeehView()
            case .adhkar: AdhkarView(repository: repository, period: currentAdhkarPeriod)
            case .history: HistoryView()
            case .activity: ActivityView()
            case .journey: JourneyView(openQuran: { openTab(.quran) }, openDua: { openTab(.dua) })
            }
        }
        .task {
            guard surahNames.isEmpty, let list = try? await repository.surahs() else { return }
            surahNames = Dictionary(uniqueKeysWithValues: list.map { ($0.id, $0.displayName) })
        }
    }

    private func prayerCard(now: Date) -> some View {
        let zone = prayer.zone
        let entries = PrayerMath.entries(prayer.times(on: CivilDate(now, in: zone))).filter { $0.prayer.isSalah }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let parts = calendar.dateComponents([.hour, .minute], from: now)
        // The dates follow the clock of the chosen city, as the times do.
        var style = Date.FormatStyle.dateTime.weekday(.wide).day().month(.wide).year().locale(L10n.locale)
        style.timeZone = zone

        return Button { openTab(.prayer) } label: {
            PrayerHeroCard(
                date: now.formatted(style),
                hijri: HijriDate.of(now, in: zone).formatted,
                current: PrayerMath.current(entries, nowMinute: (parts.hour ?? 0) * 60 + (parts.minute ?? 0)),
                next: prayer.upcoming(now: now),
                entries: entries
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("home.prayer")
    }

    @ViewBuilder
    private var continueCard: some View {
        if let last = reading.lastRead {
            NavigationLink(value: last) {
                continueRow(
                    detail: tr("\(surahNames[last.surah] ?? String(last.surah)) · aayadda \(last.verse)"),
                    action: tr("Sii wad ›")
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.continue")
        } else {
            Button { openTab(.quran) } label: {
                continueRow(detail: tr("Weli wax lama akhriyin. Fur Quraanka."), action: nil)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.continue")
        }
    }

    private func continueRow(detail: String, action: String?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(tr("Sii wad akhriska")).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.sun)
            HStack {
                Text(detail).font(.headline).foregroundStyle(.white)
                Spacer(minLength: 8)
                if let action { Text(action).font(.headline).foregroundStyle(Palette.sun) }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color(rgb: 0x0B4A30)))
    }

    private var remindersOff: some View {
        Button { openTab(.prayer) } label: {
            CreamCard { Text(tr("Ogeysiisyada waa xiran yihiin · Fur")).font(.subheadline).foregroundStyle(Palette.brownInk) }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("home.remindersOff")
    }

    private var tools: some View {
        // Same tiles and order as Android: Adkaar, Qibla, Tasbeeh, Dua, Taariikh.
        // One row as there, or a list when the text is very large.
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 6))
            : AnyLayout(HStackLayout(spacing: 6))
        return layout {
            NavigationLink(value: Route.adhkar) {
                tile(title: tr("Adkaar"), icon: "sun.horizon")
            }
            .accessibilityIdentifier("home.adhkar")
            NavigationLink(value: Route.qibla) {
                tile(title: tr("Qibla"), icon: "safari")
            }
            .accessibilityIdentifier("home.qibla")
            NavigationLink(value: Route.tasbeeh) {
                tile(title: tr("Tasbeeh"), icon: "circle.hexagongrid")
            }
            .accessibilityIdentifier("home.tasbeeh")
            Button { openTab(.dua) } label: {
                tile(title: tr("Dua"), icon: "hands.sparkles")
            }
            .accessibilityIdentifier("home.dua")
            NavigationLink(value: Route.history) {
                tile(title: tr("Taariikh"), icon: "chart.bar")
            }
            .accessibilityIdentifier("home.history")
        }
        .buttonStyle(.plain)
    }

    private var engagement: some View {
        let _ = (usage.revision, journey.revision)
        return EngagementCard(weekMinutes: usage.weekAppMinutes(), streak: journey.streak().streak)
    }

    private var currentAdhkarPeriod: AdhkarPeriod {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = prayer.zone
        return AdhkarPeriod.at(hour: calendar.component(.hour, from: Date()))
    }

    private func tile(title: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(Palette.green)
                .frame(height: 28)
                .accessibilityHidden(true)
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(Palette.brownInk)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 2)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 80)
        .background(RoundedRectangle(cornerRadius: 16).fill(Palette.cardCream).shadow(color: .black.opacity(0.12), radius: 2, y: 1))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Palette.line))
    }
}
