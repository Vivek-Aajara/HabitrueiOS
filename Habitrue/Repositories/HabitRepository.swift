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
        return (try? context.fetch(request))?.map { $0.toHabit() } ?? []
    }

    func save(_ habit: Habit) -> Bool {
        let entity = existing(id: habit.id) ?? HabitEntity(context: context)
        entity.update(from: habit)
        entity.locationAnchor = habit.locationAnchor.map { anchorEntity(for: $0) }
        do { try context.save() }
        catch {
            context.rollback()
            return false
        }
        SyncService.shared.pushHabit(entity)
        return true
    }

    // Changing a device-only place must not update the cloud habit or its timestamp.
    func setLocation(_ anchor: LocationAnchor?, for id: UUID) throws {
        guard let entity = existing(id: id) else { throw CocoaError(.fileNoSuchFile) }
        let old = entity.locationAnchor
        entity.locationAnchor = anchor.map { anchorEntity(for: $0) }
        if let old, old !== entity.locationAnchor, (old.habits?.count ?? 0) == 0 {
            context.delete(old)
        }
        do { try context.save() }
        catch {
            context.rollback()
            throw error
        }
    }

    func delete(_ habit: Habit) {
        guard let entity = existing(id: habit.id) else { return }
        let id = habit.id
        let old = entity.locationAnchor
        entity.locationAnchor = nil
        if let old, (old.habits?.count ?? 0) == 0 { context.delete(old) }
        context.delete(entity)
        saveContext()
        SyncService.shared.pushHabitDeletion(id: id)
    }

    private func existing(id: UUID) -> HabitEntity? {
        let request: NSFetchRequest<HabitEntity> = HabitEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }

    private func anchorEntity(for anchor: LocationAnchor) -> LocationAnchorEntity {
        let request: NSFetchRequest<LocationAnchorEntity> = LocationAnchorEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", anchor.id as CVarArg)
        request.fetchLimit = 1
        let entity = (try? context.fetch(request).first) ?? LocationAnchorEntity(context: context)
        entity.update(from: anchor)
        return entity
    }

    private func saveContext() {
        guard context.hasChanges else { return }
        try? context.save()
    }
}
