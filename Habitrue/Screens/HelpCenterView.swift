import SwiftUI

struct HelpCenterView: View {
    @Environment(\.dismiss) private var dismiss

    private let faqs: [(q: String, a: String)] = [
        ("How do location anchors work?", "In New Habit, tap Add location anchor. Search for a place, move the map or use your current location. Name the place, set a radius, tap Use this place, then save your habit."),
        ("When will I see a nearby habit?", "With Precise Location enabled, Today shows unfinished habits near you first. A check-in is always your choice. In Settings, turn on Arrival reminders for an optional alert when you enter a saved area."),
        ("Why didn’t I get an alert?", "Check location and notification permissions. Enable Precise Location and try a larger radius. iOS decides when to deliver alerts after you cross the boundary. Up to 20 distinct places can have reminders."),
        ("Can I change a saved place?", "Open the three-dot menu on a habit in Today to add, edit or remove its anchor. Changing a shared place only affects that habit."),
        ("Where are places stored?", "Your habits and progress sync to your account. Saved places stay on this device and are cleared when you log out. Place searches use Apple Maps.")
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeaderBar(title: "Help Center") { dismiss() }

            ScrollView {
                VStack(spacing: 16) {
                    SettingsSection(title: "FAQ") {
                        VStack(spacing: 0) {
                            ForEach(faqs.indices, id: \.self) { index in
                                DisclosureGroup(faqs[index].q) {
                                    Text(faqs[index].a)
                                        .font(.system(size: 14))
                                        .foregroundStyle(AppTheme.textSecondary)
                                        .padding(.top, 6)
                                }
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(AppTheme.textPrimary)
                                .padding(16)

                                if index < faqs.count - 1 {
                                    Divider().padding(.leading, 16)
                                }
                            }
                        }
                    }

                    SettingsSection(title: "CONTACT") {
                        SettingsRow(title: "Email Support", action: {})
                    }
                }
                .padding(AppTheme.padding)
            }
        }
        .background(AppTheme.appBackground)
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    HelpCenterView()
}
