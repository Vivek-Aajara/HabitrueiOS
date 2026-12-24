import SwiftUI

struct DemoButton: View {
    @State private var presented = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Button { presented = true } label: {
            Label("Try demo", systemImage: "play.circle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.accent)
                .frame(minHeight: 44)
                .padding(.horizontal, 20)
                .background(AppTheme.accent.opacity(0.09), in: Capsule())
        }
        .buttonStyle(DropButtonStyle())
        .accessibilityHint("Explore sample habits without saving changes")
        .fullScreenCover(isPresented: $presented) {
            DemoView(initialScheme: scheme)
        }
    }
}

struct DemoView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var session = UUID()
    @State private var dark: Bool

    init(initialScheme: ColorScheme) {
        _dark = State(initialValue: initialScheme == .dark)
    }

    var body: some View {
        MainTabView(pendingStats: .constant(false), isDemo: true, onLogout: { dismiss() })
            .id(session)
            .safeAreaInset(edge: .top, spacing: 0) {
                HStack(spacing: 12) {
                    Label("Demo", systemImage: "play.circle.fill")
                        .font(.subheadline.bold())
                    Spacer(minLength: 4)
                    Button {
                        dark.toggle()
                    } label: {
                        Image(systemName: dark ? "sun.max" : "moon")
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(dark ? "Light mode" : "Dark mode")
                    Button("Reset") { session = UUID() }
                        .frame(minHeight: 44)
                        .accessibilityHint("Restore all sample habits and progress")
                    Button("Exit") { dismiss() }
                        .fontWeight(.bold)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .font(.subheadline)
                .foregroundStyle(AppTheme.accent)
                .padding(.horizontal, AppTheme.padding)
                .background(AppTheme.background)
            }
            .preferredColorScheme(dark ? .dark : .light)
            .tint(AppTheme.accent)
    }
}

struct DemoSettingsView: View {
    let insights: Insights
    let onStats: () -> Void
    let onBadges: () -> Void
    let onExit: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeaderBar(title: "Settings")
            ScrollView {
                VStack(spacing: 18) {
                    HStack(spacing: 12) {
                        Text(DemoStore.avatar).font(.largeTitle)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Mira Shah").font(.headline)
                            Text("Sample profile").font(.subheadline).foregroundStyle(AppTheme.textSecondary)
                        }
                        Spacer()
                        Text("Level \(insights.level)").font(.subheadline.bold()).foregroundStyle(AppTheme.accent)
                    }
                    .foregroundStyle(AppTheme.textPrimary)
                    .padding(16)
                    .appGlassCard()
                    SettingsSection(title: "PROGRESS") {
                        InfoRow(title: "Check-ins", value: "\(insights.totalCheckIns)")
                        Divider()
                        SettingsRow(title: "Statistics", action: onStats)
                        Divider()
                        SettingsRow(title: "Achievements", action: onBadges)
                    }
                    Text("Your changes stay in this demo. Reset restores the sample data. Exit returns to the app.")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    PrimaryButton(title: "Exit demo", action: onExit)
                }
                .padding(.horizontal, AppTheme.padding)
                .padding(.bottom, 20)
            }
        }
        .background(AppTheme.appBackground)
    }
}

/// Simulate an arrival without using the device's location or scheduling alerts.
struct DemoPlaceMenu: View {
    let places: [LocationAnchor]
    @Binding var selection: LocationAnchor?

    var body: some View {
        Menu {
            Button("No nearby place") { selection = nil }
            ForEach(places) { place in
                Button(place.name) { selection = place }
            }
        } label: {
            HStack {
                Label(selection.map { "At \($0.name)" } ?? "Simulate arrival", systemImage: "location.fill")
                Spacer()
                Image(systemName: "chevron.up.chevron.down")
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(AppTheme.accent)
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .background(AppTheme.fieldBackground, in: RoundedRectangle(cornerRadius: 15))
        }
    }
}

struct PlaceSelectionSheet: View {
    let demoPlaces: [LocationAnchor]?
    let editing: LocationAnchor?
    let onSelect: (LocationAnchor) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        if let demoPlaces {
            NavigationStack {
                List(demoPlaces) { place in
                    Button {
                        onSelect(place)
                        dismiss()
                    } label: {
                        HStack {
                            Label(place.name, systemImage: "mappin.and.ellipse")
                            Spacer()
                            if place.id == editing?.id { Image(systemName: "checkmark") }
                        }
                        .foregroundStyle(AppTheme.accent)
                        .frame(minHeight: 44)
                    }
                    .listRowBackground(AppTheme.cardLight)
                }
                .scrollContentBackground(.hidden)
                .background(AppTheme.appBackground)
                .navigationTitle("Sample places")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                }
            }
            .presentationDetents([.medium, .large])
        } else {
            LocationPickerView(editing: editing, onSelect: onSelect)
        }
    }
}

#Preview("Demo") {
    DemoView(initialScheme: .light)
}
