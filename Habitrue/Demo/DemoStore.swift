import SwiftUI

@MainActor
protocol HabitStorage {
    func fetchAll() -> [Habit]
    func save(_ habit: Habit) -> Bool
    func setLocation(_ anchor: LocationAnchor?, for id: UUID) throws
    func delete(_ habit: Habit)
}

@MainActor
protocol ProgressStorage {
    func recordToday(completed: Int, total: Int)
    func fetchAllStats() -> [DayStat]
    func fetchMonth(containing date: Date) -> [Date: Double]
}

extension HabitRepository: HabitStorage {}
extension DayProgressRepository: ProgressStorage {}

/// A fresh instance belongs to one presentation. No user account or disk store is needed.
@MainActor
final class DemoStore: HabitStorage, ProgressStorage {
    static let avatar = "🧑🏽‍🎓"
    private var habits: [Habit] = []
    private var history: [DayStat] = []
    private let calendar = Calendar.current
    var badges: Set<String> = []
    // The demo compares place IDs only. These sample pins never enter MapKit or GPS.
    let places = ["Campus library", "Riverfront park", "Gym"].map {
        LocationAnchor(name: $0, latitude: 0, longitude: 0)
    }

    init() {
        let days = DemoHistory.days(endingOn: Date(), calendar: calendar)
        func sample(_ activity: DemoHistory.Activity, _ title: String, _ emoji: String,
                    _ prompt: String, _ color: String, place: LocationAnchor? = nil,
                    frequency: HabitFrequency = .daily) -> Habit {
            Habit(title: title, subtitleLocalized: frequency.label, emoji: emoji,
                  prompt: prompt, frequency: frequency, color: Color(hex: color),
                  isDone: days.first?.completed.contains(activity) == true,
                  streak: DemoHistory.streak(activity, in: days),
                  lastCompletedDate: days.first(where: { $0.completed.contains(activity) })?.date,
                  locationAnchor: place)
        }

        habits = [
            sample(.read, "Read 10 pages", "📚", "Read a chapter between lectures.", "8E4A5F", place: places[0]),
            sample(.walk, "Morning walk", "🌿", "Walk for 20 minutes before breakfast.", "6F8F72", place: places[1]),
            sample(.water, "Drink 2 L of water", "💧", "Refill my bottle after lunch.", "5F7F8A"),
            sample(.workout, "Strength training", "🏋️", "Finish three sets of each exercise.", "B5654A",
                   place: places[2], frequency: .timesPerWeek(3)),
            sample(.code, "Practise SwiftUI", "💻", "Build one small view and test it.", "857861", place: places[0]),
            sample(.journal, "Evening journal", "🌙", "Write down one thing that went well.", "D4B483")
        ]
        let total = habits.count
        history = days.reversed().map { DayStat(day: $0.date, completed: $0.completed.count, total: total) }
    }

    func fetchAll() -> [Habit] {
        for index in habits.indices {
            let last = habits[index].lastCompletedDate
            let done = last.map(calendar.isDateInToday) ?? false
            habits[index].isDone = done
            if !done && !(last.map(calendar.isDateInYesterday) ?? false) { habits[index].streak = 0 }
        }
        return habits
    }

    func save(_ habit: Habit) -> Bool {
        if let i = habits.firstIndex(where: { $0.id == habit.id }) {
            habits[i] = habit
        } else {
            habits.append(habit)
        }
        return true
    }

    func setLocation(_ anchor: LocationAnchor?, for id: UUID) {
        guard let i = habits.firstIndex(where: { $0.id == id }) else { return }
        habits[i].locationAnchor = anchor
    }

    func delete(_ habit: Habit) {
        habits.removeAll { $0.id == habit.id }
    }

    func recordToday(completed: Int, total: Int) {
        let today = calendar.startOfDay(for: Date())
        history.removeAll { calendar.isDate($0.day, inSameDayAs: today) }
        history.append(DayStat(day: today, completed: completed, total: total))
    }

    func fetchAllStats() -> [DayStat] { history }

    func fetchMonth(containing date: Date) -> [Date: Double] {
        var progress: [Date: Double] = [:]
        for day in history where day.total > 0 && calendar.isDate(day.day, equalTo: date, toGranularity: .month) {
            progress[calendar.startOfDay(for: day.day)] = day.ratio
        }
        return progress
    }
}
