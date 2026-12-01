import SwiftUI

// Seven circles, Sunday to Saturday. A circle fills with a check once any habit was done that day.
struct WeekStripCard: View {
    let days: [WeekDay]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(days) { day in
                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .stroke(day.isToday ? AppTheme.accent : AppTheme.divider, lineWidth: day.isToday ? 2 : 1.5)
                            .frame(width: 34, height: 34)
                        if day.isCompleted {
                            Circle()
                                .fill(LinearGradient(colors: [AppTheme.accent, AppTheme.accentSecondary],
                                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 34, height: 34)
                            Image(systemName: "checkmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                    Text(day.label)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(day.isToday ? AppTheme.textPrimary : AppTheme.textSecondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 8)
        .appGlassCard(cornerRadius: 20)
    }
}

#Preview {
    WeekStripCard(days: ["SUN","MON","TUE","WED","THU","FRI","SAT"].enumerated().map {
        WeekDay(id: $0.offset, label: $0.element, isCompleted: $0.offset < 3, isToday: $0.offset == 3)
    })
    .padding()
}
