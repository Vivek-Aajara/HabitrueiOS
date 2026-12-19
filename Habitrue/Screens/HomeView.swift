import SwiftUI
import UIKit

struct HomeView: View {
    @ObservedObject var viewModel: HomeViewModel
    @ObservedObject private var profile = UserProfileStore.shared
    @State private var isProfilePresented = false
    @State private var habitPendingDelete: Habit?

    var onOpenStats: () -> Void = {}
    var onOpenBadges: () -> Void = {}
    var onOpenSettings: () -> Void = {}

    private var insights: Insights { viewModel.insights }

    var body: some View {
        ScrollView {
            AppGlassEffectContainer(spacing: AppTheme.spacing) {
                VStack(spacing: 11) {
                    HomeHeaderView(title: "Today", dateText: viewModel.todayText, avatarEmoji: profile.avatarEmoji) {
                        isProfilePresented = true
                    }

                    StreakBanner(days: insights.bestStreak, status: streakStatus, onStats: onOpenStats)

                    WeekStripCard(days: insights.weekDays)

                    sectionHeader

                    if viewModel.todayHabits.isEmpty {
                        EmptyHabitsView()
                    } else {
                        ForEach(viewModel.todayHabits) { habit in
                            TodayHabitCard(
                                habit: habit,
                                onMarkDone: { viewModel.toggleDone(habit) },
                                onDelete: { habitPendingDelete = habit }
                            )
                        }
                    }
                }
                .padding(.horizontal, AppTheme.padding)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
        }
        .background(AppTheme.appBackground)
        .task { await syncAndReload() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            Task { await syncAndReload() }
        }
        .sheet(isPresented: $isProfilePresented) {
            ProfileView(profile: profile, insights: insights, onOpenSettings: onOpenSettings)
        }
        .confirmationDialog(
            "Delete this habit?",
            isPresented: Binding(get: { habitPendingDelete != nil }, set: { if !$0 { habitPendingDelete = nil } }),
            presenting: habitPendingDelete
        ) { habit in
            Button("Delete", role: .destructive) {
                viewModel.deleteHabit(habit)
                habitPendingDelete = nil
            }
            Button("Cancel", role: .cancel) {}
        } message: { habit in
            Text("\"\(habit.title)\" and its streak history will be removed.")
        }
    }

    // Pulls from the cloud (throttled to once a minute inside SyncService), then reloads local data.
    // Reloading on every foreground also resets "done" at midnight.
    private func syncAndReload() async {
        await SyncService.shared.refresh()
        viewModel.loadHabits()
    }

    private var streakStatus: String {
        if viewModel.todayHabits.isEmpty { return "Create a habit to start" }
        return insights.remainingToday == 0 ? "All habits completed!" : "\(insights.remainingToday) left today"
    }

    private var sectionHeader: some View {
        HStack {
            Text("MY HABITS")
                .font(.system(size: 13, weight: .bold))
                .tracking(1)
                .foregroundStyle(AppTheme.textSecondary)
            Spacer()
            Text("\(insights.todayPercent)% COMPLETE")
                .font(.system(size: 13, weight: .bold))
                .tracking(0.5)
                .foregroundStyle(AppTheme.accentSecondary)
        }
        .padding(.top, 4)
    }
}

private struct EmptyHabitsView: View {
    var body: some View {
        VStack(spacing: 10) {
            Text("🌱").font(.system(size: 44))
            Text("No habits created yet")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(AppTheme.textPrimary)
            Text("Tap the + button below to create your first habit.")
                .font(.system(size: 14))
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(28)
        .appGlassCard()
    }
}

#Preview {
    HomeView(viewModel: HomeViewModel())
}
