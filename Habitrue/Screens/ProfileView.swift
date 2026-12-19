import SwiftUI

struct ProfileView: View {
    @ObservedObject var profile: UserProfileStore
    let insights: Insights
    var onOpenSettings: () -> Void = {}

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                AppGlassEffectContainer(spacing: 20) {
                    VStack(spacing: 20) {
                        avatarCard
                        summaryCard
                        settingsButton
                    }
                    .padding(.horizontal, AppTheme.padding)
                    .padding(.vertical, 16)
                }
            }
            .background(AppTheme.appBackground)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    // MARK: - Sections

    private var avatarCard: some View {
        VStack(spacing: 12) {
            Text(profile.avatarEmoji)
                .font(.system(size: 52))
                .frame(width: 96, height: 96)
                .background(AppTheme.fieldBackground.opacity(0.5), in: Circle())
            Text("Keep the streak going!")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(AppTheme.textPrimary)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .appGlassCard(cornerRadius: 22)
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionKicker(title: "YOUR SUMMARY")
            VStack(spacing: 0) {
                statRow(title: "Best streak", value: "🔥 \(insights.bestStreak)")
                Divider().padding(.leading, 16)
                statRow(title: "Badges unlocked", value: "🏆 \(insights.unlockedCount)")
                Divider().padding(.leading, 16)
                statRow(title: "Check-ins this week",
                        value: "\(insights.weeklyCompleted) of \(insights.weeklyTotal)")
            }
            .appGlassCard(cornerRadius: 22)
        }
    }

    private var settingsButton: some View {
        Button {
            dismiss()
            onOpenSettings()
        } label: {
            Label("Settings", systemImage: "gearshape.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(AppTheme.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(16)
                .appGlassCard(cornerRadius: 22)
        }
        .buttonStyle(.plain)
    }

    private func statRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppTheme.textPrimary)
            Spacer()
            Text(value)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(AppTheme.textSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

#Preview {
    ProfileView(profile: .shared, insights: HomeViewModel().insights)
}
