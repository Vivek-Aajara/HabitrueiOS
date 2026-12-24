import Foundation

/// One row per local day, newest first. Each letter represents one completed habit.
enum DemoHistory {
    enum Activity: Character, CaseIterable {
        case read = "R", walk = "W", water = "H", workout = "G", code = "C", journal = "J"
    }

    struct Day {
        let date: Date
        let completed: Set<Activity>
    }

    static func days(endingOn date: Date, calendar: Calendar = .current) -> [Day] {
        let rows = [
            "WHC", "RWHCJ", "RWHGCJ", "RWHJ", "RHC", "RWHGCJ", "RWHC",
            "RWHCJ", "RHCJ", "RWHGC", "RW", "RWHGCJ", "RHC", "RWHCJ",
            "RHGJ", "RWHC", "RH", "RWHGCJ", "RCJ", "RWHJ", "RWHGC",
            "WHC", "RWHJ", "WGC", "RWHGCJ", "WHC", "RHJ", "",
            "WCJ", "RWHGCJ", "RH", "RWHC", "RHG", "RWHCJ", "WH",
            "RHC", "WGCJ", "RWHC", "RJ", "WH", "RWHGCJ", "WHCJ",
            "RHC", "", "WHG", "RJ", "RWHCJ", "WGC", "RH",
            "RWH", "HC", "WJ", "RHCJ", "WHG", "WC", "RWHJ",
            "WH", "RHC", "WJ", "RH"
        ]
        let today = calendar.startOfDay(for: date)
        return rows.enumerated().compactMap { offset, row in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            return Day(date: calendar.startOfDay(for: day),
                       completed: Set(row.compactMap { Activity(rawValue: $0) }))
        }
    }

    static func streak(_ activity: Activity, in days: [Day]) -> Int {
        let start = days.first?.completed.contains(activity) == true ? 0 : 1
        return days.dropFirst(start).prefix { $0.completed.contains(activity) }.count
    }
}
