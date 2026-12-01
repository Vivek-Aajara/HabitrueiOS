import SwiftUI

struct HomeHeaderView: View {
    let title: String
    let dateText: String
    var avatarEmoji: String = "🧑🏽"
    var onAvatarTap: () -> Void = {}

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(dateText.uppercased())
                    .font(.system(size: 13, weight: .semibold))
                    .tracking(0.5)
                    .foregroundStyle(AppTheme.textSecondary)
                Text(title)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(AppTheme.textPrimary)
            }
            Spacer()
            Button(action: onAvatarTap) {
                HStack(spacing: 8) {
                    Text(avatarEmoji)
                        .font(.system(size: 16))
                        .frame(width: 28, height: 28)
                        .background(
                            LinearGradient(colors: [.orange.opacity(0.45), .pink.opacity(0.45)],
                                           startPoint: .top, endPoint: .bottom),
                            in: Circle()
                        )
                    Text("Profile")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppTheme.textPrimary)
                }
                .padding(.leading, 8)
                .padding(.trailing, 14)
                .padding(.vertical, 8)
                .appGlassControl(cornerRadius: 22)
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    HomeHeaderView(title: "Daily Habits", dateText: "Today, Mon, Nov 30")
        .padding()
}
