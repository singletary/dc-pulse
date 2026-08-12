import Foundation
import Observation

@MainActor @Observable
final class HomeLocationStore {
    typealias HomeEncoder = (String, String, PulseItem.Coordinate) -> Data?

    private struct SavedHome: Codable {
        let name: String
        let address: String
        let coordinate: PulseItem.Coordinate
    }

    private enum Key { static let home = "dcPulse.savedHome" }
    private let defaults: UserDefaults
    private let encodeHome: HomeEncoder

    private(set) var name: String?
    private(set) var address: String?
    private(set) var coordinate: PulseItem.Coordinate?

    init(defaults: UserDefaults = .standard, encodeHome: HomeEncoder? = nil) {
        self.defaults = defaults
        self.encodeHome = encodeHome ?? Self.encode
        guard let data = defaults.data(forKey: Key.home),
              let home = try? JSONDecoder().decode(SavedHome.self, from: data) else { return }
        name = home.name
        address = home.address
        coordinate = home.coordinate
    }

    @discardableResult
    func save(name: String = "Home", address: String, coordinate: PulseItem.Coordinate) -> Bool {
        guard let data = encodeHome(name, address, coordinate) else { return false }
        defaults.set(data, forKey: Key.home)
        self.name = name
        self.address = address
        self.coordinate = coordinate
        return true
    }

    func remove() {
        defaults.removeObject(forKey: Key.home)
        name = nil
        address = nil
        coordinate = nil
    }

    private static func encode(
        name: String,
        address: String,
        coordinate: PulseItem.Coordinate
    ) -> Data? {
        try? JSONEncoder().encode(SavedHome(
            name: name,
            address: address,
            coordinate: coordinate
        ))
    }
}
