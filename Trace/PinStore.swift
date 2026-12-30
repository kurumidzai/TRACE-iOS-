import Foundation
import Combine
import CoreLocation

struct SavedPin: Identifiable, Codable {
    var id: UUID
    var latitude: Double
    var longitude: Double
    var createdAt: Date
    var title: String

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

@MainActor
final class PinStore: ObservableObject {
    @Published private(set) var pins: [SavedPin] = []
    private let key = "trace.saved-pins.v1"

    init() { load() }

    func add(_ coordinate: CLLocationCoordinate2D) {
        let pin = SavedPin(
            id: UUID(),
            latitude: coordinate.latitude,
            longitude: coordinate.longitude,
            createdAt: Date(),
            title: "Repère \(pins.count + 1)"
        )
        pins.insert(pin, at: 0)
        save()
    }

    func delete(_ pin: SavedPin) {
        pins.removeAll { $0.id == pin.id }
        save()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([SavedPin].self, from: data) else { return }
        pins = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(pins) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
