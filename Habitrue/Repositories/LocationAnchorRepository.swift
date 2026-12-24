import CoreData

@MainActor
final class LocationAnchorRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext? = nil) {
        self.context = context ?? PersistenceController.shared.container.viewContext
    }

    func fetchAll() -> [LocationAnchor] {
        let request: NSFetchRequest<LocationAnchorEntity> = LocationAnchorEntity.fetchRequest()
        request.predicate = NSPredicate(format: "habits.@count > 0")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \LocationAnchorEntity.name, ascending: true)]
        return (try? context.fetch(request))?.map { $0.toModel() } ?? []
    }
}
