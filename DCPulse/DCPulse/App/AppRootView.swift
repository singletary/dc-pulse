import SwiftUI
import Observation
import SwiftData

enum AppTab: Hashable { case pulse, map, requests, places }

@MainActor @Observable
final class AppNavigation {
    var selectedTab: AppTab = .pulse
    var requestedMapCategory: String?
    var requestedMapStatus: PulseItem.Status?
    var watchRefreshRequestID = 0

    func requestWatchRefresh() { watchRefreshRequestID += 1 }
}

struct AppRootView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var store = PulseDataStore()
    @State private var locationService = LocationService()
    @State private var navigation = AppNavigation()
    @State private var homeLocation = HomeLocationStore()
    @State private var autoWatchSettings = AutoWatchSettingsStore()
    @State private var watchLifecycleSettings = WatchLifecycleSettingsStore()
    @State private var notificationService = NotificationService()
    @State private var watchRefreshStatus = WatchRefreshStatusStore()
    @State private var appRefreshAvailability = AppRefreshAvailability()
    @State private var notificationPresentation: NotificationPresentation?
    @State private var watchSynchronizationTask: Task<Void, Never>?
    @Environment(\.modelContext) private var modelContext
    @Query private var watchedItems: [WatchedPulseItem]
    @Query private var observations: [PulseObservationRecord]
    @Query private var inAppNotifications: [InAppNotification]

    var body: some View {
        @Bindable var navigation = navigation
        TabView(selection: $navigation.selectedTab) {
            Tab("Near You", systemImage: "waveform.path.ecg", value: .pulse) { NavigationStack { PulseView() } }
            Tab("Map", systemImage: "map", value: .map) { NavigationStack { PulseMapView() } }
            Tab("Requests", systemImage: "clock.arrow.circlepath", value: .requests) { NavigationStack { ActivityView() } }
            Tab("Places", systemImage: "bookmark", value: .places) { NavigationStack { PlacesView() } }
        }
        .tint(.indigo)
        .environment(store)
        .environment(locationService)
        .environment(navigation)
        .environment(homeLocation)
        .environment(autoWatchSettings)
        .environment(watchLifecycleSettings)
        .environment(notificationService)
        .environment(watchRefreshStatus)
        .environment(appRefreshAvailability)
        .task {
#if DEBUG
            UITestScenario.prepareIfRequested(
                in: modelContext,
                homeLocation: homeLocation
            )
#endif
            maintainPulseHistory()
            await notificationService.refreshAuthorizationState()
            appRefreshAvailability.refresh()
            locationService.requestCurrentLocation()
            await loadInitialLocation()
            store.mapPerformanceDiagnostics.milestone(
                .initialResults,
                context: MapPerformanceContext(
                    radiusMiles: store.radius.rawValue,
                    limit: store.items.count
                ),
                itemCount: store.items.count
            )
            await openMapForPerformanceCaptureIfRequested()
            await refreshWatchedItemsAfterLaunchDelay()
        }
        .onChange(of: locationService.updateSequence) { _, _ in
            Task { await loadResolvedLocation() }
        }
        .onChange(of: store.items) { _, items in
            scheduleWatchSynchronization(with: items)
        }
        .onChange(of: navigation.watchRefreshRequestID) { _, _ in
            Task { await refreshWatchedItems(trigger: .manual) }
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task {
                appRefreshAvailability.refresh()
                try? await Task.sleep(for: .seconds(2))
                guard !Task.isCancelled else { return }
                await refreshWatchedItemsIfNeeded(trigger: .foreground)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .openWatchedPulseItem)) { notification in
            guard let userInfo = notification.userInfo,
                  let destination = NotificationDestination(userInfo: userInfo) else { return }
            notificationPresentation = NotificationPresentation(
                itemID: destination.itemID,
                item: watchedItems.compactMap(\.item).first { $0.id == destination.itemID }
            )
            markNotificationsRead(for: destination.itemID)
        }
        .sheet(item: $notificationPresentation) { destination in
            NavigationStack {
                if let item = destination.item {
                    ItemDetailsView(item: item)
                } else {
                    ContentUnavailableView(
                        "Watched item unavailable",
                        systemImage: "bell.slash",
                        description: Text("DC Pulse no longer has a saved copy of this record.")
                    )
                    .navigationTitle("Notification")
                }
            }
        }
    }

    private func maintainPulseHistory() {
        guard let records = try? modelContext.fetch(FetchDescriptor<PulseStateSnapshotRecord>()) else { return }
        let result = PulseHistoryMaintenance.apply(to: records) { modelContext.delete($0) }
        if result.hasChanges { try? modelContext.save() }
    }

    private func loadInitialLocation() async {
        for _ in 0..<10 where locationService.coordinate == nil && locationService.isResolvingLocation {
            try? await Task.sleep(for: .milliseconds(150))
            if Task.isCancelled { return }
        }
        await loadResolvedLocation()
    }

    private func openMapForPerformanceCaptureIfRequested() async {
#if DEBUG
        guard ProcessInfo.processInfo.environment["DCPULSE_MAP_PERFORMANCE_AUTOLAUNCH"] == "1" else {
            return
        }
        if let radiusText = ProcessInfo.processInfo.environment["DCPULSE_MAP_PERFORMANCE_RADIUS"],
           let radiusValue = Double(radiusText),
           let radius = PulseDataStore.Radius.allCases.first(where: {
               $0.rawValue == radiusValue
           }) {
            await store.selectRadius(radius)
        }
        store.mapPerformanceDiagnostics.milestone(
            .mapPresentation,
            context: MapPerformanceContext(
                radiusMiles: store.radius.rawValue,
                limit: store.items.count
            ),
            itemCount: store.items.count
        )
        navigation.selectedTab = .map
#endif
    }

    private func loadResolvedLocation() async {
        if let coordinate = locationService.coordinate {
            await store.load(coordinate: coordinate, placeName: "Current Location")
        } else if case .outsideDC(let resolution) = locationService.state {
            await store.load(
                coordinate: resolution.searchCoordinate,
                placeName: resolution.placeName
            )
        } else {
            await store.load(
                coordinate: DCLocationRoutingPolicy.defaultCoordinate,
                placeName: "Downtown DC"
            )
        }
    }

    private func refreshWatchedItemsAfterLaunchDelay() async {
        try? await Task.sleep(for: .seconds(2))
        guard !Task.isCancelled else { return }
        await refreshWatchedItemsIfNeeded(trigger: .launch)
    }

    private func scheduleWatchSynchronization(with items: [PulseItem]) {
        watchSynchronizationTask?.cancel()
        watchSynchronizationTask = Task {
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            synchronizeWatches(with: items)
        }
    }

    private func synchronizeWatches(with items: [PulseItem]) {
        let currentItems = Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
        for watchedItem in activeWatchedItems {
            guard let watchedID = watchedItem.item?.id,
                  let current = currentItems[watchedID] else { continue }
            let previousStatus = PulseItem.Status(rawValue: watchedItem.statusRawValue)
            watchedItem.update(from: current)
            watchedItem.archiveIfGracePeriodExpired(
                explicitGracePeriod: watchLifecycleSettings.explicitWatchGracePeriod.timeInterval
            )
            if let previousStatus,
               case .statusChanged = WatchLifecycleEventPolicy.event(
                previous: previousStatus,
                current: current.status
               ) {
                recordStatusChange(item: current, previousStatus: previousStatus)
                Task {
                    await notificationService.notifyStatusChange(
                        item: current,
                        previousStatus: previousStatus
                    )
                }
            }
        }
        addAutomaticWatches(from: items)
        recordObservations(from: items)
        try? modelContext.save()
    }

    private func recordObservations(
        from items: [PulseItem],
        knownPreviousStatuses: [String: PulseItem.Status] = [:],
        observedAt: Date = .now
    ) {
        var existing = Dictionary(uniqueKeysWithValues: observations.map { ($0.stableKey, $0) })
        for item in items {
            let key = WatchedPulseItem.stableKey(for: item.id)
            if let observation = existing[key] {
                if let snapshot = observation.update(from: item, observedAt: observedAt) {
                    modelContext.insert(PulseStateSnapshotRecord(snapshot: snapshot))
                }
            } else {
                let observation = PulseObservationRecord(item: item, observedAt: observedAt)
                modelContext.insert(observation)
                existing[key] = observation
                if let previousStatus = knownPreviousStatuses[key],
                   case .statusChanged = WatchLifecycleEventPolicy.event(
                    previous: previousStatus,
                    current: item.status
                   ) {
                    let snapshot = PulseStateSnapshot(
                        item: item,
                        previousStatus: previousStatus,
                        observedAt: observedAt
                    )
                    modelContext.insert(PulseStateSnapshotRecord(snapshot: snapshot))
                }
            }
        }
    }

    private func addAutomaticWatches(from items: [PulseItem]) {
        guard autoWatchSettings.isEnabled, let home = homeLocation.coordinate else { return }
        var watchedKeys = Set(watchedItems.map(\.stableKey))

        for item in AutoWatchPolicy.candidates(
            from: items,
            home: home,
            distanceMiles: autoWatchSettings.distance.rawValue,
            excluding: watchedKeys
        ) {
            let key = WatchedPulseItem.stableKey(for: item.id)
            modelContext.insert(WatchedPulseItem(item: item, origin: .automatic))
            if AutoWatchPolicy.isEligibleForNewNearbyNotification(item, home: home) {
                recordNewNearbyItem(item)
            }
            watchedKeys.insert(key)
        }
    }

    private func refreshWatchedItems(trigger: WatchRefreshStatusStore.Trigger) async {
        let snapshots = activeWatchedItems.compactMap(\.item)
        let shouldRefreshHome = autoWatchSettings.isEnabled && homeLocation.coordinate != nil
        guard !snapshots.isEmpty || shouldRefreshHome,
              watchRefreshStatus.begin(trigger: trigger) else { return }
        do {
            let result = try await WatchedItemRefreshCoordinator.live.refresh(snapshots)
            let transitions = Dictionary(uniqueKeysWithValues: result.transitions.map { ($0.item.id, $0) })
            recordObservations(
                from: result.refreshedItems,
                knownPreviousStatuses: Dictionary(uniqueKeysWithValues: result.transitions.map {
                    (WatchedPulseItem.stableKey(for: $0.item.id), $0.previousStatus)
                })
            )
            for item in result.refreshedItems {
                guard let watched = activeWatchedItems.first(where: { $0.stableKey == WatchedPulseItem.stableKey(for: item.id) }) else {
                    continue
                }
                watched.update(from: item)
                watched.archiveIfGracePeriodExpired(
                    explicitGracePeriod: watchLifecycleSettings.explicitWatchGracePeriod.timeInterval
                )
                if let transition = transitions[item.id] {
                    recordStatusChange(item: transition.item, previousStatus: transition.previousStatus)
                    await notificationService.notifyStatusChange(
                        item: transition.item,
                        previousStatus: transition.previousStatus
                    )
                }
            }
            var homeRefreshSucceeded = true
            if let home = homeLocation.coordinate, autoWatchSettings.isEnabled {
                do {
                    let plan = AutoWatchRegionRefreshCoordinator.plan(
                        home: home,
                        distanceMiles: autoWatchSettings.distance.rawValue
                    )
                    let homeResult = try await AutoWatchRegionRefreshCoordinator.live.refresh(plan)
                    addAutomaticWatches(from: homeResult.items)
                    recordObservations(from: homeResult.items)
                    homeRefreshSucceeded = homeResult.warnings.isEmpty
                } catch is CancellationError {
                    throw CancellationError()
                } catch {
                    homeRefreshSucceeded = false
                }
            }
            try? modelContext.save()
            watchRefreshStatus.complete(
                success: result.failedSources.isEmpty && homeRefreshSucceeded
            )
        } catch is CancellationError {
            watchRefreshStatus.complete(success: false)
        } catch {
            watchRefreshStatus.complete(success: false)
        }
    }

    private var activeWatchedItems: [WatchedPulseItem] {
        watchedItems.filter { !$0.isArchived }
    }

    private func refreshWatchedItemsIfNeeded(
        trigger: WatchRefreshStatusStore.Trigger,
        now: Date = .now
    ) async {
        if let lastAttempt = watchRefreshStatus.lastAttempt,
           now.timeIntervalSince(lastAttempt) < 15 * 60 {
            return
        }
        await refreshWatchedItems(trigger: trigger)
    }

    private func recordStatusChange(item: PulseItem, previousStatus: PulseItem.Status) {
        let notification = InAppNotification.statusChange(
            item: item,
            previousStatus: previousStatus
        )
        insertNotificationIfNeeded(notification)
    }

    private func recordNewNearbyItem(_ item: PulseItem) {
        insertNotificationIfNeeded(.newNearbyItem(item: item))
        Task { await notificationService.notifyNewNearbyItem(item: item) }
    }

    private func insertNotificationIfNeeded(_ notification: InAppNotification) {
        guard !inAppNotifications.contains(where: { $0.eventKey == notification.eventKey }) else { return }
        modelContext.insert(notification)
    }

    private func markNotificationsRead(for itemID: PulseItem.ID) {
        for notification in inAppNotifications where notification.item?.id == itemID {
            notification.markRead()
        }
        let key = WatchedPulseItem.stableKey(for: itemID)
        watchedItems.first { $0.stableKey == key }?.markStatusChangeSeen()
        try? modelContext.save()
    }
}

private struct NotificationPresentation: Identifiable {
    let itemID: PulseItem.ID
    let item: PulseItem?
    var id: PulseItem.ID { itemID }
}

#Preview {
    AppRootView()
        .modelContainer(
            for: [
                WatchedPulseItem.self,
                FollowedPlace.self,
                PulseObservationRecord.self,
                PulseStateSnapshotRecord.self,
                InAppNotification.self
            ],
            inMemory: true
        )
}
