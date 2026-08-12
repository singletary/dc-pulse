import Foundation
import Testing
@testable import DCPulse

@MainActor
struct CombinedPulseRepositoryTests {
    @Test func combinesSourcesAndSortsNewestFirst() async throws {
        let older = try #require(SampleData.items.first)
        let newer = try #require(SampleData.items.dropFirst().first)
        let repository = CombinedPulseRepository(sources: [
            .init(name: "First", repository: FixedRepository(result: .success(.init(items: [older], nextOffset: 1, hasMore: false)))),
            .init(name: "Second", repository: FixedRepository(result: .success(.init(items: [newer], nextOffset: 1, hasMore: true))))
        ])

        let page = try await repository.nearbyItems(
            coordinate: SampleData.center, radiusMiles: 0.5, days: 30, offset: 0, limit: 30
        )

        #expect(page.items == [newer, older].sorted { $0.openedAt > $1.openedAt })
        #expect(page.nextOffset == 15)
        #expect(page.hasMore)
        #expect(page.warnings.isEmpty)
    }

    @Test func returnsHealthySourceWithWarningWhenAnotherSourceFails() async throws {
        let item = try #require(SampleData.items.first)
        let diagnostics = RecordingSourceDiagnostics()
        let repository = CombinedPulseRepository(
            sources: [
                .init(name: "DC 311", repository: FixedRepository(result: .failure(TestFailure.expected))),
                .init(name: "Building Permits", repository: FixedRepository(result: .success(.init(items: [item], nextOffset: 1, hasMore: false))))
            ],
            diagnostics: diagnostics
        )

        let page = try await repository.nearbyItems(
            coordinate: SampleData.center, radiusMiles: 0.5, days: 30, offset: 0, limit: 30
        )

        #expect(page.items == [item])
        #expect(page.warnings == ["DC 311 could not respond. Retry to check it again."])
        #expect(diagnostics.milestones == [.sourceFailed])
    }

    @Test func balancesPageSizeAcrossThreeSources() async throws {
        let repository = RecordingRepository()
        let combined = CombinedPulseRepository(sources: [
            .init(name: "311", repository: repository),
            .init(name: "Building", repository: repository),
            .init(name: "DDOT", repository: repository)
        ])

        let page = try await combined.nearbyItems(
            coordinate: SampleData.center, radiusMiles: 0.5, days: 30, offset: 0, limit: 30
        )

        let limits = await repository.requestedLimits()
        #expect(page.nextOffset == 10)
        #expect(limits == [10, 10, 10])
    }

    @Test func returnsHealthySourcesWithoutWaitingIndefinitelyForASlowSource() async throws {
        let item = try #require(SampleData.items.first)
        let repository = CombinedPulseRepository(
            sources: [
                .init(name: "DC 311", repository: FixedRepository(result: .success(.init(items: [item], nextOffset: 1, hasMore: false)))),
                .init(name: "Slow permits", repository: DelayedRepository())
            ],
            sourceTimeout: .milliseconds(250)
        )

        let page = try await repository.nearbyItems(
            coordinate: SampleData.center, radiusMiles: 0.5, days: 30, offset: 0, limit: 30
        )

        #expect(page.items == [item])
        #expect(page.warnings == ["Slow permits took too long to respond. Retry to check it again."])
    }

    @Test func reportsAnAppDeadlineSeparatelyFromAServiceFailure() async throws {
        let item = try #require(SampleData.items.first)
        let diagnostics = RecordingSourceDiagnostics()
        let repository = CombinedPulseRepository(
            sources: [
                .init(name: "DC 311", repository: DelayedRepository()),
                .init(
                    name: "Building Permits",
                    repository: FixedRepository(
                        result: .success(.init(items: [item], nextOffset: 1, hasMore: false))
                    )
                )
            ],
            sourceTimeout: .milliseconds(100),
            diagnostics: diagnostics
        )

        _ = try await repository.nearbyItems(
            coordinate: SampleData.center, radiusMiles: 0.5, days: 30, offset: 0, limit: 30
        )

        #expect(diagnostics.outcomes == [.succeeded, .timedOut])
        #expect(diagnostics.milestones == [.sourceTimedOut])
    }

    @Test func sourceSpecificDeadlineCanAccommodateAMeasuredSlowSource() async throws {
        let item = try #require(SampleData.items.first)
        let repository = CombinedPulseRepository(
            sources: [
                .init(
                    name: "DC 311",
                    repository: DelayedRepository(delay: .milliseconds(200), item: item),
                    timeout: .milliseconds(300)
                ),
                .init(
                    name: "Building Permits",
                    repository: FixedRepository(
                        result: .success(.init(items: [], nextOffset: 0, hasMore: false))
                    )
                )
            ],
            sourceTimeout: .milliseconds(100)
        )

        let page = try await repository.nearbyItems(
            coordinate: SampleData.center, radiusMiles: 0.5, days: 30, offset: 0, limit: 30
        )

        #expect(page.items == [item])
        #expect(page.warnings.isEmpty)
    }
}

private struct FixedRepository: PulseRepositoryProtocol {
    let result: Result<PulsePage, Error>

    func nearbyItems(coordinate: PulseItem.Coordinate, radiusMiles: Double, days: Int, offset: Int, limit: Int) async throws -> PulsePage {
        try result.get()
    }
}

private enum TestFailure: Error { case expected }

private actor RecordingRepository: PulseRepositoryProtocol {
    private var limits: [Int] = []

    func nearbyItems(coordinate: PulseItem.Coordinate, radiusMiles: Double, days: Int, offset: Int, limit: Int) async throws -> PulsePage {
        limits.append(limit)
        return .init(items: [], nextOffset: offset, hasMore: false)
    }

    func requestedLimits() -> [Int] { limits.sorted() }
}

private struct DelayedRepository: PulseRepositoryProtocol {
    let delay: Duration
    let item: PulseItem?

    init(delay: Duration = .seconds(1), item: PulseItem? = nil) {
        self.delay = delay
        self.item = item
    }

    func nearbyItems(coordinate: PulseItem.Coordinate, radiusMiles: Double, days: Int, offset: Int, limit: Int) async throws -> PulsePage {
        try await Task.sleep(for: delay)
        return .init(items: item.map { [$0] } ?? [], nextOffset: offset, hasMore: false)
    }
}

private final class RecordingSourceDiagnostics: MapPerformanceDiagnosticsProtocol, @unchecked Sendable {
    private let lock = NSLock()
    private var recordedOutcomes: [MapPerformanceOutcome] = []
    private var recordedMilestones: [MapPerformanceMilestone] = []

    var outcomes: [MapPerformanceOutcome] {
        lock.withLock { recordedOutcomes.sorted { $0.rawValue < $1.rawValue } }
    }

    var milestones: [MapPerformanceMilestone] {
        lock.withLock { recordedMilestones }
    }

    func begin(
        _ stage: MapPerformanceStage,
        context: MapPerformanceContext
    ) -> MapPerformanceInterval {
        MapPerformanceInterval(stage: stage, state: nil)
    }

    func end(
        _ interval: MapPerformanceInterval,
        outcome: MapPerformanceOutcome,
        itemCount: Int
    ) {
        lock.withLock { recordedOutcomes.append(outcome) }
    }

    func milestone(
        _ milestone: MapPerformanceMilestone,
        context: MapPerformanceContext,
        itemCount: Int
    ) {
        lock.withLock { recordedMilestones.append(milestone) }
    }
}
