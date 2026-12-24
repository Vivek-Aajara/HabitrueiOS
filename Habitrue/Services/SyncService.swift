import CoreData
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore

@MainActor
private final class ResumeGate { var isDone = false }

@MainActor
final class SyncService {
    static let shared = SyncService()

    private let lastUserKey = "sync.lastUserID"
    private var lastPull = Date.distantPast

    private var db: Firestore { Firestore.firestore() }
    private var context: NSManagedObjectContext { PersistenceController.shared.container.viewContext }

    private var uid: String? {
        guard FirebaseApp.app() != nil else { return nil }
        return Auth.auth().currentUser?.uid
    }

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private init() {}

    private func userDoc(_ uid: String) -> DocumentReference {
        db.collection("users").document(uid)
    }

    // MARK: - Session

    /// Call right after sign in / sign up, before showing Home.
    func startSession(uid: String) async {
        adoptLocalStore(for: uid)
        await pullProfile(uid: uid)
        await pullHabits(uid: uid)
        await pullProgress(uid: uid, since: nil)
        lastPull = Date()
    }

    /// Cheap refresh for app launch / foreground. Habits plus the last two months of progress, max once a minute.
    func refresh() async {
        guard let uid, Date().timeIntervalSince(lastPull) > 60 else { return }
        lastPull = Date()
        await pullHabits(uid: uid)
        let calendar = Calendar.current
        let since = calendar.date(byAdding: .month, value: -1, to: Date())
            .flatMap { calendar.dateInterval(of: .month, for: $0)?.start }
        await pullProgress(uid: uid, since: since)
    }

    /// Logout: flush queued writes (needs the auth token), sign out, then clear this device.
    func endSession() async throws {
        await flushPendingWrites()
        try AuthService.shared.signOut()
        StatsSnapshot.publish(nil)
        wipeLocalData()
        UserProfileStore.shared.reset()
        UserDefaults.standard.removeObject(forKey: lastUserKey)
        lastPull = .distantPast
    }

    // Local data from before Firebase (or from a crash) is adopted by the first account that signs in.
    // If a different account was last on this device, its data is wiped so nothing leaks across users.
    private func adoptLocalStore(for uid: String) {
        let defaults = UserDefaults.standard
        if let last = defaults.string(forKey: lastUserKey), last != uid {
            StatsSnapshot.publish(nil)
            wipeLocalData()
            UserProfileStore.shared.reset()
        }
        defaults.set(uid, forKey: lastUserKey)
    }

    func wipeLocalData() {
        ArrivalReminders.shared.reset()
        for name in ["HabitEntity", "DayProgressEntity", "LocationAnchorEntity"] {
            let request = NSFetchRequest<NSManagedObject>(entityName: name)
            for object in (try? context.fetch(request)) ?? [] {
                context.delete(object)
            }
        }
        try? context.save()
    }

