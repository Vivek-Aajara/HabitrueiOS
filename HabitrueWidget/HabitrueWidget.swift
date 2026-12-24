import SwiftUI
import WidgetKit

struct StatsEntry: TimelineEntry {
    let date: Date
    let stats: StatsSnapshot?
}

struct StatsProvider: TimelineProvider {
    func placeholder(in context: Context) -> StatsEntry {
        StatsEntry(date: .now, stats: StatsSnapshot(day: .now, completed: 3, total: 5,
                                                   streak: 12, weeklyCompleted: 18, weeklyTotal: 25))
    }

    func getSnapshot(in context: Context, completion: @escaping (StatsEntry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : StatsEntry(date: .now, stats: StatsSnapshot.read()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StatsEntry>) -> Void) {
        let now = Date()
        let tomorrow = Calendar.current.dateInterval(of: .day, for: now)?.end
            ?? now.addingTimeInterval(86400)
        let stats = StatsSnapshot.read()
        // An explicit midnight entry prevents yesterday's totals lingering during a delayed refresh.
        completion(Timeline(entries: [
            StatsEntry(date: now, stats: stats),
            StatsEntry(date: tomorrow, stats: stats)
        ], policy: .after(tomorrow)))
    }
}

struct StatsWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var rendering
    @Environment(\.showsWidgetContainerBackground) private var hasBackground
    let entry: StatsEntry

    private var ink: Color {
        rendering == .fullColor && hasBackground ? Color(red: 0.25, green: 0.12, blue: 0.16) : .primary
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 5) {
                Image(systemName: "mountain.2.fill")
                Text("Habitrue").font(.system(.subheadline, design: .serif, weight: .bold))
                Spacer(minLength: 0)
                Image(systemName: "arrow.up.right").font(.caption.bold())
            }
            .font(.caption)
            Spacer(minLength: 1)
            if let stats = entry.stats {
                if stats.total == 0 {
                    Text("Ready to start?").font(.headline)
                    Text("Add your first habit").font(.caption)
                } else if Calendar.current.isDate(stats.day, inSameDayAs: entry.date) {
                    HStack(spacing: 16) {
                        metric(stats.completed, stats.total, title: "Today")
                        if family == .systemMedium {
                            metric(stats.weeklyCompleted, stats.weeklyTotal, title: "This week")
                        }
                    }
                    Spacer(minLength: 1)
                    Label(stats.streak == 1 ? "1 day streak" : "\(stats.streak) day streak", systemImage: "flame.fill")
                        .font(.caption.bold())
                        .privacySensitive()
                } else {
                    Text("A new day").font(.headline)
                    Text("Open to refresh stats").font(.caption)
                }
            } else {
                Text("View statistics").font(.headline)
                Text("Open Habitrue to sync").font(.caption)
            }
        }
        .foregroundStyle(ink)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(for: .widget) {
            Color(red: 1, green: 0.95, blue: 0.86)
                .overlay(alignment: .trailing) {
                    Image("alpine").resizable().scaledToFill()
                        .opacity(0.55)
                }
                .overlay {
                    LinearGradient(colors: [Color(red: 1, green: 0.95, blue: 0.86).opacity(0.96),
                                            Color(red: 1, green: 0.95, blue: 0.86).opacity(0.36)],
                                   startPoint: .leading, endPoint: .trailing)
                }
                .clipped()
        }
        .widgetURL(StatsSnapshot.statsURL)
        .accessibilityHint("Opens Habitrue statistics")
    }

    private func metric(_ count: Int, _ goal: Int, title: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.caption.weight(.medium))
            Text("\(count) / \(goal)")
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .monospacedDigit()
            ProgressView(value: Double(count), total: Double(max(goal, 1)))
                .progressViewStyle(.linear)
                .tint(ink)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .privacySensitive()
    }
}

@main
struct HabitrueWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: StatsSnapshot.kind, provider: StatsProvider()) { entry in
            StatsWidgetView(entry: entry)
        }
        .configurationDisplayName("Habit progress")
        .description("Check your streak and progress. Tap to open Statistics.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
