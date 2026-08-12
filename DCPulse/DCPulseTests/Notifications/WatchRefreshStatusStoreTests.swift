import Foundation
import Testing
@testable import DCPulse

@MainActor
struct WatchRefreshStatusStoreTests {
    @Test func persistsAttemptsAndOnlySuccessfulCompletion() {
        let defaults = UserDefaults(suiteName: "WatchRefreshStatusStoreTests.\(UUID().uuidString)")!
        let attempt = Date(timeIntervalSince1970: 100)
        let success = Date(timeIntervalSince1970: 200)
        let store = WatchRefreshStatusStore(defaults: defaults)

        #expect(store.begin(trigger: .launch, at: attempt))
        #expect(store.activeTrigger == .launch)
        #expect(!store.begin(trigger: .foreground, at: attempt.addingTimeInterval(1)))
        store.complete(success: false, at: success)
        #expect(store.activeTrigger == nil)
        #expect(store.lastAttempt == attempt)
        #expect(store.lastSuccess == nil)

        #expect(store.begin(trigger: .manual, at: success))
        store.complete(success: true, at: success)
        let restored = WatchRefreshStatusStore(defaults: defaults)
        #expect(restored.lastAttempt == success)
        #expect(restored.lastSuccess == success)
    }
}
