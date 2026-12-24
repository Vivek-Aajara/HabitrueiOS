import CoreLocation
import Foundation

struct LocationAnchor: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var latitude: Double
    var longitude: Double
    var radius: Double = 150

    func contains(_ fix: CLLocation?) -> Bool {
        guard let fix, fix.horizontalAccuracy >= 0, fix.horizontalAccuracy <= radius,
              CLLocationCoordinate2DIsValid(coordinate) else { return false }
        return fix.distance(from: CLLocation(latitude: latitude, longitude: longitude)) <= radius
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
