import SwiftUI

struct LocationFieldRow: View {
    @Binding var anchor: LocationAnchor?
    @State private var isPickerPresented = false

    var body: some View {
        HStack(spacing: 12) {
            Button { isPickerPresented = true } label: {
                HStack(spacing: 12) {
                    Image(systemName: anchor == nil ? "mappin.and.ellipse" : "mappin.circle.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(AppTheme.accent)
                        .frame(width: 38, height: 38)
                        .appGlassCircle(tint: AppTheme.accent, isInteractive: false)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(anchor?.name ?? "Add location")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(AppTheme.textPrimary)
                        Text(anchor.map { "\(Int($0.radius)) m arrival radius" } ?? "Surface this habit when you arrive")
                            .font(.system(size: 12))
                            .foregroundStyle(AppTheme.textSecondary)
                    }

                    Spacer(minLength: 0)

                    if anchor == nil {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if anchor != nil {
                Button { anchor = nil } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(AppTheme.textSecondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .appGlassCard(cornerRadius: 18)
        .sheet(isPresented: $isPickerPresented) {
            LocationPickerView(editing: anchor) { anchor = $0 }
        }
    }
}

#Preview {
    LocationFieldRow(anchor: .constant(nil))
        .padding()
}
