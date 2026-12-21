import SwiftUI

/// The prayer card on Home: dates, next and current prayer, a sun behind a mosque and the five times of today
/// (Android: HomeScreen.kt, HeroCard).
struct PrayerHeroCard: View {
    let date: String
    let hijri: String
    let current: PrayerEntry?
    let next: UpcomingPrayer?
    let entries: [PrayerEntry]

    var body: some View {
        VStack(spacing: 0) {
            details
                .padding(18)
                .frame(maxWidth: .infinity, minHeight: 190, alignment: .topLeading)
                .background { PrayerHeroArt() }
            if let next { times(next: next.entry.prayer) }
        }
        .foregroundStyle(.white)
        .background(LinearGradient(colors: [Color(rgb: 0x0F5A3A), Palette.greenDeep], startPoint: .top, endPoint: .bottom))
        .clipShape(RoundedRectangle(cornerRadius: 26))
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(date).font(.subheadline)
            Text(hijri).font(.subheadline.weight(.semibold))
            if let next, let minute = next.entry.minuteOfDay {
                Text(tr("SOO SOCOTA")).font(.caption.weight(.bold)).padding(.top, 10)
                Text(next.entry.prayer.name).font(.title2.weight(.semibold))
                Text(PrayerMath.format(minute)).font(.largeTitle.monospacedDigit())
                if let current, let minute = current.minuteOfDay {
                    Text("\(tr("HADDA")): \(current.prayer.name) · \(PrayerMath.format(minute))")
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .foregroundStyle(Palette.sun)
                        .padding(.top, 4)
                }
                Text(tr("Waxay dhamaanaysaa \(PrayerMath.formatCountdown(next.seconds))"))
                    .font(.footnote.monospacedDigit())
            } else {
                Text(tr("Geli waqtiyada salaadda"))
                    .font(.headline)
                    .foregroundStyle(Palette.sun)
                    .padding(.top, 12)
            }
        }
    }

    private func times(next: Prayer) -> some View {
        HStack(spacing: 4) {
            ForEach(entries, id: \.prayer) { entry in
                VStack(spacing: 2) {
                    Text(entry.prayer.name).font(.caption2.weight(.medium))
                    Text(entry.minuteOfDay.map(PrayerMath.format) ?? "--:--").font(.footnote.weight(.medium).monospacedDigit())
                }
                .foregroundStyle(entry.prayer == next ? Palette.sun : .white)
                .frame(maxWidth: .infinity)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color(rgb: 0x042A1B))
    }
}

/// Glowing sun with the mosque silhouette in front of it.
private struct PrayerHeroArt: View {
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .bottomTrailing) {
                Canvas { context, size in
                    let center = CGPoint(x: size.width * 0.72, y: size.height * 0.62)
                    let radius = size.height * 0.27
                    fillCircle(in: context, center: center, radius: radius * 2.1, colors: [Palette.sun.opacity(0.55), Palette.sun.opacity(0)])
                    fillCircle(in: context, center: center, radius: radius, colors: [Color(rgb: 0xFFE9A8), Palette.sun])
                }
                MosqueSkyline(color: Palette.greenDeep)
                    .frame(width: proxy.size.width * 0.62, height: 120)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .flipsForRightToLeftLayoutDirection(true)
        .accessibilityHidden(true)
    }

    private func fillCircle(in context: GraphicsContext, center: CGPoint, radius: CGFloat, colors: [Color]) {
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        context.fill(
            Path(ellipseIn: rect),
            with: .radialGradient(Gradient(colors: colors), center: center, startRadius: 0, endRadius: radius)
        )
    }
}
