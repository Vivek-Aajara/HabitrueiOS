import Foundation

extension LocationAnchorEntity {
    func toModel() -> LocationAnchor {
        LocationAnchor(
            id: id ?? UUID(),
            name: name ?? "",
            latitude: latitude,
            longitude: longitude,
            radius: radius
        )
    }

    func update(from anchor: LocationAnchor) {
        id = anchor.id
        name = anchor.name
        latitude = anchor.latitude
        longitude = anchor.longitude
        radius = anchor.radius
    }
}
