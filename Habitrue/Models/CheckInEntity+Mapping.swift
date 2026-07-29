import CoreData
import Foundation

extension CheckInEntity {
    static func create(for habitEntity: HabitEntity, on date: Date, in context: NSManagedObjectContext) {
        let entry = CheckInEntity(context: context)
        entry.id = UUID()
        entry.date = Calendar.current.startOfDay(for: date)
        entry.habit = habitEntity
    }
}

enum StreakCalculator {
    /// Consecutive days (from today backwards) with a check-in.
    static func currentStreak(checkIns: [CheckInEntity]) -> Int {
        let cal = Calendar.current
        let days = Set(checkIns.compactMap { $0.date }.map { cal.startOfDay(for: $0) })
        var streak = 0
        var day = cal.startOfDay(for: .now)
        while days.contains(day) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: day) else { break }
            day = prev
        }
        return streak
    }

    /// true/false for each of the last 7 days (Sun...Sat of current week), for WeekProgressCard.
    static func weekCompletion(checkIns: [CheckInEntity]) -> [Bool] {
        let cal = Calendar.current
        let days = Set(checkIns.compactMap { $0.date }.map { cal.startOfDay(for: $0) })
        guard let weekStart = cal.dateInterval(of: .weekOfYear, for: .now)?.start else { return Array(repeating: false, count: 7) }
        return (0..<7).map { offset in
            guard let d = cal.date(byAdding: .day, value: offset, to: weekStart) else { return false }
            return days.contains(cal.startOfDay(for: d))
        }
    }
}
