import Foundation

@MainActor
final class HomeViewModel: ObservableObject {
    private let repository: HabitRepository
    private let dayProgressRepository: DayProgressRepository
    private let calendar = Calendar.current

    @Published var isPresentingNewHabit = false
    @Published var todayHabits: [Habit] = []
    @Published var monthProgress: [Date: Double] = [:]
    @Published var displayedMonth: Date = Date()
    @Published var allStats: [DayStat] = []

    let userTagline = "Keep your streak alive"

    init(repository: HabitRepository? = nil, dayProgressRepository: DayProgressRepository? = nil) {
        self.repository = repository ?? HabitRepository()
        self.dayProgressRepository = dayProgressRepository ?? DayProgressRepository()
        loadHabits()
    }

    // MARK: - Derived

    var streakDays: Int {
        todayHabits.map(\.streak).max() ?? 0
    }

    var insights: Insights {
        Insights(habits: todayHabits, stats: allStats, persistedUnlocked: AchievementStore.shared.unlocked)
    }

    var completedHabitCount: Int {
        todayHabits.filter(\.isDone).count
    }

    var todayText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "'Today,' EEE, MMM d"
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
        todayHabits[index].toggleToday()
        repository.save(todayHabits[index])
        recordTodayAndRefresh()
    }

    func addHabit(_ habit: Habit) {
        repository.save(habit)
        todayHabits.append(habit)
        recordTodayAndRefresh()
    }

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
        AchievementStore.shared.record(insights.earnedIDs)
        refreshMonth()
    }

    private func refreshMonth() {
        monthProgress = dayProgressRepository.fetchMonth(containing: displayedMonth)
    }
}
