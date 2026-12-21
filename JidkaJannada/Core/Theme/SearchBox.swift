import SwiftUI

/// Search field inside a page, on a cream card (Android: OutlinedTextField with a leading search icon).
struct SearchBox: View {
    let prompt: String
    @Binding var text: String
    let identifier: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(Palette.brownMid).accessibilityHidden(true)
            TextField(prompt, text: $text)
                .foregroundStyle(Palette.brownInk)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
                .accessibilityIdentifier(identifier)
            if !text.isEmpty {
                Button { text = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Palette.brownMid) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(tr("Xir"))
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 52)
        .background(RoundedRectangle(cornerRadius: 16).fill(Palette.cardCream))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Palette.line))
    }
}
