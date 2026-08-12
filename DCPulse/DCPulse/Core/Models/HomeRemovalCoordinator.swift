import Foundation

@MainActor
enum HomeRemovalCoordinator {
    static func remove(
        homeLocation: HomeLocationStore,
        autoWatchSettings: AutoWatchSettingsStore,
        notificationService: NotificationService
    ) {
        homeLocation.remove()
        autoWatchSettings.isEnabled = false
        notificationService.newNearbyAlertsEnabled = false
    }
}
