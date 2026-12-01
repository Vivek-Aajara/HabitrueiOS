import SwiftUI
import MapKit
import UIKit

// Worked example: "center pin" picking. The pin is a plain Image stacked over the Map
// in a ZStack and never moves; the map moves under it, and we read the camera center.
struct LocationPickerView: View {
    @StateObject private var viewModel: LocationPickerViewModel
    @ObservedObject private var locationManager = LocationManager.shared
    @Environment(\.dismiss) private var dismiss
    let onSelect: (LocationAnchor) -> Void

    init(editing anchor: LocationAnchor? = nil, onSelect: @escaping (LocationAnchor) -> Void) {
        _viewModel = StateObject(wrappedValue: LocationPickerViewModel(editing: anchor))
        self.onSelect = onSelect
    }

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeaderBar(title: "Pick a place") { dismiss() }

            mapSection

            controlPanel
        }
        .background(AppTheme.appBackground)
        .onAppear { viewModel.onAppear() }
        .onChange(of: locationManager.permission) { _, newValue in
            if newValue.isAuthorized { viewModel.locate() }
        }
        .onChange(of: locationManager.currentLocation) { _, newValue in
            if let newValue { viewModel.didReceive(newValue) }
        }
    }

    // MARK: - Map

    private var mapSection: some View {
        ZStack {
            Map(position: $viewModel.cameraPosition) {
                UserAnnotation()

                if viewModel.hasChosenPoint {
                    MapCircle(center: viewModel.center, radius: viewModel.radius)
                        .foregroundStyle(AppTheme.accent.opacity(0.18))
                        .stroke(AppTheme.accent, lineWidth: 2)
                }
            }
            .mapControls {
                MapUserLocationButton()
                MapCompass()
            }
            .onMapCameraChange(frequency: .continuous) { context in
                viewModel.cameraMoved(center: context.region.center, distance: context.camera.distance)
            }

            Image(systemName: "mappin")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(AppTheme.accent)
                .shadow(radius: 3)
                .offset(y: -15)
                .allowsHitTesting(false)

            if !viewModel.hasChosenPoint {
                VStack {
                    Spacer()
                    Text("Zoom in and move the map to place the pin")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppTheme.textPrimary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .appGlassControl(cornerRadius: 14, tint: AppTheme.fieldBackground, isInteractive: false)
                        .padding(.bottom, 12)
                }
                .allowsHitTesting(false)
            }
        }
        .frame(maxHeight: .infinity)
    }

    // MARK: - Controls

    private var controlPanel: some View {
        VStack(spacing: 14) {
            permissionBanner

            if !viewModel.savedAnchors.isEmpty {
                savedPlaces
            }

            AuthTextField(icon: "mappin.and.ellipse", placeholder: "Place name", text: $viewModel.name)

            HStack(spacing: 8) {
                ForEach(viewModel.quickNames, id: \.self) { quick in
                    chip(title: quick, isSelected: viewModel.name == quick) {
                        viewModel.name = quick
                    }
                }
                Spacer()
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Arrival radius · \(Int(viewModel.radius)) m")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppTheme.textSecondary)
                Slider(value: $viewModel.radius, in: 50...500, step: 10)
                    .tint(AppTheme.accent)
            }

            PrimaryButton(title: "Save place") {
                onSelect(viewModel.makeAnchor())
                dismiss()
            }
            .disabled(!viewModel.canSave)
            .opacity(viewModel.canSave ? 1 : 0.5)
        }
        .padding(AppTheme.padding)
        .background(AppTheme.appBackground)
    }

    private var savedPlaces: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(viewModel.savedAnchors) { anchor in
                    chip(title: "📍 \(anchor.name)", isSelected: false) {
                        onSelect(anchor)
                        dismiss()
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var permissionBanner: some View {
        switch locationManager.permission {
        case .notDetermined:
            banner(
                icon: "location.fill",
                text: "Allow location to jump to where you are.",
                button: "Allow"
            ) { locationManager.requestPermission() }
        case .denied, .restricted:
            banner(
                icon: "location.slash.fill",
                text: "Location is off. Move the map manually or enable it in Settings.",
                button: "Settings"
            ) { openSettings() }
        case .whenInUse, .always:
            EmptyView()
        }
    }

    // MARK: - Helpers

    private func banner(icon: String, text: String, button: String, action: @escaping () -> Void) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(AppTheme.accent)
            Text(text)
                .font(.system(size: 13))
                .foregroundStyle(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            Button(action: action) {
                Text(button)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(AppTheme.textOnAccent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .appGlassControl(cornerRadius: 12, tint: AppTheme.accent)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .appGlassCard(cornerRadius: 16)
    }

    private func chip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isSelected ? AppTheme.textOnAccent : AppTheme.textPrimary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(isSelected ? AppTheme.accent : AppTheme.fieldBackground, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

#Preview {
    LocationPickerView { _ in }
}
