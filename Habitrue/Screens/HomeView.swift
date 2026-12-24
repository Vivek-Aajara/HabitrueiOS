import SwiftUI
import UIKit

struct HomeView: View {
    @ObservedObject var viewModel: HomeViewModel
    private var avatar: String {
        viewModel.demo == nil ? UserProfileStore.shared.avatarEmoji : DemoStore.avatar
    }
    @StateObject private var location = LocationManager()
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @State private var editingPlace: Habit?
    @State private var isProfilePresented = false
    @State private var habitPendingDelete: Habit?

    var onOpenStats: () -> Void = {}
    var onOpenBadges: () -> Void = {}
    var onOpenSettings: () -> Void = {}

    private var insights: Insights { viewModel.insights }

    private var hasAnchors: Bool {
        viewModel.todayHabits.contains { $0.locationAnchor != nil }
    }

    private var shouldFollow: Bool {
        viewModel.demo == nil && scenePhase == .active && hasAnchors && location.permission.isAuthorized
            && !location.reducedAccuracy && editingPlace == nil && !isProfilePresented
            && !viewModel.isPresentingNewHabit
    }

    private func isNearby(_ habit: Habit) -> Bool {
        if viewModel.demo != nil {
            guard let place = viewModel.simulatedPlace else { return false }
            return habit.locationAnchor?.id == place.id
        }
        return habit.locationAnchor?.contains(location.currentLocation) == true
    }

    private var orderedHabits: [Habit] {
        let habits = viewModel.todayHabits
        guard viewModel.simulatedPlace != nil || location.currentLocation != nil else { return habits }
        var nearby: [Habit] = []
        var rest: [Habit] = []
        for habit in habits {
            if !habit.isDone && isNearby(habit) { nearby.append(habit) }
            else { rest.append(habit) }
        }
        return nearby + rest
    }

    @ViewBuilder private var locationHint: some View {
        if let demo = viewModel.demo {
            DemoPlaceMenu(places: demo.places, selection: $viewModel.simulatedPlace)
        } else if hasAnchors && (!location.permission.isAuthorized || location.reducedAccuracy) {
            Button {
                if location.permission == .notDetermined {
                    location.requestPermission()
                } else if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
            } label: {
                Label(location.reducedAccuracy && location.permission.isAuthorized
                      ? "Enable Precise Location for nearby habits"
                      : "Enable location to show nearby habits first",
                      systemImage: "location.circle")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.accent)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .buttonStyle(.plain)
        } else if hasAnchors && location.failed {
            Text("Location unavailable. You can still check in manually.")
                .font(.footnote).foregroundStyle(AppTheme.textSecondary)
        }
    }

    var body: some View {
        ScrollView {
            AppGlassEffectContainer(spacing: AppTheme.spacing) {
                VStack(spacing: 11) {
                    HomeHeaderView(title: "Today", dateText: viewModel.todayText, avatarEmoji: avatar) {
                        isProfilePresented = true
                    }

                    StreakBanner(days: insights.bestStreak, status: streakStatus, onStats: onOpenStats)

                    WeekStripCard(days: insights.weekDays)

                    sectionHeader

                    if viewModel.todayHabits.isEmpty {
                        EmptyHabitsView()
                    } else {
                        locationHint
                        ForEach(orderedHabits) { habit in
                            TodayHabitCard(
                                habit: habit,
                                nearby: isNearby(habit),
                                onEditLocation: { editingPlace = habit },
                                onRemoveLocation: { viewModel.setLocation(nil, for: habit.id) },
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
        .onChange(of: shouldFollow, initial: true) { _, enabled in
            location.followNearby(enabled)
        }
        .onDisappear { location.stop() }
        .sheet(item: $editingPlace) { habit in
            PlaceSelectionSheet(demoPlaces: viewModel.demo?.places, editing: habit.locationAnchor) { place in
                viewModel.setLocation(place, for: habit.id)
            }
        }
        .alert("Couldn’t save the place", isPresented: $viewModel.locationSaveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Reopen the habit menu and try again.")
        }
        .sheet(isPresented: $isProfilePresented) {
            ProfileView(avatarEmoji: avatar, insights: insights, onOpenSettings: onOpenSettings)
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
