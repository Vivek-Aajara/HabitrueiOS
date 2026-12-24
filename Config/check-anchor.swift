// Appended to LocationAnchor.swift by check-mac.sh. Uses simulated fixes only.
let anchor = LocationAnchor(name: "Gym", latitude: 23.0, longitude: 72.5, radius: 150)
func testFix(_ latitude: Double, accuracy: Double = 10) -> CLLocation {
    CLLocation(coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: 72.5),
               altitude: 0, horizontalAccuracy: accuracy, verticalAccuracy: 5, timestamp: Date())
}
precondition(!anchor.contains(nil))
precondition(anchor.contains(testFix(23.0)))
precondition(anchor.contains(testFix(23.001)))
precondition(!anchor.contains(testFix(23.002)))
precondition(!anchor.contains(testFix(23.0, accuracy: 350)))
precondition(!anchor.contains(testFix(23.0, accuracy: -1)))
var wider = anchor
wider.radius = 500
precondition(wider.contains(testFix(23.002)))
print("Anchor distance and accuracy checks passed.")
