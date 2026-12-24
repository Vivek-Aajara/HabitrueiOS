import SwiftUI

struct FrequencyPicker: View {
    @Binding var selection: HabitFrequency
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let options: [HabitFrequency] = [.daily, .weekly, .timesPerWeek(3)]

    var body: some View {
        let layout = typeSize >= .xxLarge
            ? AnyLayout(VStackLayout(spacing: 6))
            : AnyLayout(HStackLayout(spacing: 4))
        layout {
            ForEach(options, id: \.self) { option in
                let selected = selection == option
                Button {
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
                        selection = option
                    }
                } label: {
                    Text(option == .timesPerWeek(3) ? "3× / week" : option.label)
                        .font(.subheadline.weight(selected ? .bold : .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                        .foregroundStyle(selected ? AppTheme.onSolid : AppTheme.textPrimary)
                        .padding(.horizontal, 3)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(selected ? AppTheme.accent : Color.clear, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(option == .timesPerWeek(3) ? "Three times per week" : option.label)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(4)
        .background(AppTheme.fieldBackground, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .accessibilityElement(children: .contain)
    }
}

#Preview {
    FrequencyPicker(selection: .constant(.daily)).padding()
}
