import SwiftUI

// Ex. Approach: the screen is keyed with .id(tab), so SwiftUI treats each tab as a new view
// and plays the transition (fade + soft blur + slight scale) when the tab changes.
struct MainTabView: View {
    @StateObject private var viewModel: HomeViewModel
    @State private var tab: AppTab = .habits
    @Binding var pendingStats: Bool
    @Environment(\.scenePhase) private var scenePhase
    var onLogout: () -> Void = {}

    init(pendingStats: Binding<Bool>, isDemo: Bool = false, onLogout: @escaping () -> Void = {}) {
        _pendingStats = pendingStats
        _viewModel = StateObject(wrappedValue: HomeViewModel(isDemo: isDemo))
        self.onLogout = onLogout
    }

    private var selection: Binding<AppTab> {
        Binding(get: { tab }, set: { select($0) })
    }

    private func select(_ new: AppTab) {
        guard new != tab else { return }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.88)) { tab = new }
    }

    var body: some View {
        ZStack {
            screen
                .id(tab)
                .transition(.opacity
                    .combined(with: .scale(scale: 0.96))
                    .combined(with: .modifier(active: BlurFade(radius: 14), identity: BlurFade(radius: 0))))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.appBackground)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HabitTabBar(selected: selection) { viewModel.isPresentingNewHabit = true }
        }
        .onChange(of: pendingStats, initial: true) { _, requested in
            guard requested else { return }
            viewModel.isPresentingNewHabit = false
            viewModel.displayedMonth = Date()
            viewModel.loadHabits()
            select(.stats)
            pendingStats = false
        }
        .onChange(of: viewModel.todayHabits.compactMap(\.locationAnchor), initial: true) { _, places in
            guard viewModel.demo == nil else { return }
            ArrivalReminders.shared.update(places)
        }
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            if viewModel.demo != nil {
                viewModel.loadHabits()
                return
            }
            guard let uid = AuthService.shared.uid else { return }
            ArrivalReminders.shared.update(viewModel.todayHabits.compactMap(\.locationAnchor))
            await SyncService.shared.refresh()
            guard !Task.isCancelled, AuthService.shared.uid == uid else { return }
            viewModel.loadHabits()
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            viewModel.loadHabits()
        }
        .sheet(isPresented: $viewModel.isPresentingNewHabit) {
            AddHabitView(demoPlaces: viewModel.demo?.places) { habit in viewModel.addHabit(habit) }
        }
    }

    @ViewBuilder
    private var screen: some View {
        switch tab {
        case .habits:
            HomeView(
                viewModel: viewModel,
                onOpenStats: { select(.stats) },
                onOpenBadges: { select(.badges) },
                onOpenSettings: { select(.settings) }
            )
        case .stats:
            StatsView(viewModel: viewModel)
        case .badges:
            AchievementsView(insights: viewModel.insights)
        case .settings:
            if viewModel.demo != nil {
                DemoSettingsView(insights: viewModel.insights,
                                 onStats: { select(.stats) },
                                 onBadges: { select(.badges) },
                                 onExit: onLogout)
            } else {
                NavigationStack {
                    SettingsView(
                        insights: viewModel.insights,
                        showsBackButton: false,
                        onOpenStats: { select(.stats) },
                        onOpenBadges: { select(.badges) },
                        onLogout: onLogout
                    )
                }
            }
        }
    }
}

private struct BlurFade: ViewModifier {
    var radius: CGFloat
    func body(content: Content) -> some View {
        content.blur(radius: radius)
    }
}

#Preview {
    MainTabView(pendingStats: .constant(false))
}
