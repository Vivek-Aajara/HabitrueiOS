import SwiftUI
import GoogleSignIn

enum AppRoute {
    case splash
    case login
    case signUp
    case home
}

struct RootView: View {
    @State private var signingOut = false
    @State private var showLogoutError = false
    @State private var pendingStats = false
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
                MainTabView(pendingStats: $pendingStats, onLogout: logout)
                    .transition(.opacity)
            }
        }
        .disabled(signingOut)
        .alert("Couldn’t log out", isPresented: $showLogoutError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your account is still signed in. Please try again.")
        }
        .onOpenURL { url in
            if StatsSnapshot.matches(url) {
                // Keep the route through splash and any required authentication.
                pendingStats = true
            } else {
                _ = GIDSignIn.sharedInstance.handle(url)
            }
        }
        .preferredColorScheme(isDarkModeEnabled ? .dark : .light)
        .tint(AppTheme.accent)
        .animation(.easeInOut(duration: 0.25), value: isDarkModeEnabled)
        .onChange(of: authService.isSignedIn, initial: true) { _, signedIn in
            if !signedIn {
                ArrivalReminders.shared.reset()
                StatsSnapshot.publish(nil)
                if route == .home { route = .login }
            }
        }
    }

    private func logout() {
        guard !signingOut else { return }
        signingOut = true
        Task {
            defer { signingOut = false }
            do {
                try await SyncService.shared.endSession()
                route = .login
            } catch {
                showLogoutError = true
            }
        }
    }
}

#Preview {
    RootView()
}
