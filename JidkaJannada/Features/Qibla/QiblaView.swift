import SwiftUI

/// Qibla direction for the chosen prayer city or device location, with a compass when the device has one
/// (Android: QiblaScreen). Somali texts come from the Android `strings.xml` (qibla_*).
struct QiblaView: View {
    @Environment(PrayerSettings.self) private var settings
    @State private var compass = CompassHeading()

    private var bearing: Double {
        QiblaMath.bearing(latitude: settings.city.latitude, longitude: settings.city.longitude)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text(settings.city.id == "gps"
                     ? tr("Jihada Kacbada ee goobtaada hadda.")
                     : tr("Jihada Kacbada ee \(settings.city.nameSomali). Goobta GPS lama isticmaalin."))
                    .font(.subheadline)
                    .foregroundStyle(Palette.brownMid)
                    .multilineTextAlignment(.center)

                dial

                VStack(spacing: 6) {
                    Text(tr("Jihada Qibla: \(Int(bearing.rounded()))° ee woqooyiga"))
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Palette.brownInk)
                        .accessibilityIdentifier("qibla.bearing")
                    statusText
                }
                .multilineTextAlignment(.center)

                VStack(alignment: .leading, spacing: 6) {
                    Text(tr("Sida loo isticmaalo")).font(.headline)
                    Text(tr("Ku hay telefoonka si siman (flat) oo ka fogow birta iyo makaanadaha."))
                }
                .font(.subheadline)
                .foregroundStyle(Palette.brownInk)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(RoundedRectangle(cornerRadius: 18).fill(Palette.cardCream))
            }
            .padding(24)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(Palette.creamPanel)
        .navigationTitle(tr("Qibla"))
        .tracksUsage(.qibla)
        .onAppear { compass.start() }
        .onDisappear { compass.stop() }
    }

    private var dial: some View {
        let heading = compass.status == .ready ? compass.heading : nil
        let arrowAngle = heading.map { QiblaMath.relative(qibla: bearing, heading: $0) } ?? bearing
        let aligned = heading.map { abs(QiblaMath.relative(qibla: bearing, heading: $0)) <= QiblaMath.alignedTolerance } ?? false
        return ZStack {
            Circle().fill(Palette.cardCream)
            Circle().stroke(aligned ? Palette.green : Palette.line, lineWidth: aligned ? 6 : 2)
            // North marker turns with the device so the arrow stays relative to the real Qibla.
            Text("W")
                .font(.headline)
                .foregroundStyle(Palette.brownMid)
                .offset(y: -118)
                .rotationEffect(.degrees(-(heading ?? 0)))
                .accessibilityHidden(true)
            Image(systemName: "location.north.fill")
                .font(.system(size: 96))
                .foregroundStyle(aligned ? Palette.green : Palette.sun)
                .rotationEffect(.degrees(arrowAngle))
                .animation(.easeOut(duration: 0.2), value: arrowAngle)
                .accessibilityHidden(true)
            Image(systemName: "building.columns.fill")
                .font(.title2)
                .foregroundStyle(Palette.green)
                .offset(y: -84)
                .rotationEffect(.degrees(arrowAngle))
                .accessibilityHidden(true)
        }
        .frame(width: 280, height: 280)
    }

    @ViewBuilder
    private var statusText: some View {
        switch compass.status {
        case .unavailable:
            Text(tr("Qalabkaaga ma laha sensor-ka jihada (compass). Jihada Qibla waxaa lagu tusayaa darajooyin kaliya; isticmaal compass kale si aad u raacdo."))
                .foregroundStyle(Palette.brownMid)
        case .waiting:
            Text(tr("Sug jihada compass-ka…")).foregroundStyle(Palette.brownMid)
        case .needsCalibration:
            Text(tr("Compass-ku ma saxna. Telefoonka u dhaqaaji qaabka siddeed (8), kana fogee birta."))
                .foregroundStyle(Palette.errorRed)
        case .ready:
            if let heading = compass.heading {
                let turn = QiblaMath.relative(qibla: bearing, heading: heading)
                if abs(turn) <= QiblaMath.alignedTolerance {
                    Text(tr("Waxaad u jeeddaa Qiblada")).font(.headline).foregroundStyle(Palette.green)
                } else if turn > 0 {
                    Text(tr("U rog midig \(Int(turn.rounded()))°")).font(.headline).foregroundStyle(Palette.brownInk)
                } else {
                    Text(tr("U rog bidix \(Int((-turn).rounded()))°")).font(.headline).foregroundStyle(Palette.brownInk)
                }
            }
        }
    }
}
