import Combine
import MapKit
import SwiftUI

@MainActor
final class LocationPickerViewModel: ObservableObject {
    @Published var cameraPosition: MapCameraPosition
    @Published var center: CLLocationCoordinate2D
    @Published var name: String
    @Published var radius: Double
    @Published var hasChosenPoint = false
    @Published var query = ""
    @Published var results: [MKMapItem] = []
    @Published var isSearching = false
    @Published var searchMessage: String?

    let savedAnchors: [LocationAnchor]
    let quickNames = ["Home", "Gym", "Office"]
    private var source: LocationAnchor?
    private var search: MKLocalSearch?

    init(editing anchor: LocationAnchor?, repository: LocationAnchorRepository? = nil) {
        let repo = repository ?? LocationAnchorRepository()
        savedAnchors = repo.fetchAll()
        source = anchor
        name = anchor?.name ?? ""
        radius = anchor?.radius ?? 150
        if let anchor {
            center = anchor.coordinate
            cameraPosition = Self.region(around: anchor.coordinate)
            hasChosenPoint = true
        } else {
            center = CLLocationCoordinate2D(latitude: 20, longitude: 0)
            cameraPosition = .region(MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 20, longitude: 0),
                span: MKCoordinateSpan(latitudeDelta: 120, longitudeDelta: 120)
            ))
        }
    }

    var canSave: Bool {
        hasChosenPoint && !trimmedName.isEmpty && query.isEmpty && CLLocationCoordinate2DIsValid(center)
            && (50...500).contains(radius)
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func cancelSearch() {
        search?.cancel()
        search = nil
        isSearching = false
        results = []
        searchMessage = nil
    }

    func searchPlaces() {
        cancelSearch()
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = text
        if hasChosenPoint {
            request.region = MKCoordinateRegion(center: center, latitudinalMeters: 10_000,
                                                longitudinalMeters: 10_000)
        }
        let lookup = MKLocalSearch(request: request)
        search = lookup
        isSearching = true
        Task {
            let response = try? await lookup.start()
            guard search === lookup else { return }
            search = nil
            isSearching = false
            results = Array((response?.mapItems ?? []).prefix(6))
            if results.isEmpty { searchMessage = "No results. Try a different name or move the pin." }
        }
    }

    func select(_ item: MKMapItem) {
        if let title = item.name { name = title }
        placePin(at: item.placemark.coordinate)
    }

    func reuse(_ anchor: LocationAnchor) {
        source = anchor
        name = anchor.name
        radius = anchor.radius
        placePin(at: anchor.coordinate)
    }

    func placePin(at coordinate: CLLocationCoordinate2D) {
        cancelSearch()
        query = ""
        center = coordinate
        hasChosenPoint = true
        cameraPosition = Self.region(around: coordinate)
    }

    func cameraMoved(center: CLLocationCoordinate2D, distance: CLLocationDistance) {
        guard cameraPosition.positionedByUser else { return }
        self.center = center
        hasChosenPoint = distance < 20_000
    }

    func makeAnchor() -> LocationAnchor? {
        guard canSave else { return nil }
        // Reusing a saved place is safe. Changes create a separate place for this habit.
        if let source, source.name == trimmedName, source.radius == radius,
           abs(source.latitude - center.latitude) < 0.000001,
           abs(source.longitude - center.longitude) < 0.000001 { return source }
        return LocationAnchor(name: trimmedName, latitude: center.latitude,
                              longitude: center.longitude, radius: radius)
    }

    private static func region(around coordinate: CLLocationCoordinate2D) -> MapCameraPosition {
        .region(MKCoordinateRegion(center: coordinate, latitudinalMeters: 1_450, longitudinalMeters: 1_450))
    }
}
