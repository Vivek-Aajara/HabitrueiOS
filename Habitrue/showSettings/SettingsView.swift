import SwiftUI

struct SettingsView: View {
    let insights: Insights
    var showsBackButton: Bool = true
    var onOpenStats: () -> Void = {}
    var onOpenBadges: () -> Void = {}
    var onLogout: () -> Void = {}

    @ObservedObject private var reminders = ArrivalReminders.shared
    @ObservedObject private var profile = UserProfileStore.shared
    @ObservedObject private var authService = AuthService.shared
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled = false
    @Environment(\.dismiss) private var dismiss
    @State private var showPersonalInfo = false
    @State private var showSecurity = false
    @State private var showHelpCenter = false
    @State private var showAbout = false

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeaderBar(title: "Settings", onBack: backAction)
            ScrollView {
                AppGlassEffectContainer(spacing: 24) {
                    VStack(spacing: 24) {
                        profileCard
                        DemoButton()

                        SettingsSection(title: "ACCOUNT") {
                            SettingsRow(title: "Personal Information") { showPersonalInfo = true }
                            Divider().padding(.leading, 16)
                            if authService.googleOnly {
                                InfoRow(title: "Sign-in method", value: "Google")
                            } else {
                                SettingsRow(title: "Security & Password") { showSecurity = true }
                            }
                            Divider().padding(.leading, 16)
                            SettingsRow(title: "Achievements & Badges", action: onOpenBadges)
                            Divider().padding(.leading, 16)
                            SettingsRow(title: "Detailed Analytics", action: onOpenStats)
                        }
                        SettingsSection(title: "PREFERENCES") {
                            Toggle("Arrival reminders", isOn: Binding(
                                get: { reminders.enabled }, set: { reminders.setEnabled($0) }
                            ))
                            .tint(AppTheme.accent)
                            .padding(16)
                            .disabled(reminders.requesting)
                            if let message = reminders.message {
                                Text(message)
                                    .font(.footnote)
                                    .foregroundStyle(AppTheme.textSecondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 16)
                                    .padding(.bottom, 12)
                            }
                            Divider().padding(.leading, 16)
                            SettingsToggleRow(title: "Night Mode", isOn: $isDarkModeEnabled)
                        }
                        SettingsSection(title: "SYSTEM & APP") {
                            InfoRow(title: "Data Storage", value: "Core Data")
                            Divider().padding(.leading, 16)
                            InfoRow(title: "Cloud Sync", value: authService.isSignedIn ? "On" : "Local only")
                        }
                        SettingsSection(title: "SUPPORT") {
                            SettingsRow(title: "Help Center") { showHelpCenter = true }
                            Divider().padding(.leading, 16)
                            SettingsRow(title: "About Habitrue") { showAbout = true }
                        }
                        PrimaryButton(title: "Log Out", action: onLogout)
                            .padding(.top, 8)
                        Text("Version 1.0.0")
                            .font(.system(size: 13))
                            .foregroundStyle(AppTheme.textSecondary)
                            .padding(.bottom, 16)
                    }
                    .padding(.horizontal, AppTheme.padding)
                }
            }
            // Lets the content scroll up past the floating tab bar so Log Out is reachable.
            .contentMargins(.bottom, 110, for: .scrollContent)
        }
        .background(AppTheme.appBackground)
        .navigationBarBackButtonHidden(true)
        .navigationDestination(isPresented: $showPersonalInfo) { PersonalInformationView(profile: .shared) }
        .navigationDestination(isPresented: $showSecurity) { SecurityPasswordView() }
        .navigationDestination(isPresented: $showHelpCenter) { HelpCenterView() }
        .navigationDestination(isPresented: $showAbout) { AboutHabitrueView() }
    }

    private var backAction: (() -> Void)? {
        if showsBackButton { return { dismiss() } }
        return nil
    }

    private var profileCard: some View {
        HStack(spacing: 14) {
            Text(String(profile.displayName.prefix(1)).uppercased())
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(AppTheme.onSolid)
                .frame(width: 48, height: 48)
                .background(LinearGradient(colors: [AppTheme.accent, AppTheme.accentSecondary],
                                           startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(profile.displayName)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(AppTheme.textPrimary)
                if !profile.email.isEmpty {
                    Text(profile.email)
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
            Spacer()
            Text("LVL \(insights.level)")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(AppTheme.accent)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(AppTheme.accent.opacity(0.16), in: Capsule())
        }
        .padding(16)
        .appGlassCard(cornerRadius: 22)
    }
}

#Preview {
    NavigationStack {
        SettingsView(insights: Insights(habits: [], stats: []))
    }
}
