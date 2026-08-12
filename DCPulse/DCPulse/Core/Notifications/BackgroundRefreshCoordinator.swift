import Foundation

struct BackgroundRefreshRetryPolicy: Equatable, Sendable {
    let successInterval: TimeInterval
    let initialFailureInterval: TimeInterval
    let maximumFailureInterval: TimeInterval

    init(
        successInterval: TimeInterval = 30 * 60,
        initialFailureInterval: TimeInterval = 15 * 60,
        maximumFailureInterval: TimeInterval = 6 * 60 * 60
    ) {
        self.successInterval = max(60, successInterval)
        self.initialFailureInterval = max(60, initialFailureInterval)
        self.maximumFailureInterval = max(self.initialFailureInterval, maximumFailureInterval)
    }

    func nextDate(
        after date: Date,
        succeeded: Bool,
        consecutiveFailures: Int
    ) -> Date {
        guard !succeeded else { return date.addingTimeInterval(successInterval) }
        let exponent = min(max(0, consecutiveFailures - 1), 16)
        let interval = min(
            initialFailureInterval * pow(2, Double(exponent)),
            maximumFailureInterval
        )
        return date.addingTimeInterval(interval)
    }
}

@MainActor
final class BackgroundRefreshRetryStateStore {
    private enum Key {
        static let consecutiveFailures = "dcPulse.backgroundRefresh.consecutiveFailures"
    }

    private let defaults: UserDefaults
    private(set) var consecutiveFailures: Int

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        consecutiveFailures = max(0, defaults.integer(forKey: Key.consecutiveFailures))
    }

    func record(succeeded: Bool) {
        consecutiveFailures = succeeded ? 0 : consecutiveFailures + 1
        defaults.set(consecutiveFailures, forKey: Key.consecutiveFailures)
    }
}

@MainActor
final class BackgroundRefreshCoordinator {
    typealias Work = @Sendable () async throws -> Bool

    private let identifier: String
    private let scheduler: any BackgroundRefreshScheduling
    private let retryPolicy: BackgroundRefreshRetryPolicy
    private let retryState: BackgroundRefreshRetryStateStore
    private let now: @Sendable () -> Date
    private var activeWork: [ObjectIdentifier: Task<Void, Never>] = [:]

    init(
        identifier: String,
        scheduler: any BackgroundRefreshScheduling,
        retryPolicy: BackgroundRefreshRetryPolicy = .init(),
        retryState: BackgroundRefreshRetryStateStore? = nil,
        now: @escaping @Sendable () -> Date = { .now }
    ) {
        self.identifier = identifier
        self.scheduler = scheduler
        self.retryPolicy = retryPolicy
        self.retryState = retryState ?? BackgroundRefreshRetryStateStore()
        self.now = now
    }

    @discardableResult
    func register(work: @escaping Work) -> Bool {
        scheduler.register(identifier: identifier) { [weak self] task in
            guard let self else {
                task.complete(success: false)
                return
            }
            self.run(task: task, work: work)
        }
    }

    @discardableResult
    func activate(work: @escaping Work) -> Bool {
        guard register(work: work) else { return false }
        return scheduleInitial()
    }

    @discardableResult
    func scheduleInitial() -> Bool {
        schedule(succeeded: true)
    }

    private func run(task: any BackgroundRefreshTaskProtocol, work: @escaping Work) {
        let taskID = ObjectIdentifier(task)
        guard activeWork[taskID] == nil else { return }

        let execution = Task { [weak self, weak task] in
            let succeeded: Bool
            do {
                succeeded = try await work() && !Task.isCancelled
            } catch {
                succeeded = false
            }
            guard let self, let task else { return }
            self.finish(taskID: taskID, task: task, succeeded: succeeded)
        }
        activeWork[taskID] = execution
        task.expirationHandler = { [weak self, weak task] in
            Task { @MainActor in
                guard let self, let task else { return }
                self.expire(taskID: taskID, task: task)
            }
        }
    }

    private func expire(
        taskID: ObjectIdentifier,
        task: any BackgroundRefreshTaskProtocol
    ) {
        guard let execution = activeWork.removeValue(forKey: taskID) else { return }
        execution.cancel()
        task.expirationHandler = nil
        task.complete(success: false)
        retryState.record(succeeded: false)
        _ = schedule(succeeded: false)
    }

    private func finish(
        taskID: ObjectIdentifier,
        task: any BackgroundRefreshTaskProtocol,
        succeeded: Bool
    ) {
        guard activeWork.removeValue(forKey: taskID) != nil else { return }
        task.expirationHandler = nil
        task.complete(success: succeeded)
        retryState.record(succeeded: succeeded)
        _ = schedule(succeeded: succeeded)
    }

    @discardableResult
    private func schedule(succeeded: Bool) -> Bool {
        let nextDate = retryPolicy.nextDate(
            after: now(),
            succeeded: succeeded,
            consecutiveFailures: retryState.consecutiveFailures
        )
        do {
            scheduler.cancel(identifier: identifier)
            try scheduler.submit(identifier: identifier, earliestBeginDate: nextDate)
            return true
        } catch {
            return false
        }
    }
}
