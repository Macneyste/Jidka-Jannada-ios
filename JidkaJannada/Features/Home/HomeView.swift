import SwiftUI

/// Home dashboard: dates, current and next prayer, continue reading and tools (Android: HomeScreen).
struct HomeView: View {
    let repository: QuranRepository
    let openTab: (AppTab) -> Void

    @Environment(ReadingStore.self) private var reading
    @Environment(PrayerSettings.self) private var prayer
    @Environment(UsageStore.self) private var usage
    @Environment(JourneyStore.self) private var journey
    @State private var surahNames: [Int: String] = [:]

    enum Route: Hashable {
        case qibla
        case tasbeeh
        case adhkar
        case history
        case activity
        case journey
        case about
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    VStack(alignment: .leading, spacing: 16) {
                        dates(now: context.date)
                        prayerCard(now: context.date)
                    }
                }
                continueCard
                tools
                engagement
            }
            .padding(20)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .background(Palette.creamPanel)
        .navigationTitle("Jidka Jannada")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink(value: Route.about) {
                    Label("Ku saabsan", systemImage: "info.circle")
                }
                .accessibilityIdentifier("home.about")
            }
        }
        .navigationDestination(for: VerseRef.self) { ReaderView(repository: repository, start: $0) }
        .navigationDestination(for: Route.self) { route in
            switch route {
            case .qibla: QiblaView()
            case .tasbeeh: TasbeehView()
            case .adhkar: AdhkarView(repository: repository, period: currentAdhkarPeriod)
            case .history: HistoryView()
            case .activity: ActivityView()
            case .journey: JourneyView(openQuran: { openTab(.quran) }, openDua: { openTab(.dua) })
            case .about: AboutView()
            }
        }
        .task {
            guard surahNames.isEmpty, let list = try? await repository.surahs() else { return }
            surahNames = Dictionary(uniqueKeysWithValues: list.map { ($0.id, $0.nameSomali) })
        }
    }

    private func dates(now: Date) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(HijriDate.of(now, in: prayer.zone).formatted)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Palette.green)
            Text(now.formatted(.dateTime.weekday(.wide).day().month(.wide).year().locale(Locale(identifier: "so"))))
                .font(.subheadline)
                .foregroundStyle(Palette.brownMid)
        }
    }

    private func prayerCard(now: Date) -> some View {
        let zone = prayer.zone
        let entries = PrayerMath.entries(prayer.times(on: CivilDate(now, in: zone))).filter { $0.prayer.isSalah }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let parts = calendar.dateComponents([.hour, .minute], from: now)
        let current = PrayerMath.current(entries, nowMinute: (parts.hour ?? 0) * 60 + (parts.minute ?? 0))
        let next = prayer.upcoming(now: now)

        return Button { openTab(.prayer) } label: {
            HStack(alignment: .top, spacing: 16) {
                if let current, let minute = current.minuteOfDay {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("HADDA").font(.caption.weight(.bold)).foregroundStyle(Palette.sun)
                        Text(current.prayer.nameSomali).font(.title2.bold())
                        Text(PrayerMath.format(minute)).font(.subheadline.monospacedDigit())
                    }
                }
                Spacer()
                if let next, let minute = next.entry.minuteOfDay {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("SOO SOCOTA").font(.caption.weight(.bold)).foregroundStyle(Palette.sun)
                        Text("\(next.entry.prayer.nameSomali) · \(PrayerMath.format(minute))").font(.headline)
                        Text(PrayerMath.formatCountdown(next.seconds)).font(.subheadline.monospacedDigit())
                    }
                }
            }
            .foregroundStyle(.white)
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 26).fill(Palette.green))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("home.prayer")
    }

    @ViewBuilder
    private var continueCard: some View {
        if let last = reading.lastRead {
            NavigationLink(value: last) {
                card(
                    title: "Sii wad akhriska",
                    detail: "\(surahNames[last.surah] ?? "\(last.surah)") · aayadda \(last.verse)",
                    icon: "book.fill"
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.continue")
        } else {
            Button { openTab(.quran) } label: {
                card(title: "Sii wad akhriska", detail: "Weli wax lama akhriyin. Fur Quraanka.", icon: "book")
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.continue")
        }
    }

    private var tools: some View {
        // Same tiles and order as Android: Adkaar, Qibla, Tasbeeh, Dua, Taariikh.
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 12)], spacing: 12) {
            NavigationLink(value: Route.adhkar) {
                tile(title: "Adkaar", icon: "sun.horizon")
            }
            .accessibilityIdentifier("home.adhkar")
            NavigationLink(value: Route.qibla) {
                tile(title: "Qibla", icon: "safari")
            }
            .accessibilityIdentifier("home.qibla")
            NavigationLink(value: Route.tasbeeh) {
                tile(title: "Tasbeeh", icon: "circle.hexagongrid")
            }
            .accessibilityIdentifier("home.tasbeeh")
            Button { openTab(.dua) } label: {
                tile(title: "Dua", icon: "hands.sparkles")
            }
            .accessibilityIdentifier("home.dua")
            NavigationLink(value: Route.history) {
                tile(title: "Taariikh", icon: "chart.bar")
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

    private func card(title: String, detail: String, icon: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(Palette.green)
                .frame(width: 48, height: 48)
                .background(Circle().fill(Palette.sand))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline).foregroundStyle(Palette.brownInk)
                Text(detail).font(.subheadline).foregroundStyle(Palette.brownMid)
            }
            Spacer()
            Image(systemName: "chevron.forward").foregroundStyle(Palette.brownMid).accessibilityHidden(true)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18).fill(Palette.cardCream))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Palette.line))
    }

    private func tile(title: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.title).foregroundStyle(Palette.green).accessibilityHidden(true)
            Text(title).font(.headline).foregroundStyle(Palette.brownInk)
        }
        .frame(maxWidth: .infinity, minHeight: 96)
        .background(RoundedRectangle(cornerRadius: 18).fill(Palette.cardCream))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Palette.line))
    }
}
