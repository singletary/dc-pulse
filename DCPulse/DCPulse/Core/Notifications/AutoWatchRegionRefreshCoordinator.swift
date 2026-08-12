import Foundation

struct AutoWatchRegionRefreshCoordinator: Sendable {
    struct Plan: Equatable, Sendable {
        let coordinate: PulseItem.Coordinate
        let radiusMiles: Double
        let days: Int
        let pageSize: Int
        let maximumItemCount: Int
    }

    struct Result: Equatable, Sendable {
        let items: [PulseItem]
        let warnings: [String]
        let completed: Bool
    }

    private let repository: any PulseRepositoryProtocol

    init(repository: any PulseRepositoryProtocol) {
        self.repository = repository
    }

    static let live = AutoWatchRegionRefreshCoordinator(
        repository: CombinedPulseRepository(sources: [
            NamedPulseRepository(
                name: "DC 311",
                repository: ServiceRequest311Repository(),
                timeout: .seconds(8)
            ),
            NamedPulseRepository(name: "Building Permits", repository: BuildingPermitRepository()),
            NamedPulseRepository(name: "DDOT Construction Permits", repository: DDOTConstructionPermitRepository())
        ])
    )

    static func plan(
        home: PulseItem.Coordinate,
        distanceMiles: Double
    ) -> Plan {
        Plan(
            coordinate: home,
            radiusMiles: distanceMiles,
            days: 8,
            pageSize: 90,
            maximumItemCount: 270
        )
    }

    func refresh(_ plan: Plan) async throws -> Result {
        var itemsByID: [PulseItem.ID: PulseItem] = [:]
        var warnings: [String] = []
        var offset = 0
        var hasMore = true

        while hasMore, itemsByID.count < plan.maximumItemCount {
            try Task.checkCancellation()
            let remainingItemCount = plan.maximumItemCount - itemsByID.count
            let requestLimit = min(plan.pageSize, remainingItemCount)
            guard requestLimit > 0 else { break }
            let page = try await repository.nearbyItems(
                coordinate: plan.coordinate,
                radiusMiles: plan.radiusMiles,
                days: plan.days,
                offset: offset,
                limit: requestLimit
            )
            for item in page.items { itemsByID[item.id] = item }
            warnings.append(contentsOf: page.warnings)
            guard page.nextOffset > offset || !page.hasMore else { break }
            offset = page.nextOffset
            hasMore = page.hasMore
        }

        return Result(
            items: itemsByID.values.sorted { $0.openedAt > $1.openedAt },
            warnings: Array(Set(warnings)).sorted(),
            completed: !hasMore
        )
    }
}
