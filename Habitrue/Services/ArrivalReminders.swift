import Combine
import CoreLocation
import Foundation
import UserNotifications

/// iOS monitors entry into opted-in regions. No background location stream is required.
@MainActor
final class ArrivalReminders: ObservableObject {
    static let shared = ArrivalReminders()
    private static let key = "habitrue.arrivalReminders"
    private let prefix = "habitrue.place."
    private let center = UNUserNotificationCenter.current()
    private let location = CLLocationManager()
    private var work: Task<Void, Never>?
    private var places: [LocationAnchor] = []
    @Published private(set) var enabled = UserDefaults.standard.bool(forKey: ArrivalReminders.key)
    @Published private(set) var requesting = false
    @Published private(set) var message: String?

    private init() {}

    func setEnabled(_ requested: Bool) {
        guard !requesting else { return }
        message = nil
        guard requested else {
            enabled = false
            UserDefaults.standard.set(false, forKey: Self.key)
            reconcile()
            return
        }
        guard !places.isEmpty else {
            message = "Add a location anchor to a habit first."
            return
        }
        guard canMonitor else {
            message = "Enable location on Today and allow Precise Location in iOS Settings."
            return
        }
        guard let uid = AuthService.shared.uid else { return }
        requesting = true
        Task {
            defer { requesting = false }
            let allowed = (try? await center.requestAuthorization(options: [.alert, .sound])) == true
            guard AuthService.shared.uid == uid else { return }
            guard allowed else {
                message = "Allow notifications for Habitrue in iOS Settings to get arrival reminders."
                return
            }
            enabled = true
            UserDefaults.standard.set(true, forKey: Self.key)
            reconcile()
        }
    }

    func update(_ anchors: [LocationAnchor]) {
        var seen = Set<UUID>()
        places = anchors.filter { seen.insert($0.id).inserted }
        if enabled { reconcile() }
    }

    func reset() {
        places = []
        enabled = false
        message = nil
        UserDefaults.standard.removeObject(forKey: Self.key)
        reconcile()
    }

    private var canMonitor: Bool {
        LocationPermissionState(location.authorizationStatus).isAuthorized
            && location.accuracyAuthorization == .fullAccuracy
            && CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self)
    }

    private func identifier(_ place: LocationAnchor) -> String { prefix + place.id.uuidString }

    // Serialize changes so logout or removal wins over an in-flight add.
    private func reconcile() {
        let previous = work
        previous?.cancel()
        work = Task {
            await previous?.value
            guard !Task.isCancelled else { return }
            let pending = await center.pendingNotificationRequests()
            let settings = await center.notificationSettings()
            guard !Task.isCancelled else { return }
            let allowed = settings.authorizationStatus == .authorized
                || settings.authorizationStatus == .provisional
            let active = enabled && allowed && canMonitor && AuthService.shared.isSignedIn
            let target = active ? Array(places.prefix(20)) : []
            let identifiers = Set(target.map { identifier($0) })
            let existing = Set(pending.map(\.identifier).filter { $0.hasPrefix(prefix) })
            let obsolete = existing.subtracting(identifiers)
            if !obsolete.isEmpty { center.removePendingNotificationRequests(withIdentifiers: Array(obsolete)) }
            guard active else {
                if enabled { message = "Arrival reminders paused. Check notification and precise location permissions." }
                return
            }
            message = places.count > 20 ? "Arrival reminders cover the first 20 saved places." : nil
            for place in target {
                guard !Task.isCancelled else { return }
                let id = identifier(place)
                guard !existing.contains(id) else { continue }
                let region = CLCircularRegion(center: place.coordinate, radius: place.radius, identifier: id)
                region.notifyOnEntry = true
                region.notifyOnExit = false
                let content = UNMutableNotificationContent()
                content.title = "Habitrue"
                content.body = "You’re near a saved place. Check your habits for today."
                content.sound = .default
                let trigger = UNLocationNotificationTrigger(region: region, repeats: true)
                do {
                    try await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
                } catch {
                    if !Task.isCancelled { message = "Some arrival reminders couldn’t be scheduled on this device." }
                }
            }
        }
    }
}
