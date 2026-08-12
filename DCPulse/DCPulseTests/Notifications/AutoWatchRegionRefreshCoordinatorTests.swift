import Foundation
import Testing
@testable import DCPulse

@MainActor
struct AutoWatchRegionRefreshCoordinatorTests {
    @Test func createsABoundedRecentHomePlan() {
        let plan = AutoWatchRegionRefreshCoordinator.plan(
            home: SampleData.center,
            distanceMiles: 0.25
        )

        #expect(plan.coordinate == SampleData.center)
        #expect(plan.radiusMiles == 0.25)
        #expect(plan.days == 8)
        #expect(plan.pageSize == 90)
        #expect(plan.maximumItemCount == 270)
    }

    @Test func pagesUntilCompleteAndDeduplicatesItems() async throws {
        let first = try #require(SampleData.items.first)
        let second = try #require(SampleData.items.dropFirst().first)
        let repository = HomeRegionRepository(pages: [
            .init(items: [first], nextOffset: 1, hasMore: true),
            .init(items: [first, second], nextOffset: 3, hasMore: false)
        ])
        let coordinator = AutoWatchRegionRefreshCoordinator(repository: repository)

        let result = try await coordinator.refresh(.init(
            coordinate: SampleData.center,
            radiusMiles: 0.1,
            days: 8,
            pageSize: 2,
            maximumItemCount: 10
        ))

        #expect(Set(result.items.map(\.id)) == [first.id, second.id])
        #expect(result.completed)
        #expect(await repository.offsets == [0, 1])
        #expect(await repository.days == [8, 8])
    }
}

private actor HomeRegionRepository: PulseRepositoryProtocol {
    private var pages: [PulsePage]
    private(set) var offsets: [Int] = []
    private(set) var days: [Int] = []

    init(pages: [PulsePage]) { self.pages = pages }

    func nearbyItems(
        coordinate: PulseItem.Coordinate,
        radiusMiles: Double,
        days: Int,
        offset: Int,
        limit: Int
    ) -> PulsePage {
        offsets.append(offset)
        self.days.append(days)
        return pages.removeFirst()
    }
}
