import Testing
import UIKit
@testable import DCPulse

@MainActor
struct AppRefreshAvailabilityTests {
    @Test func mapsEveryKnownSystemStateToRecoveryPresentation() {
        #expect(AppRefreshAvailability.state(for: .available) == .available)
        #expect(AppRefreshAvailability.state(for: .denied) == .denied)
        #expect(AppRefreshAvailability.state(for: .restricted) == .restricted)
    }
}
