import Foundation
import Testing
@testable import DCPulse

@MainActor
struct WatchedItemRefreshCoordinatorTests {
    @Test func detectsTransitionsAcrossSourcesAndReportsMissingItems() async throws {
        let request = try #require(SampleData.items.first { $0.id.source == .serviceRequests311 })
        let permit = try #require(SampleData.items.first { $0.id.source == .buildingPermits2026 })
        let resolvedRequest = copy(request, status: .resolved)
        let coordinator = WatchedItemRefreshCoordinator(repositories: [
            StubWatchedRefreshRepository(source: .serviceRequests311, items: [resolvedRequest]),
            StubWatchedRefreshRepository(source: .buildingPermits2026, items: [])
        ])

        let result = try await coordinator.refresh([request, permit])

        #expect(result.transitions == [.init(previousStatus: request.status, item: resolvedRequest)])
        #expect(result.missingIDs == [permit.id])
        #expect(result.failedSources.isEmpty)
    }

    @Test func isolatesSourceFailuresAndDoesNotMarkTheirItemsMissing() async throws {
        let request = try #require(SampleData.items.first { $0.id.source == .serviceRequests311 })
        let permit = try #require(SampleData.items.first { $0.id.source == .buildingPermits2026 })
        let coordinator = WatchedItemRefreshCoordinator(repositories: [
            StubWatchedRefreshRepository(source: .serviceRequests311, items: [], shouldFail: true),
            StubWatchedRefreshRepository(source: .buildingPermits2026, items: [permit])
        ])

        let result = try await coordinator.refresh([request, permit])

        #expect(result.refreshedItems == [permit])
        #expect(result.missingIDs.isEmpty)
        #expect(result.failedSources == [.serviceRequests311])
    }

    @Test func suppressesAgeBasedNewToActiveTransition() async throws {
        let request = try #require(SampleData.items.first { $0.id.source == .serviceRequests311 })
        let newRequest = copy(request, status: .new)
        let activeRequest = copy(request, status: .active)
        let coordinator = WatchedItemRefreshCoordinator(repositories: [
            StubWatchedRefreshRepository(source: .serviceRequests311, items: [activeRequest])
        ])

        let result = try await coordinator.refresh([newRequest])

        #expect(result.refreshedItems == [activeRequest])
        #expect(result.transitions.isEmpty)
    }

    @Test func batchesIdentifiersPerSourceWithoutDuplicatingThem() async throws {
        let request = try #require(SampleData.items.first { $0.id.source == .serviceRequests311 })
        let repository = RecordingWatchedRefreshRepository(source: .serviceRequests311)
        let coordinator = WatchedItemRefreshCoordinator(
            repositories: [repository],
            batchSize: 2
        )
        let watched = (0..<5).map { index in
            PulseItem(
                id: .init(source: .serviceRequests311, sourceIdentifier: "request-\(index)"),
                category: request.category,
                subtype: request.subtype,
                title: request.title,
                summary: request.summary,
                status: request.status,
                openedAt: request.openedAt,
                updatedAt: request.updatedAt,
                closedAt: request.closedAt,
                coordinate: request.coordinate,
                address: request.address,
                wardOrNeighborhood: request.wardOrNeighborhood,
                responsibleAgency: request.responsibleAgency,
                sourceAttributes: request.sourceAttributes,
                sourceURL: request.sourceURL
            )
        }

        _ = try await coordinator.refresh(watched + [watched[0]])

        #expect(await repository.batches == [
            ["request-0", "request-1"],
            ["request-2", "request-3"],
            ["request-4"]
        ])
    }

    private func copy(_ item: PulseItem, status: PulseItem.Status) -> PulseItem {
        PulseItem(
            id: item.id, category: item.category, subtype: item.subtype, title: item.title,
            summary: item.summary, status: status, openedAt: item.openedAt, updatedAt: item.updatedAt,
            closedAt: item.closedAt, coordinate: item.coordinate, address: item.address,
            wardOrNeighborhood: item.wardOrNeighborhood, responsibleAgency: item.responsibleAgency,
            sourceAttributes: item.sourceAttributes, sourceURL: item.sourceURL
        )
    }
}

private struct StubWatchedRefreshRepository: WatchedItemRefreshRepositoryProtocol {
    let source: PulseItem.Source
    let items: [PulseItem]
    var shouldFail = false

    func items(withIdentifiers identifiers: [String]) async throws -> [PulseItem] {
        if shouldFail { throw TestRefreshError.expected }
        return items
    }
}

private enum TestRefreshError: Error { case expected }

private actor RecordingWatchedRefreshRepository: WatchedItemRefreshRepositoryProtocol {
    let source: PulseItem.Source
    private(set) var batches: [[String]] = []

    init(source: PulseItem.Source) { self.source = source }

    func items(withIdentifiers identifiers: [String]) -> [PulseItem] {
        batches.append(identifiers)
        return []
    }
}
