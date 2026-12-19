import SwiftUI

struct AchievementsView: View {
    let insights: Insights
    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeaderBar(title: "Achievements")
            ScrollView {
                AppGlassEffectContainer(spacing: 16) {
                    VStack(spacing: 16) {
                        levelCard
                        HStack(spacing: 12) {
                            stat("\(insights.unlockedCount)", "UNLOCKED", AppTheme.accentSecondary)
                            stat("\(insights.lockedCount)", "LOCKED", AppTheme.accent)
                            stat("\(insights.achievementPercent)%", "COMPLETED", AppTheme.warning)
                        }
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(insights.achievements) { BadgeCard(badge: $0) }
                        }
                    }
                    .padding(.horizontal, AppTheme.padding)
                    .padding(.bottom, 24)
                }
            }
        }
        .background(AppTheme.appBackground)
    }

    private var levelCard: some View {
        VStack(spacing: 14) {
            HStack(spacing: 14) {
                Text("\(insights.level)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(AppTheme.onSolid)
                    .frame(width: 46, height: 46)
                    .background(LinearGradient(colors: [AppTheme.accent, AppTheme.accentSecondary],
                                               startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text("Level \(insights.level) · \(insights.levelTitle)")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(AppTheme.textPrimary)
                    Text("\(insights.xpIntoLevel) / \(Insights.xpPerLevel) XP")
                        .font(.system(size: 13))
                        .foregroundStyle(AppTheme.textSecondary)
                }
                Spacer()
                Text("\(Int((insights.levelProgress * 100).rounded()))%")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(AppTheme.accentSecondary)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(AppTheme.fieldBackground)
                    Capsule()
                        .fill(LinearGradient(colors: [AppTheme.accent, AppTheme.accentSecondary],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: proxy.size.width * CGFloat(insights.levelProgress))
                        .animation(.easeOut(duration: 0.8), value: insights.levelProgress)
                }
            }
            .frame(height: 10)
            Text("20 XP per check-in · 10 XP per streak day · 50 XP per habit")
                .font(.system(size: 11))
                .foregroundStyle(AppTheme.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(18)
        .appGlassCard(cornerRadius: 22)
    }

    private func stat(_ value: String, _ label: String, _ tint: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(tint)
            Text(label)
                .font(.system(size: 10, weight: .bold))
                .tracking(0.8)
                .foregroundStyle(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .appGlassCard(cornerRadius: 16)
    }
}

#Preview {
    AchievementsView(insights: Insights(habits: [], stats: []))
}
