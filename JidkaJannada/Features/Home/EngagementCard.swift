import SwiftUI

/// Home: "Ka-qaybgalkayga", app minutes this week (Android: journey/EngagementCard).
struct EngagementCard: View {
    let weekMinutes: Int

    var body: some View {
        CreamCard {
            Text("Ka-qaybgalkayga").font(.headline).foregroundStyle(Palette.brownInk)
            NavigationLink(value: HomeView.Route.activity) {
                StatBox(icon: "clock.arrow.circlepath", label: "Todobaadkan", value: "\(weekMinutes) daq")
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.activity")
        }
    }
}

struct StatBox: View {
    let icon: String
    var tint: Color = Palette.green
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(label, systemImage: icon)
                .font(.subheadline)
                .foregroundStyle(Palette.brownMid)
                .labelStyle(TintedIconLabelStyle(tint: tint))
            Text(value).font(.title3.bold().monospacedDigit()).foregroundStyle(Palette.green)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14).fill(Palette.sand))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Palette.line))
        .accessibilityElement(children: .combine)
    }
}

private struct TintedIconLabelStyle: LabelStyle {
    let tint: Color

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            configuration.icon.foregroundStyle(tint)
            configuration.title
        }
    }
}
