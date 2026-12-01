import SwiftUI

// 28 squares (4 rows of 7), oldest first. Brighter square = more of that day's habits done.
struct ConsistencyMatrix: View {
    let days: [DayRatio]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Habit Consistency")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(AppTheme.textPrimary)
                Spacer()
                Text("Last 28 days")
                    .font(.system(size: 12))
                    .foregroundStyle(AppTheme.textSecondary)
            }

            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(days) { day in
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(color(for: day.ratio))
                        .aspectRatio(1, contentMode: .fit)
                }
            }

            HStack(spacing: 4) {
                Spacer()
                Text("Less").font(.system(size: 11)).foregroundStyle(AppTheme.textSecondary)
                ForEach([0.0, 0.3, 0.6, 0.9, 1.0], id: \.self) { value in
                    RoundedRectangle(cornerRadius: 3).fill(color(for: value)).frame(width: 12, height: 12)
                }
                Text("More").font(.system(size: 11)).foregroundStyle(AppTheme.textSecondary)
            }
        }
        .padding(16)
        .appGlassCard(cornerRadius: 20)
    }

    private func color(for ratio: Double) -> Color {
        switch ratio {
        case ..<0.01: return AppTheme.fieldBackground
        case ..<0.34: return AppTheme.accentSecondary.opacity(0.3)
        case ..<0.67: return AppTheme.accentSecondary.opacity(0.55)
        case ..<1.0: return AppTheme.accentSecondary.opacity(0.8)
        default: return AppTheme.accentSecondary
        }
    }
}

#Preview {
    ConsistencyMatrix(days: (0..<28).map { DayRatio(day: Date().addingTimeInterval(Double($0) * 86400), ratio: Double($0 % 5) / 4) })
        .padding()
}
