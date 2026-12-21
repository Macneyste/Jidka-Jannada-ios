import SwiftUI

/// Time spent in each area today and over the last 7 days (Android: ActivityScreen, "Hawshaada").
struct ActivityView: View {
    @Environment(UsageStore.self) private var usage
    @Environment(UsageTracker.self) private var tracker

    var body: some View {
        let _ = usage.revision
        let summary = usage.summary()
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                totals(summary)
                areas(summary)
                week(summary)
                Text(tr("Waqtiga waxaa la tiriyaa inta bogga qaybtu furan yahay. Wuxuu ku kaydsan yahay telefoonkaaga oo keliya."))
                    .font(.footnote)
                    .foregroundStyle(Palette.brownMid)
            }
            .padding(20)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .background(Palette.creamPanel)
        .navigationTitle(tr("Hawshaada"))
        // Save the time counted so far, so today's totals include the screen just left.
        .onAppear { tracker.flush() }
    }

    private func totals(_ summary: UsageSummary) -> some View {
        CreamCard {
            HStack(alignment: .top) {
                total(tr("Maanta"), summary.today, id: "activity.today")
                total(tr("Todobaadkan"), summary.week, id: "activity.week")
            }
        }
    }

    private func total(_ label: String, _ seconds: Int, id: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.subheadline).foregroundStyle(Palette.brownMid)
            Text(UsageCalc.format(seconds: seconds)).font(.title2.bold().monospacedDigit()).foregroundStyle(Palette.green)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(id)
    }

    private func areas(_ summary: UsageSummary) -> some View {
        CreamCard {
            HStack {
                Text(tr("Qayb kasta")).font(.headline).foregroundStyle(Palette.brownInk)
                Spacer()
                Text(tr("Maanta")).font(.caption).foregroundStyle(Palette.brownMid).frame(width: 76, alignment: .trailing)
                Text(tr("7 maalmood")).font(.caption).foregroundStyle(Palette.brownMid).frame(width: 84, alignment: .trailing)
            }
            ForEach(summary.areas, id: \.area) { item in
                HStack {
                    Label(item.area.label, systemImage: item.area.systemImage)
                        .foregroundStyle(Palette.brownInk)
                        .labelStyle(AreaLabelStyle())
                    Spacer()
                    Text(UsageCalc.format(seconds: item.today))
                        .foregroundStyle(Palette.brownInk)
                        .frame(width: 76, alignment: .trailing)
                    Text(UsageCalc.format(seconds: item.week))
                        .foregroundStyle(Palette.green)
                        .frame(width: 84, alignment: .trailing)
                }
                .font(.subheadline.monospacedDigit())
                .padding(.top, 6)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("activity.area.\(item.area.rawValue)")
            }
        }
    }

    private func week(_ summary: UsageSummary) -> some View {
        let maximum = max(summary.last7.map(\.total).max() ?? 0, 1)
        return CreamCard {
            Text(tr("7-ka maalmood ee ugu dambeeyay")).font(.headline).foregroundStyle(Palette.brownInk)
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(Array(summary.last7.enumerated()), id: \.offset) { _, day in
                    VStack(spacing: 6) {
                        GeometryReader { proxy in
                            ZStack(alignment: .bottom) {
                                RoundedRectangle(cornerRadius: 8).fill(Palette.line)
                                if day.total > 0 {
                                    // A small minimum keeps short days visible (Android: coerceAtLeast(0.06f)).
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Palette.greenLight)
                                        .frame(height: proxy.size.height * max(CGFloat(day.total) / CGFloat(maximum), 0.06))
                                }
                            }
                        }
                        .frame(height: 100)
                        Text(day.date.shortWeekday).font(.caption2).foregroundStyle(Palette.brownInk).lineLimit(1)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(day.date.shortWeekday): \(UsageCalc.format(seconds: day.total))")
                }
            }
        }
    }
}

private struct AreaLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 10) {
            configuration.icon.foregroundStyle(Palette.green).frame(width: 24)
            configuration.title
        }
    }
}
