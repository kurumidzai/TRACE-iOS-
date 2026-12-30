import Foundation
import Combine
import CoreLocation

@MainActor
final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var currentCoordinate: CLLocationCoordinate2D?
    @Published var errorMessage: String?
    @Published var isRequesting = false

    private let manager = CLLocationManager()
    private var completion: ((CLLocationCoordinate2D?) -> Void)?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }

    func captureOnce(_ completion: @escaping (CLLocationCoordinate2D?) -> Void) {
        self.completion = completion
        errorMessage = nil
        isRequesting = true

        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
        case .denied, .restricted:
            finish(nil, message: "Autorise la localisation dans Réglages pour poser un repère.")
        @unknown default:
            finish(nil, message: "Autorisation de localisation indisponible.")
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard isRequesting else { return }
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
        case .denied, .restricted:
            finish(nil, message: "Autorise la localisation dans Réglages pour poser un repère.")
        default: break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        finish(locations.last?.coordinate, message: nil)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        finish(nil, message: "Position introuvable. Réessaie dans un instant.")
    }

    private func finish(_ coordinate: CLLocationCoordinate2D?, message: String?) {
        currentCoordinate = coordinate
        errorMessage = message
        isRequesting = false
        let callback = completion
        completion = nil
        callback?(coordinate)
    }
}
