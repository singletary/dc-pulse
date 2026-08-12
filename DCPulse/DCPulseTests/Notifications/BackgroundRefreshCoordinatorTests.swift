import Foundation
import Testing
@testable import DCPulse

@MainActor
struct BackgroundRefreshCoordinatorTests {
    @Test func registersAndSchedulesTheInitialRefresh() throws {
        let scheduler = FakeBackgroundRefreshScheduler()
        let now = Date(timeIntervalSince1970: 1_000)
        let coordinator = makeCoordinator(scheduler: scheduler, now: now)

        #expect(coordinator.activate { true })
        #expect(scheduler.registeredIdentifier == "com.dcpulseapp.refresh")
        #expect(scheduler.submissions == [now.addingTimeInterval(30 * 60)])
    }

    @Test func failedRegistrationDoesNotScheduleWork() {
        let scheduler = FakeBackgroundRefreshScheduler()
        scheduler.registrationResult = false
        let coordinator = makeCoordinator(
            scheduler: scheduler,
            now: Date(timeIntervalSince1970: 1_500)
        )

        #expect(!coordinator.activate { true })
        #expect(scheduler.submissions.isEmpty)
    }

    @Test func successfulWorkReportsSuccessAndReschedulesNormally() async throws {
        let scheduler = FakeBackgroundRefreshScheduler()
        let now = Date(timeIntervalSince1970: 2_000)
        let retryState = retryStateStore()
        let coordinator = makeCoordinator(
            scheduler: scheduler,
            retryState: retryState,
            now: now
        )
        coordinator.register { true }
        let task = FakeBackgroundRefreshTask()

        scheduler.launch(task)
        try await waitUntil { !task.completions.isEmpty }

        #expect(task.completions == [true])
        #expect(retryState.consecutiveFailures == 0)
        #expect(scheduler.submissions == [now.addingTimeInterval(30 * 60)])
    }

    @Test func failedWorkReportsFailureAndUsesPersistedBackoff() async throws {
        let scheduler = FakeBackgroundRefreshScheduler()
        let now = Date(timeIntervalSince1970: 3_000)
        let defaults = UserDefaults(
            suiteName: "BackgroundRefreshCoordinatorTests.\(UUID().uuidString)"
        )!
        let retryState = BackgroundRefreshRetryStateStore(defaults: defaults)
        let coordinator = makeCoordinator(
            scheduler: scheduler,
            retryState: retryState,
            now: now
        )
        coordinator.register { false }

        let firstTask = FakeBackgroundRefreshTask()
        scheduler.launch(firstTask)
        try await waitUntil { !firstTask.completions.isEmpty }
        #expect(firstTask.completions == [false])
        #expect(scheduler.submissions.last == now.addingTimeInterval(15 * 60))

        let secondTask = FakeBackgroundRefreshTask()
        scheduler.launch(secondTask)
        try await waitUntil { !secondTask.completions.isEmpty }
        #expect(secondTask.completions == [false])
        #expect(scheduler.submissions.last == now.addingTimeInterval(30 * 60))

        let restored = BackgroundRefreshRetryStateStore(defaults: defaults)
        #expect(restored.consecutiveFailures == 2)
    }

    @Test func expirationCancelsWorkAndCompletesExactlyOnce() async throws {
        let scheduler = FakeBackgroundRefreshScheduler()
        let now = Date(timeIntervalSince1970: 4_000)
        let retryState = retryStateStore()
        let coordinator = makeCoordinator(
            scheduler: scheduler,
            retryState: retryState,
            now: now
        )
        coordinator.register {
            try await Task.sleep(for: .seconds(60))
            return true
        }
        let task = FakeBackgroundRefreshTask()

        scheduler.launch(task)
        try await waitUntil { task.expirationHandler != nil }
        task.expire()
        try await waitUntil { !task.completions.isEmpty }
        await Task.yield()

        #expect(task.completions == [false])
        #expect(retryState.consecutiveFailures == 1)
        #expect(scheduler.submissions == [now.addingTimeInterval(15 * 60)])
    }

    @Test func retryPolicyCapsExponentialBackoffAndResetsAfterSuccess() {
        let policy = BackgroundRefreshRetryPolicy(
            successInterval: 600,
            initialFailureInterval: 120,
            maximumFailureInterval: 480
        )
        let now = Date(timeIntervalSince1970: 5_000)

        #expect(policy.nextDate(after: now, succeeded: false, consecutiveFailures: 1) ==
                now.addingTimeInterval(120))
        #expect(policy.nextDate(after: now, succeeded: false, consecutiveFailures: 2) ==
                now.addingTimeInterval(240))
        #expect(policy.nextDate(after: now, succeeded: false, consecutiveFailures: 10) ==
                now.addingTimeInterval(480))
        #expect(policy.nextDate(after: now, succeeded: true, consecutiveFailures: 10) ==
                now.addingTimeInterval(600))
    }

    private func makeCoordinator(
        scheduler: FakeBackgroundRefreshScheduler,
        retryState: BackgroundRefreshRetryStateStore? = nil,
        now: Date
    ) -> BackgroundRefreshCoordinator {
        BackgroundRefreshCoordinator(
            identifier: "com.dcpulseapp.refresh",
            scheduler: scheduler,
            retryState: retryState ?? retryStateStore(),
            now: { now }
        )
    }

    private func retryStateStore() -> BackgroundRefreshRetryStateStore {
        BackgroundRefreshRetryStateStore(defaults: UserDefaults(
            suiteName: "BackgroundRefreshCoordinatorTests.\(UUID().uuidString)"
        )!)
    }

    private func waitUntil(
        _ condition: @escaping @MainActor () -> Bool
    ) async throws {
        for _ in 0..<100 where !condition() {
            await Task.yield()
        }
        #expect(condition())
    }
}

@MainActor
private final class FakeBackgroundRefreshScheduler: BackgroundRefreshScheduling {
    var registrationResult = true
    private(set) var registeredIdentifier: String?
    private(set) var submissions: [Date] = []
    private(set) var cancelledIdentifiers: [String] = []
    private var handler: (@MainActor (any BackgroundRefreshTaskProtocol) -> Void)?

    func register(
        identifier: String,
        handler: @escaping @MainActor (any BackgroundRefreshTaskProtocol) -> Void
    ) -> Bool {
        registeredIdentifier = identifier
        self.handler = handler
        return registrationResult
    }

    func submit(identifier: String, earliestBeginDate: Date) throws {
        submissions.append(earliestBeginDate)
    }

    func cancel(identifier: String) {
        cancelledIdentifiers.append(identifier)
    }

    func launch(_ task: FakeBackgroundRefreshTask) {
        handler?(task)
    }
}

@MainActor
private final class FakeBackgroundRefreshTask: BackgroundRefreshTaskProtocol {
    var expirationHandler: (@Sendable () -> Void)?
    private(set) var completions: [Bool] = []

    func complete(success: Bool) {
        completions.append(success)
    }

    func expire() {
        expirationHandler?()
    }
}
