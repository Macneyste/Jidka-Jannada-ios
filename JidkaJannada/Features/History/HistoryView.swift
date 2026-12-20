import SwiftUI

/// Tasbeeh history: today, this week, streak, challenges, last 7 days and per-dhikr totals (Android: HistoryScreen).
struct HistoryView: View {
    @Environment(TasbeehStore.self) private var tasbeeh

    var body: some View {
        let summary = tasbeeh.historySummary()
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if summary.perDhikr.values.reduce(0, +) == 0 {
                    card {
                        Text("Weli wax lama tirin. Tirinta marka aad bilowdo halkan ayay ka muuqan doontaa.")
                            .font(.body)
                            .foregroundStyle(Palette.brownInk)
                            .accessibilityIdentifier("history.empty")
                    }
                } else {
                    HStack(spacing: 12) {
                        stat("Maanta", "\(summary.today)", id: "history.today")
                        stat("Todobaadkan", "\(summary.week)", id: "history.week")
                    }
                    stat("Silsilad", "\(summary.streak) maalmood", id: "history.streak")
                    challengeCard(summary)
                    weekChart(summary)
                    perDhikrCard(summary)
                }
            }
            .padding(20)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .background(Palette.creamPanel)
        .navigationTitle("Taariikh")
    }

    private func stat(_ label: String, _ value: String, id: String) -> some View {
        card {
            Text(label).font(.subheadline).foregroundStyle(Palette.brownMid)
            Text(value).font(.title.bold().monospacedDigit()).foregroundStyle(Palette.green)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(id)
    }

    private func challengeCard(_ summary: StatsSummary) -> some View {
        let achieved = Challenges.achieved(bestStreak: summary.bestStreak)
        let next = Challenges.next(bestStreak: summary.bestStreak)
        return card {
            Text("Caqabadaha silsiladda (maalmo)").font(.headline).foregroundStyle(Palette.brownInk)
            HStack(spacing: 8) {
                ForEach(Challenges.milestones, id: \.self) { milestone in
                    let done = achieved.contains(milestone)
                    Text("\(milestone)")
                        .font(.headline)
                        .foregroundStyle(done ? Palette.greenDeep : Palette.brownMid)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 12).fill(done ? Palette.sun : Palette.sand))
                        .accessibilityLabel(done ? "\(milestone): la gaaray" : "\(milestone)")
                }
            }
            if let next {
                Text("Caqabadda xigta: \(next) maalmood isku xigta. Waxaa kuu hadhay \(max(next - summary.streak, 0)).")
                    .foregroundStyle(Palette.brownInk)
                ProgressView(value: min(Double(summary.streak) / Double(next), 1))
                    .tint(Palette.greenLight)
            } else {
                Text("Dhammaan caqabadaha waad gaartay. Alxamdulillaah!").foregroundStyle(Palette.brownInk)
            }
            Text("Silsiladda ugu dheer: \(summary.bestStreak) maalmood")
                .font(.subheadline)
                .foregroundStyle(Palette.brownMid)
        }
    }

    private func weekChart(_ summary: StatsSummary) -> some View {
        let maximum = max(summary.last7.map(\.total).max() ?? 0, 1)
        let labels = summary.last7.map { weekday($0.date) }
        return card {
            Text("7-ka maalmood ee ugu dambeeyay").font(.headline).foregroundStyle(Palette.brownInk)
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(Array(summary.last7.enumerated()), id: \.offset) { index, bar in
                    VStack(spacing: 8) {
                        GeometryReader { proxy in
                            ZStack(alignment: .bottom) {
                                RoundedRectangle(cornerRadius: 8).fill(Palette.line)
                                if bar.total > 0 {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Palette.greenLight)
                                        .frame(height: proxy.size.height * CGFloat(bar.total) / CGFloat(maximum))
                                }
                            }
                        }
                        .frame(height: 140)
                        Text(labels[index]).font(.caption).foregroundStyle(Palette.brownMid).lineLimit(1)
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(zip(labels, summary.last7).map { "\($0): \($1.total)" }.joined(separator: ", "))
        }
    }

    private func perDhikrCard(_ summary: StatsSummary) -> some View {
        card {
            Text("Dikhri kasta").font(.headline).foregroundStyle(Palette.brownInk)
            ForEach(Dhikrs.all, id: \.id) { dhikr in
                HStack {
                    Text(dhikr.nameSomali).foregroundStyle(Palette.brownInk)
                    Spacer()
                    Text("\(summary.perDhikr[dhikr.id] ?? 0)")
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(Palette.green)
                }
                .padding(.top, 6)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("history.dhikr.\(dhikr.id)")
            }
        }
    }

    private func weekday(_ date: CivilDate) -> String {
        guard let noon = date.date(atMinute: 12 * 60, in: .current) else { return "" }
        return noon.formatted(.dateTime.weekday(.abbreviated).locale(Locale(identifier: "so")))
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8, content: content)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 18).fill(Palette.cardCream))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(Palette.line))
    }
}
