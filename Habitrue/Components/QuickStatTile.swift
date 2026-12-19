import SwiftUI

// Two of these sit side by side on Home (Analytics, Badges).
struct QuickStatTile: View {
    let icon: String
    let title: String
    let subtitle: String
    let tint: Color
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                    .frame(width: 40, height: 40)
                    .background(AppTheme.textPrimary.opacity(0.12), in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(AppTheme.textPrimary)
                    Text(subtitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(AppTheme.textPrimary.opacity(0.75))
                }
                Spacer(minLength: 0)
            }
            .padding(14)
            .frame(maxWidth: .infinity)
            .dropGlass(RoundedRectangle(cornerRadius: 20, style: .continuous), tint: tint)
        }
        .buttonStyle(DropButtonStyle())
    }
}

#Preview {
    HStack {
        QuickStatTile(icon: "chart.bar.fill", title: "Analytics", subtitle: "Charts & XP", tint: AppTheme.accent, action: {})
        QuickStatTile(icon: "trophy.fill", title: "Badges", subtitle: "4 Unlocked", tint: AppTheme.warning, action: {})
    }
    .padding()
    .background(AppTheme.appBackground)
}
