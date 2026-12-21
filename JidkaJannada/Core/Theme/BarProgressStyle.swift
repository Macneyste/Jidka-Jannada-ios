import SwiftUI

/// Rounded bar, 10 points high (Android: LinearProgressIndicator on the history and names pages).
struct BarProgressStyle: ProgressViewStyle {
    var height: CGFloat = 10

    func makeBody(configuration: Configuration) -> some View {
        let fraction = min(max(configuration.fractionCompleted ?? 0, 0), 1)
        return GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.line)
                Capsule().fill(Palette.greenLight).frame(width: proxy.size.width * CGFloat(fraction))
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityValue(Text(verbatim: "\(Int((fraction * 100).rounded()))%"))
    }
}
