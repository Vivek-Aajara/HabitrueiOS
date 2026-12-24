import SwiftUI

struct LocationFieldRow: View {
    @Binding var anchor: LocationAnchor?
    var demoPlaces: [LocationAnchor]? = nil
    @State private var isPickerPresented = false

    var body: some View {
        HStack(spacing: 4) {
            Button { isPickerPresented = true } label: {
                HStack(spacing: 12) {
                    Image(systemName: anchor == nil ? "mappin.and.ellipse" : "mappin.circle.fill")
                        .font(.title3.weight(.medium))
                        .foregroundStyle(AppTheme.onSolid)
                        .frame(width: 42, height: 42)
                        .background(AppTheme.accent, in: Circle())
                    VStack(alignment: .leading, spacing: 4) {
                        Text(anchor?.name ?? "Add location anchor")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(AppTheme.textPrimary)
                            .lineLimit(2)
                        Text(anchor.map { "\(Int($0.radius)) m radius · Edit place" }
                             ?? "Show this habit first when nearby")
                            .font(.footnote)
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    Image(systemName: anchor == nil ? "chevron.right" : "pencil")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.accent)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(demoPlaces == nil ? "Opens the map and radius picker" : "Choose a sample place")
            if anchor != nil {
                Button { anchor = nil } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(AppTheme.textSecondary)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove location anchor")
            }
        }
        .padding(.leading, 14)
        .padding(.trailing, anchor == nil ? 16 : 4)
        .padding(.vertical, 14)
        .appGlassCard(cornerRadius: 18)
        .sheet(isPresented: $isPickerPresented) {
            PlaceSelectionSheet(demoPlaces: demoPlaces, editing: anchor) { anchor = $0 }
        }
    }
}

#Preview {
    LocationFieldRow(anchor: .constant(nil)).padding()
}
