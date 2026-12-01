import SwiftUI
import CoreData

extension HabitEntity {
    func toHabit() -> Habit {
        let calendar = Calendar.current
        let doneToday = lastCompletedDate.map(calendar.isDateInToday) ?? false
        let doneYesterday = lastCompletedDate.map(calendar.isDateInYesterday) ?? false
        let streakAlive = doneToday || doneYesterday

        return Habit(
            id: id ?? UUID(),
            title: title ?? "",
            subtitleLocalized: subtitleLocalized ?? "",
            emoji: emoji ?? "🎯",
            prompt: prompt ?? "",
            frequency: HabitFrequency(raw: frequencyRaw ?? "daily", timesPerWeek: Int(timesPerWeekValue)),
            color: Color(hex: colorHex ?? "007AFF"),
            isDone: doneToday,
            streak: streakAlive ? Int(streak) : 0,
            lastCompletedDate: lastCompletedDate,
            locationAnchor: locationAnchor?.toModel()
        )
    }

    // Location is linked in HabitRepository.save (it needs the context to find/create the anchor).
    func update(from habit: Habit) {
        id = habit.id
        title = habit.title
        subtitleLocalized = habit.subtitleLocalized
        emoji = habit.emoji
        prompt = habit.prompt
        frequencyRaw = habit.frequency.rawKey
        timesPerWeekValue = Int16(habit.frequency.timesPerWeekValue)
        colorHex = habit.color.hexString
        isDone = habit.isDone
        streak = Int16(habit.streak)
        lastCompletedDate = habit.lastCompletedDate
        if createdAt == nil { createdAt = Date() }
        updatedAt = Date()
    }
}
