import Testing
@testable import DCPulse

struct WatchLifecycleEventPolicyTests {
    @Test func separatesRealLifecycleChangesFromPresentationOnlyAging() {
        #expect(WatchLifecycleEventPolicy.event(previous: .active, current: .resolved) ==
                .statusChanged(previous: .active, current: .resolved))
        #expect(WatchLifecycleEventPolicy.event(previous: .new, current: .active) == .presentationOnly)
        #expect(WatchLifecycleEventPolicy.event(previous: .active, current: .active) == .unchanged)
    }
}
