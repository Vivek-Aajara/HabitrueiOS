import CoreLocation

// Permission state machine: notDetermined -> (denied | restricted | whenInUse | always)
enum LocationPermissionState: Equatable {
    case notDetermined, denied, restricted, whenInUse, always

    init(_ status: CLAuthorizationStatus) {
        switch status {
        case .notDetermined: self = .notDetermined
        case .restricted: self = .restricted
        case .denied: self = .denied
        case .authorizedWhenInUse: self = .whenInUse
        case .authorizedAlways: self = .always
        @unknown default: self = .notDetermined
        }
    }

    var isAuthorized: Bool { self == .whenInUse || self == .always }
}

@MainActor
final class LocationManager: NSObject, ObservableObject {
    static let shared = LocationManager()

    @Published private(set) var permission: LocationPermissionState = .notDetermined
    @Published private(set) var currentLocation: CLLocation?

    private let manager = CLLocationManager()

    private override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        permission = LocationPermissionState(manager.authorizationStatus)
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func requestLocation() {
        guard permission.isAuthorized else { return }
        manager.requestLocation()
    }
}

extension LocationManager: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.permission = LocationPermissionState(status)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latest = locations.last else { return }
        Task { @MainActor in
            self.currentLocation = latest
        }
    }

    // Required when using requestLocation(), otherwise a failed request throws.
    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
}
