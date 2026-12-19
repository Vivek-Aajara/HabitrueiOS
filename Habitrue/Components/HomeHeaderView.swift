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
                    .font(.system(size: 32, weight: .semibold, design: .serif))
                    .foregroundStyle(AppTheme.textPrimary)
            }
            Spacer()
            Button(action: onAvatarTap) {
                Text(avatarEmoji)
                    .font(.title3)
                    .frame(width: 44, height: 44)
                    .background(AppTheme.cardLight, in: Circle())
                    .overlay(Circle().strokeBorder(AppTheme.divider))
            }
            .accessibilityLabel("Profile")
            .buttonStyle(DropButtonStyle())
        }
    }
}

#Preview {
    HomeHeaderView(title: "Daily Habits", dateText: "Today, Mon, Nov 30")
        .padding()
        .background(AppTheme.appBackground)
}
