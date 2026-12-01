import SwiftUI

struct BadgeCard: View {
    let badge: Achievement

    var body: some View {
        VStack(spacing: 10) {
            Text(badge.emoji)
                .font(.system(size: 32))
                .frame(width: 66, height: 66)
                .background(badge.tint.opacity(0.16), in: Circle())
                .overlay(Circle().stroke(badge.tint.opacity(badge.isUnlocked ? 0.9 : 0.3), lineWidth: 2))
                .saturation(badge.isUnlocked ? 1 : 0)

            Text(badge.title)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(AppTheme.textPrimary)
            Text(badge.detail)
                .font(.system(size: 12))
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .frame(minHeight: 32, alignment: .top)

            Label(badge.isUnlocked ? "UNLOCKED" : "LOCKED",
                  systemImage: badge.isUnlocked ? "checkmark" : "lock.fill")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(badge.isUnlocked ? badge.tint : AppTheme.textSecondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background((badge.isUnlocked ? badge.tint : AppTheme.textSecondary).opacity(0.15), in: Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .padding(.horizontal, 10)
        .appGlassCard(cornerRadius: 20)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(badge.tint.opacity(badge.isUnlocked ? 0.45 : 0), lineWidth: 1)
        )
        .opacity(badge.isUnlocked ? 1 : 0.6)
    }
}

#Preview {
    BadgeCard(badge: Achievement(id: "seed", emoji: "🌱", title: "First Seed", detail: "Created your first habit",
                                 tint: AppTheme.accentSecondary, isUnlocked: true))
        .frame(width: 170).padding()
}