    // Waits for the server to confirm queued writes, but gives up after `timeout` so offline logout never hangs.
    func flushPendingWrites(timeout: UInt64 = 4_000_000_000) async {
        let firestore = db
        let gate = ResumeGate()
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let finish: @MainActor () -> Void = {
                guard !gate.isDone else { return }
                gate.isDone = true
                continuation.resume()
            }
            firestore.waitForPendingWrites { _ in
                Task { @MainActor in finish() }
            }
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: timeout)
                finish()
            }
        }
    }

    // MARK: - Push (fire-and-forget; Firestore queues these while offline)

    func pushHabit(_ entity: HabitEntity) {
        guard let uid, let id = entity.id else { return }
        var data: [String: Any] = [
            "title": entity.title ?? "",
            "subtitleLocalized": entity.subtitleLocalized ?? "",
            "emoji": entity.emoji ?? "🎯",
            "prompt": entity.prompt ?? "",
            "frequencyRaw": entity.frequencyRaw ?? "daily",
            "timesPerWeek": Int(entity.timesPerWeekValue),
            "colorHex": entity.colorHex ?? "007AFF",
            "streak": Int(entity.streak),
            "createdAt": Timestamp(date: entity.createdAt ?? Date()),
            "updatedAt": Timestamp(date: entity.updatedAt ?? Date()),
            "isDeleted": false
        ]
        if let last = entity.lastCompletedDate {
            data["lastCompletedDate"] = Timestamp(date: last)
        } else {
            data["lastCompletedDate"] = NSNull()
        }
        userDoc(uid).collection("habits").document(id.uuidString).setData(data, merge: true)
    }

    // Overwrites the whole document so only the tombstone remains (no leftover title/emoji).
    func pushHabitDeletion(id: UUID) {
        guard let uid else { return }
        userDoc(uid).collection("habits").document(id.uuidString)
            .setData(["isDeleted": true, "updatedAt": Timestamp(date: Date())])
    }

    func pushProgress(day: Date, completed: Int, total: Int) {
        guard total > 0, let uid else { return }
        let start = Calendar.current.startOfDay(for: day)
        userDoc(uid).collection("progress").document(Self.dayFormatter.string(from: start))
            .setData(["day": Timestamp(date: start), "completed": completed, "total": total])
    }

    func pushProfile(_ profile: UserProfileStore) {
        guard let uid else { return }
        userDoc(uid).setData([
            "firstName": profile.firstName,
            "lastName": profile.lastName,
            "email": profile.email,
            "avatarEmoji": profile.avatarEmoji,
            "updatedAt": Timestamp(date: Date())
        ], merge: true)
    }

    // MARK: - Pull

    private func pullProfile(uid: String) async {
        let profile = UserProfileStore.shared
        if let snapshot = try? await userDoc(uid).getDocument(), snapshot.exists, let data = snapshot.data() {
            profile.firstName = data["firstName"] as? String ?? profile.firstName
            profile.lastName = data["lastName"] as? String ?? profile.lastName
            profile.email = data["email"] as? String ?? profile.email
            profile.avatarEmoji = data["avatarEmoji"] as? String ?? profile.avatarEmoji
        } else if !profile.firstName.isEmpty || !profile.email.isEmpty {
            pushProfile(profile)
        }
    }

    // Merge rule per habit id:
    //   remote tombstone newer than local -> delete local
    //   remote newer -> overwrite local
    //   local newer  -> push local
    //   only local   -> push local (created offline, or before Firebase existed)
    //   only remote  -> create local
    private func pullHabits(uid: String) async {
        guard let snapshot = try? await userDoc(uid).collection("habits").getDocuments(), self.uid == uid else { return }

        let request: NSFetchRequest<HabitEntity> = HabitEntity.fetchRequest()
        var localByID: [UUID: HabitEntity] = [:]
        for local in (try? context.fetch(request)) ?? [] {
            if let id = local.id { localByID[id] = local }
        }
        var remoteIDs = Set<UUID>()

        for doc in snapshot.documents {
            guard let id = UUID(uuidString: doc.documentID) else { continue }
            remoteIDs.insert(id)

            let data = doc.data()
            let remoteUpdated = (data["updatedAt"] as? Timestamp)?.dateValue() ?? .distantPast
            let isDeleted = data["isDeleted"] as? Bool ?? false
            let local = localByID[id]
            let localUpdated = local?.updatedAt ?? .distantPast

            if isDeleted {
                if let local, localUpdated <= remoteUpdated { context.delete(local) }
                continue
            }

            if let local {
                if remoteUpdated > localUpdated {
                    apply(data, to: local, id: id, updatedAt: remoteUpdated)
                } else if localUpdated > remoteUpdated {
                    pushHabit(local)
                }
            } else {
                apply(data, to: HabitEntity(context: context), id: id, updatedAt: remoteUpdated)
            }
        }

        for (id, local) in localByID where !remoteIDs.contains(id) {
            if local.updatedAt == nil { local.updatedAt = Date() }
            pushHabit(local)
        }

        if context.hasChanges { try? context.save() }
    }

    private func apply(_ data: [String: Any], to entity: HabitEntity, id: UUID, updatedAt: Date) {
        entity.id = id
        entity.title = data["title"] as? String ?? ""
        entity.subtitleLocalized = data["subtitleLocalized"] as? String ?? ""
        entity.emoji = data["emoji"] as? String ?? "🎯"
        entity.prompt = data["prompt"] as? String ?? ""
        entity.frequencyRaw = data["frequencyRaw"] as? String ?? "daily"
        entity.timesPerWeekValue = Int16(clamping: data["timesPerWeek"] as? Int ?? 0)
        entity.colorHex = data["colorHex"] as? String ?? "007AFF"
        entity.streak = Int16(clamping: data["streak"] as? Int ?? 0)
        entity.lastCompletedDate = (data["lastCompletedDate"] as? Timestamp)?.dateValue()
        entity.isDone = entity.lastCompletedDate.map(Calendar.current.isDateInToday) ?? false
        entity.createdAt = (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
        entity.updatedAt = updatedAt
    }

    // Progress days: create locally if missing, otherwise keep local (this device writes it on every change).
    private func pullProgress(uid: String, since: Date?) async {
        var query: Query = userDoc(uid).collection("progress")
        if let since {
            query = query.whereField("day", isGreaterThanOrEqualTo: Timestamp(date: since))
        }
        guard let snapshot = try? await query.getDocuments(), self.uid == uid else { return }

        let calendar = Calendar.current
        let request: NSFetchRequest<DayProgressEntity> = DayProgressEntity.fetchRequest()
        var localByDay: [Date: DayProgressEntity] = [:]
        for local in (try? context.fetch(request)) ?? [] {
            if let day = local.day { localByDay[calendar.startOfDay(for: day)] = local }
        }
        var remoteDays = Set<Date>()

        for doc in snapshot.documents {
            let data = doc.data()
            guard let day = (data["day"] as? Timestamp)?.dateValue() else { continue }
            let start = calendar.startOfDay(for: day)
            remoteDays.insert(start)
            guard localByDay[start] == nil else { continue }

            let entity = DayProgressEntity(context: context)
            entity.day = start
            entity.completedCount = Int16(clamping: data["completed"] as? Int ?? 0)
            entity.totalCount = Int16(clamping: data["total"] as? Int ?? 0)
        }

        for (day, local) in localByDay where !remoteDays.contains(day) {
            if let since, day < since { continue }
            pushProgress(day: day, completed: Int(local.completedCount), total: Int(local.totalCount))
        }

        if context.hasChanges { try? context.save() }
    }
}
