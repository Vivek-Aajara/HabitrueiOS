import SwiftUI

// MARK: - Value types

struct DayStat: Identifiable, Hashable {
    let day: Date
    let completed: Int
    let total: Int
    var id: Date { day }
    var ratio: Double { total > 0 ? Double(completed) / Double(total) : 0 }
}

struct WeekDay: Identifiable {
    let id: Int
    let label: String
    let isCompleted: Bool
    let isToday: Bool
}

struct DayCount: Identifiable {
    let day: Date
    let label: String
    let count: Int
    var id: Date { day }
}

struct DayRatio: Identifiable {
    let day: Date
    let ratio: Double
    var id: Date { day }
}

struct Achievement: Identifiable {
    let id: String
    let emoji: String
    let title: String
    let detail: String
    let tint: Color
    let isUnlocked: Bool
}

// MARK: - Insights
// Ex. Approach: one pure struct that turns [Habit] + [DayStat] into everything the
// Stats, Badges, Profile and Home screens show. No Core Data in here, so it is trivial to preview/test.

struct Insights {
    let habits: [Habit]
    let stats: [DayStat]
    var persistedUnlocked: Set<String> = []

    static let xpPerLevel = 500
    private static let levelTitles = ["Seedling", "Sprout", "Explorer", "Habit Builder", "Streak Keeper", "Kaizen Master", "Legend"]

    private var calendar: Calendar { .current }

    // MARK: Basics

    var habitCount: Int { habits.count }
    var bestStreak: Int { habits.map(\.streak).max() ?? 0 }
    var totalCheckIns: Int { stats.reduce(0) { $0 + $1.completed } }
    var completedToday: Int { habits.filter(\.isDone).count }
    var remainingToday: Int { habits.count - completedToday }
    var todayRatio: Double { habits.isEmpty ? 0 : Double(completedToday) / Double(habits.count) }
    var todayPercent: Int { Int((todayRatio * 100).rounded()) }

    var topHabits: [Habit] {
        Array(habits.filter { $0.streak > 0 }.sorted { $0.streak > $1.streak }.prefix(5))
    }

    // MARK: Week

    private var weekStart: Date {
        let today = calendar.startOfDay(for: Date())
        let offset = calendar.component(.weekday, from: today) - 1   // Sunday first
        return calendar.date(byAdding: .day, value: -offset, to: today) ?? today
    }

    private func stat(on day: Date) -> DayStat? {
        stats.first { calendar.isDate($0.day, inSameDayAs: day) }
    }

    var weekDays: [WeekDay] {
        let labels = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
        return labels.enumerated().map { index, label in
            let day = calendar.date(byAdding: .day, value: index, to: weekStart) ?? weekStart
            return WeekDay(
                id: index,
                label: label,
                isCompleted: (stat(on: day)?.completed ?? 0) > 0,
                isToday: calendar.isDateInToday(day)
            )
        }
    }

    private var weekStats: [DayStat] {
        (0..<7)
            .compactMap { calendar.date(byAdding: .day, value: $0, to: weekStart) }
            .compactMap { stat(on: $0) }
    }

    var weeklyCompleted: Int { weekStats.reduce(0) { $0 + $1.completed } }
    var weeklyTotal: Int { weekStats.reduce(0) { $0 + $1.total } }
    var weeklyRatio: Double { weeklyTotal > 0 ? Double(weeklyCompleted) / Double(weeklyTotal) : 0 }

    // MARK: Charts

    /// Check-ins per day for the last 7 days, oldest first, ending today.
    var lastSevenDays: [DayCount] {
        let today = calendar.startOfDay(for: Date())
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return (0..<7).reversed().compactMap { back in
            guard let day = calendar.date(byAdding: .day, value: -back, to: today) else { return nil }
            return DayCount(day: day, label: formatter.string(from: day).uppercased(), count: stat(on: day)?.completed ?? 0)
        }
    }

    /// Completion ratio for the last 28 days, oldest first, ending today (4 rows of 7).
    var lastTwentyEightDays: [DayRatio] {
        let today = calendar.startOfDay(for: Date())
        return (0..<28).reversed().compactMap { back in
            guard let day = calendar.date(byAdding: .day, value: -back, to: today) else { return nil }
            return DayRatio(day: day, ratio: stat(on: day)?.ratio ?? 0)
        }
    }

    // MARK: XP and level

    var xp: Int { totalCheckIns * 20 + bestStreak * 10 + habitCount * 50 }
    var level: Int { xp / Insights.xpPerLevel + 1 }
    var xpIntoLevel: Int { xp % Insights.xpPerLevel }
    var levelProgress: Double { Double(xpIntoLevel) / Double(Insights.xpPerLevel) }
    var levelTitle: String { Insights.levelTitles[min(level - 1, Insights.levelTitles.count - 1)] }

    // MARK: Achievements

    /// Ids earned by the current data. Persisted ids are merged in so a broken streak never re-locks a badge.
    var earnedIDs: Set<String> {
        var ids = Set<String>()
        if habitCount >= 1 || totalCheckIns > 0 { ids.insert("seed") }
        if bestStreak >= 7 { ids.insert("streak7") }
        if weekStats.count >= 3, weeklyTotal > 0, weeklyCompleted == weeklyTotal { ids.insert("perfect") }
        if stats.contains(where: { $0.total > 0 && $0.completed == $0.total }) { ids.insert("champion") }
        if totalCheckIns >= 100 { ids.insert("diamond") }
        if bestStreak >= 21 { ids.insert("sprint") }
        return ids
    }

    var achievements: [Achievement] {
        let earned = earnedIDs.union(persistedUnlocked)
        let defs: [(String, String, String, String, Color)] = [
            ("seed", "🌱", "First Seed", "Created your first habit", AppTheme.accentSecondary),
            ("streak7", "🔥", "Streak Starter", "7-day streak", AppTheme.warning),
            ("perfect", "⭐️", "Perfectionist", "100% weekly check-in", AppTheme.accent),
            ("champion", "🏆", "Champion", "Completed all daily habits", AppTheme.accentSecondary),
            ("diamond", "💎", "Diamond", "100 total check-ins", Color(hex: "74B9FF")),
            ("sprint", "🌙", "21-Day Sprint", "21-day streak", Color(hex: "A29BFE"))
        ]
        return defs.map {
            Achievement(id: $0.0, emoji: $0.1, title: $0.2, detail: $0.3, tint: $0.4, isUnlocked: earned.contains($0.0))
        }
    }

    var unlockedCount: Int { achievements.filter(\.isUnlocked).count }
    var lockedCount: Int { achievements.count - unlockedCount }
    var achievementPercent: Int {
        achievements.isEmpty ? 0 : Int((Double(unlockedCount) / Double(achievements.count) * 100).rounded())
    }
}

// MARK: - Persisted badges

@MainActor
final class AchievementStore {
    static let shared = AchievementStore()
    private let key = "achievements.unlocked"
    private init() {}

    var unlocked: Set<String> {
        Set(UserDefaults.standard.stringArray(forKey: key) ?? [])
    }

    func record(_ ids: Set<String>) {
        let current = unlocked
        let merged = current.union(ids)
        if merged != current { UserDefaults.standard.set(Array(merged), forKey: key) }
    }

    func reset() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
