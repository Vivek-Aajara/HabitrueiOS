import CoreData

@MainActor
final class DayProgressRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext? = nil) {
        self.context = context ?? PersistenceController.shared.container.viewContext
    }

    func recordToday(completed: Int, total: Int) {
        let today = Calendar.current.startOfDay(for: Date())
        let found = existing(for: today)
        let entity = found ?? DayProgressEntity(context: context)

        let changed = found == nil
            || entity.completedCount != Int16(completed)
            || entity.totalCount != Int16(total)

        entity.day = today
        entity.completedCount = Int16(completed)
        entity.totalCount = Int16(total)
        saveContext()

        if changed {
            SyncService.shared.pushProgress(day: today, completed: completed, total: total)
        }
    }

    func fetchMonth(containing date: Date) -> [Date: Double] {
        let calendar = Calendar.current
        guard let interval = calendar.dateInterval(of: .month, for: date) else { return [:] }

        let request: NSFetchRequest<DayProgressEntity> = DayProgressEntity.fetchRequest()
        request.predicate = NSPredicate(
            format: "day >= %@ AND day < %@",
            interval.start as NSDate, interval.end as NSDate
        )

        let entities = (try? context.fetch(request)) ?? []
        var result: [Date: Double] = [:]
        for entity in entities {
            guard let entityDay = entity.day, entity.totalCount > 0 else { continue }
            result[calendar.startOfDay(for: entityDay)] =
                Double(entity.completedCount) / Double(entity.totalCount)
        }
        return result
    }

    /// Every recorded day, oldest first. Feeds Stats, Badges and the profile matrix.
    func fetchAllStats() -> [DayStat] {
        let request: NSFetchRequest<DayProgressEntity> = DayProgressEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \DayProgressEntity.day, ascending: true)]
        let calendar = Calendar.current
        return ((try? context.fetch(request)) ?? []).compactMap { entity in
            guard let day = entity.day else { return nil }
            return DayStat(day: calendar.startOfDay(for: day),
                           completed: Int(entity.completedCount),
                           total: Int(entity.totalCount))
        }
    }

    private func existing(for day: Date) -> DayProgressEntity? {
        let request: NSFetchRequest<DayProgressEntity> = DayProgressEntity.fetchRequest()
        request.predicate = NSPredicate(format: "day == %@", day as NSDate)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }

    private func saveContext() {
        guard context.hasChanges else { return }
        try? context.save()
    }
}
