import SwiftUI

// Live preview at the top of New Habit: updates as the user types and picks.
struct HabitPreviewCard: View {
    let emoji: String
    let title: String
    let subtitle: String
    let color: Color

    var body: some View {
        HStack(spacing: 14) {
            Text(emoji)
                .font(.system(size: 28))
                .frame(width: 58, height: 58)
                .background(color.opacity(0.28), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(color.opacity(0.7), lineWidth: 1))
            VStack(alignment: .leading, spacing: 4) {
                Text(title.isEmpty ? "Your new habit" : title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(title.isEmpty ? AppTheme.textSecondary : AppTheme.textPrimary)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(AppTheme.textSecondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appGlassCard(cornerRadius: 20)
    }
}

#Preview {
    HabitPreviewCard(emoji: "🎯", title: "Morning focus routine", subtitle: "Daily · A calm start", color: AppTheme.accent).padding()
}
