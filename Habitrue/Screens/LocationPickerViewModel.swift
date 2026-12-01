import MapKit
import SwiftUI

@MainActor
final class LocationPickerViewModel: ObservableObject {
    @Published var cameraPosition: MapCameraPosition
    @Published var center: CLLocationCoordinate2D
    @Published var name: String
    @Published var radius: Double
    @Published var savedAnchors: [LocationAnchor] = []
    @Published var hasChosenPoint = false
    @Published var isLocating = false

    let quickNames = ["Home", "Gym", "Office"]

    private let editingID: UUID?
    private let locationManager = LocationManager.shared
    private var didAutoLocate = false

    private static let fallbackCenter = CLLocationCoordinate2D(latitude: 20, longitude: 0)

    init(editing anchor: LocationAnchor?, repository: LocationAnchorRepository? = nil) {
        let repo = repository ?? LocationAnchorRepository()
        editingID = anchor?.id
        name = anchor?.name ?? ""
        radius = anchor?.radius ?? 150

        if let anchor {
            center = anchor.coordinate
            cameraPosition = Self.region(around: anchor.coordinate)
            hasChosenPoint = true
        } else {
            center = Self.fallbackCenter
            cameraPosition = .region(MKCoordinateRegion(
                center: Self.fallbackCenter,
                span: MKCoordinateSpan(latitudeDelta: 120, longitudeDelta: 120)
            ))
        }
        savedAnchors = repo.fetchAll()
    }

    var canSave: Bool {
        hasChosenPoint && !trimmedName.isEmpty
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func onAppear() {
        guard !didAutoLocate, editingID == nil else { return }
        didAutoLocate = true
        locate()
    }

    func locate() {
        guard locationManager.permission.isAuthorized else { return }
        isLocating = true
        locationManager.requestLocation()
    }

    func didReceive(_ location: CLLocation) {
        guard isLocating else { return }
        isLocating = false
        center = location.coordinate
        hasChosenPoint = true
        cameraPosition = Self.region(around: location.coordinate)
    }

    // Called while the map moves. Zoomed in under 20 km counts as "the user is placing a pin".
    func cameraMoved(center: CLLocationCoordinate2D, distance: CLLocationDistance) {
        self.center = center
        if distance < 20_000 { hasChosenPoint = true }
    }

    func makeAnchor() -> LocationAnchor {
        LocationAnchor(
            id: editingID ?? UUID(),
            name: trimmedName,
            latitude: center.latitude,
            longitude: center.longitude,
            radius: radius
        )
    }

    private static func region(around coordinate: CLLocationCoordinate2D) -> MapCameraPosition {
        .region(MKCoordinateRegion(center: coordinate, latitudinalMeters: 800, longitudinalMeters: 800))
    }
}
