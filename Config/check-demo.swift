// Run after DemoHistory.swift via Config/check-mac.sh.
var demoCalendar = Calendar(identifier: .gregorian)
demoCalendar.timeZone = TimeZone(identifier: "America/Los_Angeles")!
for components in [DateComponents(year: 2026, month: 1, day: 1),
                   DateComponents(year: 2026, month: 3, day: 15),
                   DateComponents(year: 2026, month: 12, day: 22)] {
    let today = demoCalendar.date(from: components)!
    let history = DemoHistory.days(endingOn: today, calendar: demoCalendar)
    precondition(history.count == 60 && history[0].date == today)
    precondition(Set(history.map(\.date)).count == history.count)
    for (offset, day) in history.enumerated() {
        precondition(demoCalendar.dateComponents([.day], from: day.date, to: today).day == offset)
    }
    precondition(history.reduce(0) { $0 + $1.completed.count } == 208)
    precondition(history[0].completed == Set([DemoHistory.Activity.walk, .water, .code]))
    precondition(DemoHistory.streak(.read, in: history) == 20)
    precondition(DemoHistory.streak(.workout, in: history) == 0)
    var afterCheckIn = history
    afterCheckIn[0] = DemoHistory.Day(date: today, completed: history[0].completed.union([.read]))
    precondition(DemoHistory.streak(.read, in: afterCheckIn) == 21)
}
print("Demo history, calendar continuity and badge threshold checks passed.")
