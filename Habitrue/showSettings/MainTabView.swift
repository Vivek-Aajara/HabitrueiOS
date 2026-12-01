import SwiftUI

// Ex. Approach: the screen is keyed with .id(tab), so SwiftUI treats each tab as a new view
// and plays the transition (fade + soft blur + slight scale) when the tab changes.
struct MainTabView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var tab: AppTab = .habits
    var onLogout: () -> Void = {}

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
        .sheet(isPresented: $viewModel.isPresentingNewHabit) {
            AddHabitView { habit in viewModel.addHabit(habit) }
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

private struct BlurFade: ViewModifier {
    var radius: CGFloat
    func body(content: Content) -> some View {
        content.blur(radius: radius)
    }
}

#Preview {
    MainTabView()
}
