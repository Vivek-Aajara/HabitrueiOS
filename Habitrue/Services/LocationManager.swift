import Combine
import CoreLocation
import Foundation

enum LocationPermissionState: Equatable {
    case notDetermined, denied, restricted, whenInUse, always

    init(_ status: CLAuthorizationStatus) {
        switch status {
        case .notDetermined: self = .notDetermined
        case .denied: self = .denied
        case .restricted: self = .restricted
        case .authorizedWhenInUse: self = .whenInUse
        case .authorizedAlways: self = .always
        @unknown default: self = .notDetermined
        }
    }

    var isAuthorized: Bool { self == .whenInUse || self == .always }
}

/// Each screen owns its manager. A map lookup cannot move a pin on a different screen.
@MainActor
final class LocationManager: NSObject, ObservableObject {
    @Published private(set) var permission: LocationPermissionState
    @Published private(set) var currentLocation: CLLocation?
    @Published private(set) var isLocating = false
    @Published private(set) var failed = false
    @Published private(set) var reducedAccuracy = false

    private let manager: CLLocationManager
    private var following = false
    private var requestedFix = false

    override init() {
        let service = CLLocationManager()
        manager = service
        permission = LocationPermissionState(service.authorizationStatus)
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 15
        reducedAccuracy = manager.accuracyAuthorization == .reducedAccuracy
    }

    func requestPermission() {
        if permission == .notDetermined { manager.requestWhenInUseAuthorization() }
    }

    func locateOnce() {
        failed = false
        currentLocation = nil
        isLocating = true
        if permission == .notDetermined {
            requestPermission()
        } else if permission.isAuthorized {
            requestedFix = true
            manager.requestLocation()
        } else {
            isLocating = false
        }
    }

    func followNearby(_ enabled: Bool) {
        if !enabled || !permission.isAuthorized || reducedAccuracy {
            stop()
        } else if !following {
            failed = false
            following = true
            manager.startUpdatingLocation()
        }
    }

    func stop() {
        if following || requestedFix { manager.stopUpdatingLocation() }
        following = false
        isLocating = false
        requestedFix = false
        currentLocation = nil
        failed = false
    }

    private func authorizationChanged() {
        let next = LocationPermissionState(manager.authorizationStatus)
        if permission != next { permission = next }
        reducedAccuracy = manager.accuracyAuthorization == .reducedAccuracy
        if next.isAuthorized {
            if isLocating && !requestedFix { locateOnce() }
        } else if next != .notDetermined {
            stop()
        }
    }

    private func receive(_ location: CLLocation?) {
        guard (following || requestedFix), permission.isAuthorized else { return }
        requestedFix = false
        isLocating = false
        guard let location, location.horizontalAccuracy >= 0,
              abs(location.timestamp.timeIntervalSinceNow) < 120,
              CLLocationCoordinate2DIsValid(location.coordinate) else {
            currentLocation = nil
            failed = true
            return
        }
        failed = false
        currentLocation = location
    }
}

extension LocationManager: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in self.authorizationChanged() }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Task { @MainActor in self.receive(locations.last) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in self.receive(nil) }
    }
}
