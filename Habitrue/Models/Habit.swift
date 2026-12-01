import SwiftUI

struct Habit: Identifiable {
    var id: UUID = UUID()
    var title: String
    var subtitleLocalized: String = ""
    var emoji: String = "🎯"
    var prompt: String = "Complete this habit today to keep your streak alive."
    var frequency: HabitFrequency = .daily
    var color: Color = AppTheme.accent
    var isDone: Bool = false
    var streak: Int = 0
    var lastCompletedDate: Date? = nil
    var locationAnchor: LocationAnchor? = nil

    mutating func toggleToday(calendar: Calendar = .current) {
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)

        if isDone {
            isDone = false
            streak = max(0, streak - 1)
            lastCompletedDate = streak > 0 ? yesterday : nil
        } else {
            if let last = lastCompletedDate, let yesterday,
               calendar.isDate(last, inSameDayAs: yesterday) {
                streak += 1
            } else {
                streak = 1
            }
            isDone = true
            lastCompletedDate = Date()
        }
    }
}
