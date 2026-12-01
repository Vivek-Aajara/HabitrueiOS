import SwiftUI

struct TodayHabitCard: View {
    let habit: Habit
    var onMarkDone: () -> Void
    var onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 14) {
                Text(habit.emoji)
                    .font(.system(size: 28))
                    .frame(width: 58, height: 58)
                    .appGlassCircle(tint: habit.color, isInteractive: false)

                VStack(alignment: .leading, spacing: 6) {
                    Text(habit.title)
                        .font(.system(size: 19, weight: .bold))
                        .foregroundStyle(AppTheme.textPrimary)
                        .lineLimit(2)

                    HStack(spacing: 8) {
                        Text(habit.subtitleLocalized.isEmpty ? habit.frequency.label : habit.subtitleLocalized)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(habit.color)

                        if habit.streak > 0 {
                            streakBadge
                        }
                    }

                    if let anchor = habit.locationAnchor {
                        locationBadge(anchor)
                    }
                }

                Spacer(minLength: 8)

                if habit.isDone {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(habit.color)
                }

                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(AppTheme.textSecondary)
                        .frame(width: 32, height: 32)
                        .appGlassCircle(tint: AppTheme.textSecondary, isInteractive: false)
                }
                .buttonStyle(.plain)
            }

            Text(habit.prompt)
                .font(.system(size: 15))
                .foregroundStyle(AppTheme.textPrimary.opacity(0.78))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)

            Button(action: onMarkDone) {
                HStack(spacing: 8) {
                    Image(systemName: habit.isDone ? "arrow.uturn.backward.circle.fill" : "checkmark.circle.fill")
                        .font(.system(size: 17, weight: .semibold))
                    Text(habit.isDone ? "Undo completion" : "Mark habit done")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundStyle(AppTheme.textOnAccent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .appGlassControl(cornerRadius: 18, tint: habit.isDone ? habit.color : AppTheme.accent)
            }
            .buttonStyle(.plain)
        }
        .padding(20)
        .appGlassCard()
    }

    private var streakBadge: some View {
        HStack(spacing: 3) {
            Image(systemName: "flame.fill")
            Text(habit.streak == 1 ? "1 day" : "\(habit.streak) days")
        }
        .font(.system(size: 12, weight: .bold))
        .foregroundStyle(.orange)
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(Color.orange.opacity(0.15), in: Capsule())
    }

    private func locationBadge(_ anchor: LocationAnchor) -> some View {
        HStack(spacing: 4) {
            Image(systemName: "mappin.circle.fill")
            Text(anchor.name).lineLimit(1)
        }
        .font(.system(size: 12, weight: .semibold))
        .foregroundStyle(AppTheme.textSecondary)
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(AppTheme.fieldBackground, in: Capsule())
    }
}

#Preview {
    TodayHabitCard(
        habit: Habit(title: "Work out", subtitleLocalized: "Daily", emoji: "🏋️",
                     prompt: "Show up and get one set done.", streak: 5,
                     locationAnchor: LocationAnchor(name: "Gym", latitude: 0, longitude: 0)),
        onMarkDone: {}, onDelete: {}
    )
    .padding()
}
