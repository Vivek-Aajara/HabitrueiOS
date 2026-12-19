import SwiftUI

struct TodayHabitCard: View {
    let habit: Habit
    var onMarkDone: () -> Void
    var onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(habit.emoji)
                .font(.title2)
                .frame(width: 44, height: 44)
                .background(habit.color.opacity(0.16), in: Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.title).font(.headline)
                    .strikethrough(habit.isDone)
                    .foregroundStyle(habit.isDone ? AppTheme.textSecondary : AppTheme.textPrimary)
                HStack(spacing: 6) {
                    Text(habit.subtitleLocalized.isEmpty ? habit.frequency.label : habit.subtitleLocalized)
                    if habit.streak > 0 {
                        Label(habit.streak == 1 ? "1 day" : "\(habit.streak) days", systemImage: "flame.fill")
                    }
                }
                .font(.caption)
                .foregroundStyle(AppTheme.textSecondary)
                if let anchor = habit.locationAnchor { locationBadge(anchor) }
                if expanded && !habit.prompt.isEmpty {
                    Text(habit.prompt).font(.subheadline).foregroundStyle(AppTheme.textSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .onTapGesture { withAnimation { expanded.toggle() } }
            Menu {
                Button(expanded ? "Hide details" : "Show details") { expanded.toggle() }
                Button("Delete habit", role: .destructive, action: onDelete)
            } label: {
                Image(systemName: "ellipsis").foregroundStyle(AppTheme.textSecondary)
                    .frame(width: 30, height: 44)
            }
            .accessibilityLabel("Habit options")
            Button(action: onMarkDone) {
                Image(systemName: habit.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 28, weight: .light))
                    .foregroundStyle(habit.isDone ? AppTheme.accent : AppTheme.textSecondary)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(DropButtonStyle())
            .accessibilityLabel(habit.isDone ? "Undo \(habit.title)" : "Complete \(habit.title)")
        }
        .padding(.vertical, 10)
        .padding(.leading, 14)
        .padding(.trailing, 6)
        .appGlassCard()
    }

    @State private var expanded = false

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
