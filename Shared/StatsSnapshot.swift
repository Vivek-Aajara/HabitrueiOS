import Foundation
import WidgetKit

/// The app writes only aggregate progress. The extension never opens Firebase or Core Data.
struct StatsSnapshot: Codable, Equatable {
    static let kind = "HabitrueStats"
    static let statsURL = URL(string: "habitrue://stats")!
    let day: Date
    let completed: Int
    let total: Int
    let streak: Int
    let weeklyCompleted: Int
    let weeklyTotal: Int

    static func matches(_ url: URL) -> Bool {
        guard let parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return false }
        return parts.scheme?.lowercased() == "habitrue" && parts.host?.lowercased() == "stats"
            && parts.user == nil && parts.password == nil && parts.port == nil
            && (parts.path.isEmpty || parts.path == "/")
    }

    private static var file: URL? {
        guard let group = Bundle.main.object(forInfoDictionaryKey: "HabitrueAppGroup") as? String,
              let directory = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)
        else { return nil }
        return directory.appendingPathComponent("stats-v1.json")
    }

    static func read() -> StatsSnapshot? {
        guard let file, let data = try? Data(contentsOf: file) else { return nil }
        return try? JSONDecoder().decode(StatsSnapshot.self, from: data)
    }

    static func publish(_ snapshot: StatsSnapshot?) {
        guard let file, snapshot != read() else { return }
        do {
            if let snapshot {
                try JSONEncoder().encode(snapshot).write(to: file, options: .atomic)
            } else {
                try FileManager.default.removeItem(at: file)
            }
            WidgetCenter.shared.reloadTimelines(ofKind: kind)
        } catch {
            print("Couldn't update the Habitrue widget snapshot.")
        }
    }
}
