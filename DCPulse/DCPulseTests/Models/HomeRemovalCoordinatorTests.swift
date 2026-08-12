import Foundation
import Testing
@testable import DCPulse

@MainActor
struct HomeRemovalCoordinatorTests {
    @Test func removesHomeAndDisablesHomeAutomationPreferences() throws {
        let suite = "HomeRemovalCoordinatorTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        let coordinate = try #require(PulseItem.Coordinate(
            latitude: 38.8977,
            longitude: -77.0365
        ))
        let homeLocation = HomeLocationStore(defaults: defaults)
        let autoWatchSettings = AutoWatchSettingsStore(defaults: defaults)
        let notificationService = NotificationService(defaults: defaults)
        homeLocation.save(address: "1600 Pennsylvania Avenue NW", coordinate: coordinate)
        autoWatchSettings.isEnabled = true
        notificationService.newNearbyAlertsEnabled = true

        HomeRemovalCoordinator.remove(
            homeLocation: homeLocation,
            autoWatchSettings: autoWatchSettings,
            notificationService: notificationService
        )

        #expect(homeLocation.address == nil)
        #expect(!autoWatchSettings.isEnabled)
        #expect(!notificationService.newNearbyAlertsEnabled)
        #expect(HomeLocationStore(defaults: defaults).address == nil)
        #expect(!AutoWatchSettingsStore(defaults: defaults).isEnabled)
        #expect(!NotificationService(defaults: defaults).newNearbyAlertsEnabled)
    }
}
