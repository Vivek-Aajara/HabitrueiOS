import SwiftUI

struct ProfileView: View {
    @ObservedObject var profile: UserProfileStore
    let insights: Insights
    var onOpenSettings: () -> Void = {}
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeaderBar(title: "Profile") { dismiss() }
            ScrollView {
                VStack(spacing: 20) {
                    Circle()
                        .fill(LinearGradient(colors: [.orange.opacity(0.35), .pink.opacity(0.35)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 92, height: 92)
                        .appGlassCircle(tint: .orange, isInteractive: false)
                        .overlay(Text(profile.avatarEmoji).font(.system(size: 44)))

                    VStack(spacing: 6) {
                        Text(profile.displayName)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(AppTheme.textPrimary)
                        if !profile.email.isEmpty {
                            Text(profile.email)
                                .font(.system(size: 14))
                                .foregroundStyle(AppTheme.textSecondary)
                        }
                        Text("Level \(insights.level) · \(insights.levelTitle)")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(AppTheme.accentSecondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(AppTheme.accentSecondary.opacity(0.15), in: Capsule())
                    }

                    HStack(spacing: 12) {
                        statCard(emoji: "🔥", value: "\(insights.bestStreak)", label: "Day Streak")
                        statCard(emoji: "⭐️", value: "\(insights.habitCount)", label: "Habits")
                        statCard(emoji: "✅", value: "\(insights.totalCheckIns)", label: "Check-ins")
                    }

                    ConsistencyMatrix(days: insights.lastTwentyEightDays)

                    Button {
                        dismiss()
                        onOpenSettings()
                    } label: {
                        Text("Account Settings")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(colors: [AppTheme.accent, AppTheme.accentSecondary],
                                               startPoint: .leading, endPoint: .trailing),
                                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(AppTheme.padding)
            }
        }
        .background(AppTheme.appBackground)
    }

    private func statCard(emoji: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(emoji).font(.system(size: 20))
            Text(value).font(.system(size: 22, weight: .bold)).foregroundStyle(AppTheme.textPrimary)
            Text(label).font(.system(size: 11)).foregroundStyle(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .appGlassCard(cornerRadius: 16)
    }
}

#Preview {
    ProfileView(profile: .shared, insights: Insights(habits: [], stats: []))
}
