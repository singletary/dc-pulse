import BackgroundTasks
import Foundation

@MainActor
protocol BackgroundRefreshTaskProtocol: AnyObject {
    var expirationHandler: (@Sendable () -> Void)? { get set }
    func complete(success: Bool)
}

@MainActor
protocol BackgroundRefreshScheduling: AnyObject {
    @discardableResult
    func register(
        identifier: String,
        handler: @escaping @MainActor (any BackgroundRefreshTaskProtocol) -> Void
    ) -> Bool
    func submit(identifier: String, earliestBeginDate: Date) throws
    func cancel(identifier: String)
}

@MainActor
final class SystemBackgroundRefreshScheduler: BackgroundRefreshScheduling {
    private let scheduler: BGTaskScheduler

    init(scheduler: BGTaskScheduler = .shared) {
        self.scheduler = scheduler
    }

    func register(
        identifier: String,
        handler: @escaping @MainActor (any BackgroundRefreshTaskProtocol) -> Void
    ) -> Bool {
        scheduler.register(forTaskWithIdentifier: identifier, using: .main) { task in
            guard let appRefreshTask = task as? BGAppRefreshTask else {
                task.setTaskCompleted(success: false)
                return
            }
            MainActor.assumeIsolated {
                handler(SystemBackgroundRefreshTask(task: appRefreshTask))
            }
        }
    }

    func submit(identifier: String, earliestBeginDate: Date) throws {
        let request = BGAppRefreshTaskRequest(identifier: identifier)
        request.earliestBeginDate = earliestBeginDate
        try scheduler.submit(request)
    }

    func cancel(identifier: String) {
        scheduler.cancel(taskRequestWithIdentifier: identifier)
    }
}

@MainActor
private final class SystemBackgroundRefreshTask: BackgroundRefreshTaskProtocol {
    private let task: BGAppRefreshTask

    init(task: BGAppRefreshTask) {
        self.task = task
    }

    var expirationHandler: (@Sendable () -> Void)? {
        get { task.expirationHandler }
        set { task.expirationHandler = newValue }
    }

    func complete(success: Bool) {
        task.setTaskCompleted(success: success)
    }
}
