import CoreData

@MainActor
final class HabitRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext? = nil) {
        self.context = context ?? PersistenceController.shared.container.viewContext
    }

    func fetchAll() -> [Habit] {
        let request: NSFetchRequest<HabitEntity> = HabitEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \HabitEntity.createdAt, ascending: true)]
        let entities = (try? context.fetch(request)) ?? []
        return entities.map { entity in
            var habit = entity.toHabit()
            let checkIns = (entity.checkIns as? Set<CheckInEntity>) ?? []
            habit.streak = StreakCalculator.currentStreak(checkIns: Array(checkIns))
            habit.isDone = checkIns.contains { cal.isDateInToday($0.date ?? .distantPast) }
            return habit
        }
    }
    /// true/false for each day of the current week (Sun...Sat), true if ANY habit was checked in that day.
        func weekCompletion() -> [Bool] {
            let request: NSFetchRequest<CheckInEntity> = CheckInEntity.fetchRequest()
            let checkIns = (try? context.fetch(request)) ?? []
            return StreakCalculator.weekCompletion(checkIns: checkIns)
        }
    
    func save(_ habit: Habit) {
        let entity = existing(id: habit.id) ?? HabitEntity(context: context)
        entity.update(from: habit)
        saveContext()
    }

    /// Toggle today's check-in — creates or removes today's CheckInEntity, doesn't just flip a bool.
    func toggleCheckIn(for habit: Habit) {
        guard let entity = existing(id: habit.id) else { return }
        if let todays = todayCheckIn(for: entity) {
            context.delete(todays)
        } else {
            CheckInEntity.create(for: entity, on: .now, in: context)
        }
        saveContext()
    }

    func delete(_ habit: Habit) {
        guard let entity = existing(id: habit.id) else { return }
        context.delete(entity)
        saveContext()
    }

    private func todayCheckIn(for entity: HabitEntity) -> CheckInEntity? {
        let checkIns = (entity.checkIns as? Set<CheckInEntity>) ?? []
        return checkIns.first { cal.isDateInToday($0.date ?? .distantPast) }
    }

    private func existing(id: UUID) -> HabitEntity? {
        let request: NSFetchRequest<HabitEntity> = HabitEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }

    private func saveContext() {
        guard context.hasChanges else { return }
        try? context.save()
    }

    private var cal: Calendar { Calendar.current }
}
