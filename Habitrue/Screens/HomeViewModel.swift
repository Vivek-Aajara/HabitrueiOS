import Combine
import Foundation

@MainActor
final class HomeViewModel: ObservableObject {
    private let repository: any HabitStorage
    private let dayProgressRepository: any ProgressStorage
    let demo: DemoStore?
    @Published var simulatedPlace: LocationAnchor?
    private let calendar = Calendar.current

    @Published var isPresentingNewHabit = false
    @Published var todayHabits: [Habit] = []
    @Published var monthProgress: [Date: Double] = [:]
    @Published var displayedMonth: Date = Date()
    @Published var allStats: [DayStat] = []

    let userTagline = "Keep your streak alive"

    init(repository: HabitRepository? = nil, dayProgressRepository: DayProgressRepository? = nil,
         isDemo: Bool = false) {
        if isDemo {
            let store = DemoStore()
            demo = store
            self.repository = store
            self.dayProgressRepository = store
        } else {
            demo = nil
            self.repository = repository ?? HabitRepository()
            self.dayProgressRepository = dayProgressRepository ?? DayProgressRepository()
        }
        loadHabits()
    }

    // MARK: - Derived

    var streakDays: Int {
        todayHabits.map(\.streak).max() ?? 0
    }

    var insights: Insights {
        Insights(habits: todayHabits, stats: allStats, persistedUnlocked: demo?.badges ?? AchievementStore.shared.unlocked)
    }

    var completedHabitCount: Int {
        todayHabits.filter(\.isDone).count
    }

    var todayText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: Date())
    }

    var canGoToNextMonth: Bool {
        !calendar.isDate(displayedMonth, equalTo: Date(), toGranularity: .month)
    }

    // MARK: - Actions

    func loadHabits() {
        todayHabits = repository.fetchAll()
        recordTodayAndRefresh()
    }

    func toggleDone(_ habit: Habit) {
        guard let index = todayHabits.firstIndex(where: { $0.id == habit.id }) else { return }
        var updated = todayHabits[index]
        updated.toggleToday()
        guard repository.save(updated) else { return }
        todayHabits[index] = updated
        recordTodayAndRefresh()
    }

    func addHabit(_ habit: Habit) -> Bool {
        guard repository.save(habit) else { return false }
        todayHabits.append(habit)
        recordTodayAndRefresh()
        return true
    }

    func setLocation(_ anchor: LocationAnchor?, for id: UUID) {
        guard let index = todayHabits.firstIndex(where: { $0.id == id }) else { return }
        do {
            try repository.setLocation(anchor, for: id)
            todayHabits[index].locationAnchor = anchor
        } catch {
            locationSaveFailed = true
        }
    }

    @Published var locationSaveFailed = false

    func deleteHabit(_ habit: Habit) {
        repository.delete(habit)
        todayHabits.removeAll { $0.id == habit.id }
        recordTodayAndRefresh()
    }

    func changeMonth(by offset: Int) {
        if offset > 0 && !canGoToNextMonth { return }
        guard let newMonth = calendar.date(byAdding: .month, value: offset, to: displayedMonth) else { return }
        displayedMonth = newMonth
        refreshMonth()
    }

    // MARK: - Private

    private func recordTodayAndRefresh() {
        dayProgressRepository.recordToday(completed: completedHabitCount, total: todayHabits.count)
        allStats = dayProgressRepository.fetchAllStats()
        if let demo {
            let earned = insights.earnedIDs
            demo.badges.formUnion(earned)
            refreshMonth()
            return
        }
        AchievementStore.shared.record(insights.earnedIDs)
        if AuthService.shared.isSignedIn {
            let summary = insights
            StatsSnapshot.publish(StatsSnapshot(
                day: calendar.startOfDay(for: Date()), completed: summary.completedToday,
                total: summary.habitCount, streak: summary.bestStreak,
                weeklyCompleted: summary.weeklyCompleted, weeklyTotal: summary.weeklyTotal
            ))
        }
        refreshMonth()
    }

    private func refreshMonth() {
        monthProgress = dayProgressRepository.fetchMonth(containing: displayedMonth)
    }
}
