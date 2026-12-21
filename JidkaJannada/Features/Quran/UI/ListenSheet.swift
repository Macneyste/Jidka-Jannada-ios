import SwiftUI

/// "Dhageyso" next to the title of the Quran page (Android: ListenPill).
struct ListenPill: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "headphones").accessibilityHidden(true)
                Text(tr("Dhageyso")).fontWeight(.bold)
            }
            .font(.title3)
            .lineLimit(1)
            .foregroundStyle(QuranColors.lightGold)
            .padding(.horizontal, 18)
            .frame(minHeight: 50)
            .background(Capsule().fill(Color(rgb: 0x002A1F).opacity(0.2)).strokeBorder(QuranColors.goldLine, lineWidth: 1.5))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("quran.listen")
    }
}

/// Listening needs protected audio, which the server gives only to devices it can verify. Until it can verify an
/// iPhone (Apple App Attest) this page says so; there is no other audio source to fall back on.
struct ListenSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Image(systemName: "headphones")
                    .font(.system(.largeTitle, weight: .semibold))
                    .foregroundStyle(QuranColors.lightGold)
                    .accessibilityHidden(true)
                Text(tr("Dhageysiga Quraanka")).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                Text(tr("Dhageysigu weli kuma shaqeeyo iPhone-ka. Codka Quraanka waa la ilaaliyaa, server-kuna weli ma aqoonsan karo iPhone-ka. Marka taas la dhammeeyo ayuu halkan ka furmi doonaa. Akhriska Quraanka wuu shaqeynayaa, xataa internet la'aan."))
                    .foregroundStyle(QuranColors.secondary)
                    .accessibilityIdentifier("quran.listen.message")
                Button(tr("Hagaag")) { dismiss() }
                    .buttonStyle(FilledButtonStyle())
                    .accessibilityIdentifier("quran.listen.close")
            }
            .multilineTextAlignment(.center)
            .foregroundStyle(.white)
            .padding(24)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
        }
        .background { QuranColors.background.ignoresSafeArea() }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
