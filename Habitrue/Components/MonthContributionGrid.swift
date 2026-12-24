import SwiftUI

struct MonthContributionGrid: View {
    let monthDate: Date
    let progress: [Date: Double]
    var canGoForward: Bool = false
    var onPrevious: () -> Void = {}
    var onNext: () -> Void = {}

    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selectedDay: Date?

    private let calendar = Calendar.current
    private let cellSize: CGFloat = 36
    private let gap: CGFloat = 6
    private let weekdaySymbols = ["S", "M", "T", "W", "T", "F", "S"]

    // MARK: - Data

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: monthDate)
    }

    private var monthDays: [Date] {
        guard let interval = calendar.dateInterval(of: .month, for: monthDate) else { return [] }
        var result: [Date] = []
        var cursor = interval.start
        while cursor < interval.end {
            result.append(cursor)
            cursor = calendar.date(byAdding: .day, value: 1, to: cursor) ?? interval.end
        }
        return result
    }

    // Worked example: pad the start with nils up to the first weekday, pad the end
    // to a full week, chunk by 7 -> each chunk is one column of the grid.
    private var weeks: [[Date?]] {
        guard let first = monthDays.first else { return [] }
        let leading = calendar.component(.weekday, from: first) - 1
        var cells: [Date?] = Array(repeating: nil, count: leading)
        cells.append(contentsOf: monthDays.map { Optional($0) })
        while cells.count % 7 != 0 { cells.append(nil) }
        return stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0..<$0 + 7]) }
    }

    private func ratio(_ day: Date) -> Double {
        progress[calendar.startOfDay(for: day)] ?? 0
    }

    private var activeDays: Int { monthDays.filter { ratio($0) > 0 }.count }
    private var perfectDays: Int { monthDays.filter { ratio($0) >= 1 }.count }

    private var bestRun: Int {
        var best = 0
        var current = 0
        for day in monthDays {
            if ratio(day) > 0 {
                current += 1
                best = max(best, current)
            } else {
                current = 0
            }
        }
        return best
    }

    private var activeSelection: Date? {
        guard let day = selectedDay,
              calendar.isDate(day, equalTo: monthDate, toGranularity: .month) else { return nil }
        return day
    }

    private var detailText: String {
        guard let day = activeSelection else { return "Tap a day to see its progress" }
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        let percent = Int((ratio(day) * 100).rounded())
        return "\(formatter.string(from: day))  ·  \(percent)% of habits done"
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 18) {
            header
            grid
            detailPill
            statsRow
            legend
        }
        .padding(AppTheme.padding)
        .appGlassCard()
    }

    private var header: some View {
        HStack(spacing: 12) {
            navButton(symbol: "chevron.left", enabled: true, action: onPrevious)

            Spacer()

            VStack(spacing: 2) {
                Text(monthTitle)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Habit activity")
                    .font(.system(size: 12))
                    .foregroundStyle(AppTheme.textSecondary)
            }

            Spacer()

            navButton(symbol: "chevron.right", enabled: canGoForward, action: onNext)
        }
    }

    private func navButton(symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(AppTheme.textPrimary)
                .frame(width: 34, height: 34)
                .appGlassCircle(tint: AppTheme.fieldBackground, isInteractive: false)
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.35)
    }

    private var grid: some View {
        HStack(alignment: .top, spacing: gap) {
            VStack(spacing: gap) {
                ForEach(0..<7, id: \.self) { row in
                    Text(weekdaySymbols[row])
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(AppTheme.textSecondary)
                        .frame(width: 14, height: cellSize)
                }
            }

            ForEach(Array(weeks.enumerated()), id: \.offset) { _, week in
                VStack(spacing: gap) {
                    ForEach(0..<7, id: \.self) { row in
                        cell(for: week[row])
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .id(monthDate)
        .transition(.opacity)
        .animation(.easeInOut(duration: 0.25), value: monthDate)
    }

    // MARK: - Cell

    @ViewBuilder
    private func cell(for day: Date?) -> some View {
        if let day {
            let value = ratio(day)
            let isToday = calendar.isDateInToday(day)
            let isFuture = calendar.startOfDay(for: day) > calendar.startOfDay(for: Date())
            let colors = palette(for: value, isFuture: isFuture)
            let isSelected = activeSelection.map { calendar.isDate($0, inSameDayAs: day) } ?? false

            let tile = ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(colors.tile)

                Text("\(calendar.component(.day, from: day))")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(colors.ink)
            }
            .frame(width: cellSize, height: cellSize)
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(isSelected || isToday ? colors.ink : .clear,
                                  style: StrokeStyle(lineWidth: isSelected ? 2.5 : 1.5,
                                                     dash: isToday && !isSelected ? [3, 3] : []))
            )
            .scaleEffect(isSelected ? 1.1 : 1)

            // A static date avoids the system's disabled-button dimming.
            if isFuture {
                tile.accessibilityLabel(day.formatted(date: .complete, time: .omitted))
                    .accessibilityValue("Upcoming")
            } else {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedDay = isSelected ? nil : day
                    }
                } label: {
                    tile
                }
                .buttonStyle(.plain)
                .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
                .accessibilityValue("\(Int((value * 100).rounded())) percent complete")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        } else {
            Color.clear.frame(width: cellSize, height: cellSize)
        }
    }

    // Keep each tile opaque so the glass underneath cannot change its contrast.
    private func palette(for value: Double, isFuture: Bool) -> (tile: Color, ink: Color) {
        let dark = scheme == .dark
        if isFuture {
            return dark ? (Color(hex: "302F27"), Color(hex: "B4AA99"))
                        : (Color(hex: "FAF6F0"), Color(hex: "72695F"))
        }
        switch value {
        case ...0:
            return dark ? (Color(hex: "403E34"), Color(hex: "F7EDDB"))
                        : (Color(hex: "EEE3D6"), AppTheme.velvet)
        case ..<0.34:
            return dark ? (Color(hex: "635139"), Color(hex: "FFFAEF"))
                        : (Color(hex: "E6C9C4"), AppTheme.carbon)
        case ..<0.67:
            return dark ? (Color(hex: "B18D62"), AppTheme.carbon)
                        : (Color(hex: "C28F94"), AppTheme.carbon)
        case ..<1:
            return dark ? (Color(hex: "D9AF7E"), AppTheme.carbon)
                        : (Color(hex: "814658"), Color.white)
        default:
            return dark ? (AppTheme.almond, AppTheme.carbon)
                        : (AppTheme.plum, Color.white)
        }
    }

    // MARK: - Footer

    private var detailPill: some View {
        Text(detailText)
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .foregroundStyle(AppTheme.textSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(AppTheme.fieldBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var statsRow: some View {
        let layout = typeSize >= .xxLarge
            ? AnyLayout(VStackLayout(spacing: 8))
            : AnyLayout(HStackLayout(spacing: 9))
        return layout {
            statTile(value: activeDays, label: "Active days", symbol: "calendar")
            statTile(value: perfectDays, label: "Perfect days", symbol: "star.fill")
            statTile(value: bestRun, label: "Best run", symbol: "flame.fill")
        }
    }

    private func statTile(value: Int, label: String, symbol: String) -> some View {
        let layout = typeSize >= .xxLarge
            ? AnyLayout(HStackLayout(spacing: 12))
            : AnyLayout(VStackLayout(spacing: 6))
        let tile = RoundedRectangle(cornerRadius: 18, style: .continuous)
        return layout {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.accent)
                .frame(width: 32, height: 32)
                .background(AppTheme.accent.opacity(0.12), in: Circle())
                .accessibilityHidden(true)
            Text("\(value)")
                .font(.system(.title2, design: .rounded, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(AppTheme.textPrimary)
                .contentTransition(.numericText())
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(typeSize >= .xxLarge ? nil : 1)
                .minimumScaleFactor(0.8)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity)
        .background(AppTheme.fieldBackground, in: tile)
        .overlay(tile.strokeBorder(AppTheme.divider, lineWidth: 0.6))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(String(value))
    }

    private var legend: some View {
        HStack(spacing: 5) {
            Text("Less")
                .font(.system(size: 11))
                .foregroundStyle(AppTheme.textSecondary)
            ForEach([0.0, 0.2, 0.5, 0.8, 1.0], id: \.self) { value in
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(palette(for: value, isFuture: false).tile)
                    .frame(width: 13, height: 13)
            }
            Text("More")
                .font(.system(size: 11))
                .foregroundStyle(AppTheme.textSecondary)
        }
    }
}

#Preview {
    let today = Calendar.current.startOfDay(for: Date())
    let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today) ?? today
    MonthContributionGrid(
        monthDate: Date(),
        progress: [today: 1.0, yesterday: 0.5],
        canGoForward: false
    )
    .padding()
}
