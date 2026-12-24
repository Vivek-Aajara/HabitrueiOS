import SwiftUI

struct StatsView: View {
    @ObservedObject var viewModel: HomeViewModel

    private var insights: Insights { viewModel.insights }

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeaderBar(title: "Statistics")
            ScrollView {
                AppGlassEffectContainer(spacing: 20) {
                    VStack(spacing: 20) {
                        weeklyCard
                        activityCard
                        topHabitsCard
                        MonthContributionGrid(
                            monthDate: viewModel.displayedMonth,
                            progress: viewModel.monthProgress,
                            canGoForward: viewModel.canGoToNextMonth,
                            onPrevious: { viewModel.changeMonth(by: -1) },
                            onNext: { viewModel.changeMonth(by: 1) }
                        )
                        motivationCard
                    }
                    .padding(.horizontal, AppTheme.padding)
                    .padding(.bottom, 24)
                }
            }
        }
        .background(AppTheme.appBackground)
    }

    // MARK: - Cards

    private var weeklyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionKicker(title: "WEEKLY COMPLETION")
            VStack(spacing: 14) {
                ProgressRing(
                    progress: insights.weeklyRatio,
                    centerText: "\(Int((insights.weeklyRatio * 100).rounded()))%",
                    caption: "WEEKLY"
                )
                .frame(width: 150, height: 150)
                Text("\(insights.weeklyCompleted) of \(insights.weeklyTotal) check-ins this week")
                    .font(.system(size: 14))
                    .foregroundStyle(AppTheme.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(20)
            .appGlassCard(cornerRadius: 22)
        }
    }

    private var activityCard: some View {
        let days = insights.lastSevenDays
        let maxCount = max(days.map(\.count).max() ?? 0, 1)
        let barHeight: CGFloat = 110

        return VStack(alignment: .leading, spacing: 12) {
            SectionKicker(title: "DAILY ACTIVITY — LAST 7 DAYS")
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(days) { day in
                    VStack(spacing: 6) {
                        Text("\(day.count)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(AppTheme.textSecondary)
                        ZStack(alignment: .bottom) {
                            Capsule().fill(AppTheme.fieldBackground.opacity(0.5))
                            Capsule()
                                .fill(LinearGradient(colors: [AppTheme.accent, AppTheme.accentSecondary],
                                                     startPoint: .top, endPoint: .bottom))
                                .frame(height: day.count == 0 ? 6 : barHeight * CGFloat(day.count) / CGFloat(maxCount))
                        }
                        .frame(width: 22, height: barHeight)
                        Text(day.label)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(16)
            .appGlassCard(cornerRadius: 22)
            .animation(.easeOut(duration: 0.5), value: days.map(\.count))
        }
    }

    private var topHabitsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionKicker(title: "TOP HABITS BY STREAK")
            VStack(spacing: 0) {
                if insights.topHabits.isEmpty {
                    Text("No streaks yet. Complete a habit today.")
                        .font(.system(size: 14))
                        .foregroundStyle(AppTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                } else {
                    ForEach(Array(insights.topHabits.enumerated()), id: \.element.id) { index, habit in
                        HStack(spacing: 12) {
                            Text(habit.emoji).font(.system(size: 22))
                            Text(habit.title)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(AppTheme.textPrimary)
                                .lineLimit(1)
                            Spacer()
                            Text("🔥 \(habit.streak)")
                                .font(.system(size: 14, weight: .bold))
                                .monospacedDigit()
                                .foregroundStyle(AppTheme.textPrimary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        if index < insights.topHabits.count - 1 {
                            Divider().padding(.leading, 16)
                        }
                    }
                }
            }
            .appGlassCard(cornerRadius: 22)
        }
    }

    private var motivationCard: some View {
        Text("✨ Every small step matters.\nStart today!")
            .font(.system(size: 17, weight: .bold))
            .multilineTextAlignment(.center)
            .foregroundStyle(AppTheme.onStreak)
            .frame(maxWidth: .infinity)
            .padding(22)
            .appGlassCard(cornerRadius: 22, tint: AppTheme.plum)
    }
}

#Preview {
    StatsView(viewModel: HomeViewModel())
}
