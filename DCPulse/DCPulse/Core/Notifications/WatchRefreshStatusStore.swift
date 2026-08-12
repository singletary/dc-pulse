import Foundation
import Observation

@MainActor @Observable
final class WatchRefreshStatusStore {
    enum Trigger: String, Sendable { case launch, foreground, manual, background }

    private enum Key {
        static let lastAttempt = "dcPulse.watchRefresh.lastAttempt"
        static let lastSuccess = "dcPulse.watchRefresh.lastSuccess"
    }

    private let defaults: UserDefaults
    private(set) var lastAttempt: Date?
    private(set) var lastSuccess: Date?
    private(set) var isRefreshing = false
    private(set) var activeTrigger: Trigger?

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        lastAttempt = defaults.object(forKey: Key.lastAttempt) as? Date
        lastSuccess = defaults.object(forKey: Key.lastSuccess) as? Date
    }

    @discardableResult
    func begin(trigger: Trigger, at date: Date = .now) -> Bool {
        guard !isRefreshing else { return false }
        isRefreshing = true
        activeTrigger = trigger
        lastAttempt = date
        defaults.set(date, forKey: Key.lastAttempt)
        return true
    }

    func complete(success: Bool, at date: Date = .now) {
        guard isRefreshing else { return }
        isRefreshing = false
        activeTrigger = nil
        guard success else { return }
        lastSuccess = date
        defaults.set(date, forKey: Key.lastSuccess)
    }
}
