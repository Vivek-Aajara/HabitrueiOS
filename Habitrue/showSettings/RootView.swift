import SwiftUI

enum AppRoute {
    case splash
    case login
    case signUp
    case home
}

struct RootView: View {
    @State private var route: AppRoute = .splash
    @StateObject private var authViewModel = AuthViewModel()
    @ObservedObject private var authService = AuthService.shared
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled = false

    var body: some View {
        ZStack {
            switch route {
            case .splash:
                SplashView { route = authService.isSignedIn ? .home : .login }
                    .transition(.opacity)
            case .login:
                LoginView(
                    viewModel: authViewModel,
                    onLoginSuccess: { route = .home },
                    onSignUpTapped: { route = .signUp }
                )
                .transition(.opacity)
            case .signUp:
                SignUpView(
                    viewModel: authViewModel,
                    onRegisterSuccess: { route = .home },
                    onLoginTapped: { route = .login }
                )
                .transition(.opacity)
            case .home:
                MainTabView(onLogout: logout)
                    .transition(.opacity)
            }
        }
        .preferredColorScheme(isDarkModeEnabled ? .dark : .light)
        .tint(AppTheme.accent)
        .animation(.easeInOut(duration: 0.25), value: isDarkModeEnabled)
        .onChange(of: authService.isSignedIn) { _, signedIn in
            if !signedIn && route == .home { route = .login }
        }
    }

    private func logout() {
        Task {
            await SyncService.shared.endSession()
            route = .login
        }
    }
}

#Preview {
    RootView()
}
