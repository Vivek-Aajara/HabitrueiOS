import Foundation

@MainActor
final class HomeViewModel: ObservableObject {
    private let repository: HabitRepository

    @Published var isPresentingNewHabit = false
    @Published var isProfileMenuPresented = false
    @Published var showSettings = false
    @Published var todayHabits: [Habit] = []
    @Published var weekDays: [WeekDayStatus] = []

    let userTagline = "Keep your streak alive"

    init(repository: HabitRepository? = nil) {
        self.repository = repository ?? HabitRepository()
        loadHabits()
    }

    func loadHabits() {
        todayHabits = repository.fetchAll()
        updateWeekProgress()
    }

    var todayText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "'Today,' MMMM d"
        return formatter.string(from: Date())
    }

    var completedHabitCount: Int {
        todayHabits.filter(\.isDone).count
    }

    /// Best streak across all habits — used by StreakCard.
    var streakDays: Int {
        todayHabits.map(\.streak).max() ?? 0
    }

    func toggleDone(_ habit: Habit) {
        repository.toggleCheckIn(for: habit)
        loadHabits() // re-derive isDone/streak from real check-in data
    }

    func addHabit(_ habit: Habit) {
        repository.save(habit)
        loadHabits()
    }

    func deleteHabit(_ habit: Habit) {
        repository.delete(habit)
        loadHabits()
    }

    private func updateWeekProgress() {
            let labels = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
            let completion = repository.weekCompletion()
            weekDays = labels.enumerated().map { WeekDayStatus(label: $0.element, isCompleted: completion[$0.offset]) }
        }
}
