import SwiftUI

/// Home: "Ka-qaybgalkayga", app minutes this week, the check-in streak and the way into the journey
/// (Android: journey/EngagementCard).
struct EngagementCard: View {
    let weekMinutes: Int
    let streak: Int

    var body: some View {
        CreamCard {
            Text(tr("Ka-qaybgalkayga")).font(.headline).foregroundStyle(Palette.brownInk)
            HStack(spacing: 10) {
                NavigationLink(value: HomeView.Route.activity) {
                    StatBox(icon: "clock.arrow.circlepath", label: tr("Todobaadkan"), value: tr("\(weekMinutes) daq"))
                }
                .accessibilityIdentifier("home.activity")
                // The flame has colour while the streak runs, otherwise it is grey.
                NavigationLink(value: HomeView.Route.journey) {
                    StatBox(icon: "flame.fill", tint: streak > 0 ? Palette.sun : Palette.brownMid,
                            label: tr("Silsilad"), value: tr("\(streak) maalmood"))
                }
                .accessibilityIdentifier("home.streak")
            }
            .buttonStyle(.plain)
            NavigationLink(value: HomeView.Route.journey) {
                HStack {
                    Text(tr("Safarka Maalinlaha ah")).font(.headline).foregroundStyle(.white)
                    Spacer()
                    Text(tr("Sii wad ›")).font(.headline).foregroundStyle(Palette.sun)
                }
                .padding(.horizontal, 14)
                .frame(minHeight: 56)
                .background(RoundedRectangle(cornerRadius: 14).fill(Palette.green))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.journey")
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
