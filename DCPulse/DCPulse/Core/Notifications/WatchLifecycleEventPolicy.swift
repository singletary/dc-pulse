import Foundation

enum WatchLifecycleEventPolicy {
    enum Event: Equatable, Sendable {
        case statusChanged(previous: PulseItem.Status, current: PulseItem.Status)
        case presentationOnly
        case unchanged
    }

    static func event(
        previous: PulseItem.Status,
        current: PulseItem.Status
    ) -> Event {
        guard previous != current else { return .unchanged }
        guard current.isNotificationWorthyTransition(from: previous) else {
            return .presentationOnly
        }
        return .statusChanged(previous: previous, current: current)
    }
}
