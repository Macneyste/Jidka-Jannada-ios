import SwiftUI

/// A row of equal chips where one is chosen (Android: Chips in NotificationSection).
struct ChoiceChips<Value: Hashable>: View {
    let options: [Value]
    let selection: Value
    let title: (Value) -> String
    let identifier: (Value) -> String
    let onSelect: (Value) -> Void

    var body: some View {
        HStack(spacing: 6) {
            ForEach(options, id: \.self) { option in
                let selected = option == selection
                Button { onSelect(option) } label: {
                    Text(title(option))
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(selected ? .white : Palette.brownInk)
                        .padding(.horizontal, 4)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(RoundedRectangle(cornerRadius: 10).fill(selected ? Palette.green : Palette.cardCream))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(selected ? Palette.green : Palette.line))
                        .contentShape(Rectangle())
                }
                // Plain buttons stay separate tap targets inside a list row.
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
                .accessibilityIdentifier(identifier(option))
            }
        }
    }
}
