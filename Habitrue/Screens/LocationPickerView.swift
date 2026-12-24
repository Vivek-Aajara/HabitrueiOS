import SwiftUI
import MapKit
import UIKit

struct LocationPickerView: View {
    @StateObject private var viewModel: LocationPickerViewModel
    @StateObject private var location = LocationManager()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @FocusState private var searching: Bool
    let onSelect: (LocationAnchor) -> Void

    init(editing anchor: LocationAnchor? = nil, onSelect: @escaping (LocationAnchor) -> Void) {
        _viewModel = StateObject(wrappedValue: LocationPickerViewModel(editing: anchor))
        self.onSelect = onSelect
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    searchBar
                    if let message = viewModel.searchMessage {
                        Text(message).font(.footnote).foregroundStyle(AppTheme.textSecondary)
                    }
                    if !viewModel.results.isEmpty { results }
                    map
                    locationAction
                    if !viewModel.savedAnchors.isEmpty { savedPlaces }
                    placeDetails
                    Text("Saved on this device until logout. Nearby habits move to the top of Today.")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                .padding(AppTheme.padding)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(AppTheme.appBackground)
            .navigationTitle("Location anchor")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "Use this place",
                              isDisabled: !viewModel.canSave || location.isLocating || viewModel.isSearching) {
                    guard let anchor = viewModel.makeAnchor() else { return }
                    onSelect(anchor)
                    dismiss()
                }
                .padding(.horizontal, AppTheme.padding)
                .padding(.vertical, 10)
                .background(AppTheme.background)
            }
        }
        .tint(AppTheme.accent)
        .onChange(of: location.currentLocation) { _, fix in
            if let fix { viewModel.placePin(at: fix.coordinate) }
        }
        .onDisappear {
            viewModel.cancelSearch()
            location.stop()
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(AppTheme.textSecondary)
            TextField("Search a place or address", text: $viewModel.query)
                .focused($searching)
                .submitLabel(.search)
                .onSubmit { runSearch() }
                .onChange(of: viewModel.query) { _, _ in viewModel.cancelSearch() }
            if !viewModel.query.isEmpty {
                Button { viewModel.query = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(AppTheme.textSecondary)
                        .frame(minWidth: 30, minHeight: 44)
                }
                .accessibilityLabel("Clear search")
            }
            if viewModel.isSearching {
                ProgressView()
            } else {
                Button(action: runSearch) {
                    Image(systemName: "arrow.right.circle.fill").font(.title2)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Search places")
                .disabled(viewModel.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(.leading, 14)
        .padding(.trailing, 6)
        .frame(minHeight: 50)
        .background(AppTheme.cardLight, in: RoundedRectangle(cornerRadius: 16))
    }

    private func runSearch() {
        searching = false
        location.stop()
        viewModel.searchPlaces()
    }

    private var results: some View {
        VStack(spacing: 0) {
            ForEach(Array(viewModel.results.enumerated()), id: \.offset) { _, item in
                Button {
                    location.stop()
                    viewModel.select(item)
                } label: {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.name ?? "Select place").font(.subheadline.bold())
                            .foregroundStyle(AppTheme.textPrimary)
                        Text(item.placemark.title ?? "").font(.caption)
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .appGlassCard(cornerRadius: 18)
    }

    private var map: some View {
        ZStack {
            Map(position: $viewModel.cameraPosition, interactionModes: [.pan, .zoom]) {
                if viewModel.hasChosenPoint {
                    MapCircle(center: viewModel.center, radius: viewModel.radius)
                        .foregroundStyle(AppTheme.plum.opacity(0.16))
                        .stroke(AppTheme.plum, lineWidth: 2)
                }
            }
            .onMapCameraChange(frequency: .continuous) { context in
                guard viewModel.cameraPosition.positionedByUser else { return }
                if location.isLocating { location.stop() }
                if !viewModel.query.isEmpty { viewModel.query = "" }
                viewModel.cameraMoved(center: context.camera.centerCoordinate,
                                      distance: context.camera.distance)
            }
            Image(systemName: "mappin.circle.fill")
                .font(.system(size: 34))
                .foregroundStyle(AppTheme.plum, Color.white)
                .shadow(radius: 3, y: 2)
                .offset(y: -17)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .frame(height: 236)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(alignment: .bottom) {
            Text(viewModel.hasChosenPoint ? "Move the map to adjust" : "Search or zoom in to place the pin")
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.textPrimary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(AppTheme.cardLight, in: Capsule())
                .padding(10)
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder private var locationAction: some View {
        if location.permission == .denied || location.permission == .restricted {
            Text("Location access is off. Search or move the map to choose a place.")
                .font(.footnote).foregroundStyle(AppTheme.textSecondary)
            if location.permission == .denied {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            }
        } else {
            Button {
                searching = false
                viewModel.cancelSearch()
                location.locateOnce()
            } label: {
                Label(location.isLocating ? "Locating…" : "Use current location", systemImage: "location.fill")
                    .font(.subheadline.bold())
                    .frame(minHeight: 44)
            }
            .disabled(location.isLocating)
            if location.failed || location.reducedAccuracy {
                Text(location.failed ? "Couldn’t get your location. Retry or choose a point manually."
                     : "Location is approximate. Adjust the pin or enable Precise Location in Settings.")
                    .font(.footnote).foregroundStyle(AppTheme.textSecondary)
            }
        }
    }

    private var savedPlaces: some View {
        VStack(alignment: .leading, spacing: 8) {
            FormSectionLabel(title: "SAVED PLACES")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(viewModel.savedAnchors) { anchor in
                        Button {
                            location.stop()
                            viewModel.reuse(anchor)
                        } label: {
                            Label(anchor.name, systemImage: "mappin")
                                .font(.subheadline.weight(.medium))
                                .padding(.horizontal, 14)
                                .frame(minHeight: 44)
                                .background(AppTheme.fieldBackground, in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(AppTheme.textPrimary)
                    }
                }
            }
        }
    }

    private var placeDetails: some View {
        VStack(alignment: .leading, spacing: 12) {
            FormSectionLabel(title: "PLACE NAME")
            TextField("Name this place", text: $viewModel.name)
                .textInputAutocapitalization(.words)
                .padding(14)
                .background(AppTheme.fieldBackground, in: RoundedRectangle(cornerRadius: 12))
            HStack {
                ForEach(viewModel.quickNames, id: \.self) { quick in
                    let selected = viewModel.name == quick
                    Button {
                        viewModel.name = quick
                    } label: {
                        Text(quick)
                            .font(.subheadline.weight(.medium))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(selected ? AppTheme.onSolid : AppTheme.textPrimary)
                            .background(selected ? AppTheme.accent : AppTheme.fieldBackground, in: Capsule())
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            HStack {
                Text("Arrival radius")
                Spacer()
                Text("\(Int(viewModel.radius)) m").monospacedDigit()
            }
            .font(.subheadline.bold())
            Slider(value: $viewModel.radius, in: 50...500, step: 10)
                .accessibilityLabel("Arrival radius")
                .accessibilityValue("\(Int(viewModel.radius)) metres")
        }
        .foregroundStyle(AppTheme.textPrimary)
        .padding(14)
        .appGlassCard(cornerRadius: 18)
    }
}

#Preview {
    LocationPickerView { _ in }
}
