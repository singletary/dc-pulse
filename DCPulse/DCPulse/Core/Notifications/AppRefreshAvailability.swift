import Observation
import UIKit

@MainActor @Observable
final class AppRefreshAvailability {
    enum State: Equatable, Sendable { case available, denied, restricted, unknown }

    private(set) var state: State = .unknown

    func refresh() {
        state = Self.state(for: UIApplication.shared.backgroundRefreshStatus)
    }

    static func state(for status: UIBackgroundRefreshStatus) -> State {
        switch status {
        case .available: .available
        case .denied: .denied
        case .restricted: .restricted
        @unknown default: .unknown
        }
    }
}
