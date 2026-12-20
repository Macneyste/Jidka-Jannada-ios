import SwiftUI

/// The rounded cream card used across the app (Android: JidkaCard).
struct CreamCard<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) { content }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 18).fill(Palette.cardCream))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(Palette.line))
    }
}

extension CivilDate {
    /// Short Somali weekday name, such as "Axd".
    var shortWeekdaySomali: String {
        guard let noon = date(atMinute: 12 * 60, in: .current) else { return "" }
        return noon.formatted(.dateTime.weekday(.abbreviated).locale(Locale(identifier: "so")))
    }
}
