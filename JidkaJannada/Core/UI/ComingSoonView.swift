import SwiftUI

/// Temporary screen for a tab whose feature has not been ported yet.
struct ComingSoonView: View {
    let title: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "hammer")
                .font(.largeTitle)
                .foregroundStyle(Palette.green)
                .accessibilityHidden(true)
            Text("Waa la diyaarinayaa")
                .font(.headline)
                .foregroundStyle(Palette.brownInk)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.creamPanel)
        .navigationTitle(title)
    }
}
