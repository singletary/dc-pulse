import CoreLocation
import MapKit
import Testing
@testable import DCPulse

@MainActor
struct PulseMapViewModelTests {
    @Test func centerUpdatesRegionAndCommandIdentity() throws {
        let coordinate = try #require(PulseItem.Coordinate(latitude: 38.9000, longitude: -77.0300))
        let viewModel = PulseMapViewModel()
        let initialRequest = viewModel.centerRequestID

        viewModel.center(on: coordinate, radius: .quarterMile)

        #expect(viewModel.centerRequestID == initialRequest + 1)
        #expect(viewModel.region.center.latitude == coordinate.latitude)
        #expect(viewModel.region.center.longitude == coordinate.longitude)
        #expect(viewModel.region.span.latitudeDelta == 0.012)
    }

    @Test func largerRadiusUsesWiderRegion() throws {
        let coordinate = try #require(PulseItem.Coordinate(latitude: 38.9000, longitude: -77.0300))
        let viewModel = PulseMapViewModel()
        viewModel.center(on: coordinate, radius: .oneMile)
        #expect(viewModel.region.span.latitudeDelta == 0.04)
    }

    @Test func mapStatusKeepsNormalRefreshStateConcise() {
        let refreshedAt = Date(timeIntervalSince1970: 1_800_000_000)

        #expect(
            MapStatusPresentation(
                isUpdating: false,
                completedUnits: 0,
                totalUnits: 0,
                warning: nil,
                lastUpdated: refreshedAt
            ) == .refreshed(refreshedAt, warning: nil)
        )
        #expect(
            MapStatusPresentation(
                isUpdating: true,
                completedUnits: 1,
                totalUnits: 2,
                warning: nil,
                lastUpdated: refreshedAt
            ) == .updating(
                lastUpdated: refreshedAt,
                completedUnits: 1,
                totalUnits: 2,
                warning: nil
            )
        )
    }

    @Test func mapStatusShowsErrorsAndInitialLoadingOnlyWhenNeeded() {
        let refreshedAt = Date(timeIntervalSince1970: 1_800_000_000)
        #expect(
            MapStatusPresentation(
                isUpdating: false,
                completedUnits: 0,
                totalUnits: 0,
                warning: "DC 311 could not update.",
                lastUpdated: refreshedAt
            ) == .refreshed(refreshedAt, warning: "DC 311 could not update.")
        )
        #expect(
            MapStatusPresentation(
                isUpdating: true,
                completedUnits: 0,
                totalUnits: 0,
                warning: nil,
                lastUpdated: nil
            ) == .updating(
                lastUpdated: nil,
                completedUnits: 0,
                totalUnits: 0,
                warning: nil
            )
        )
        #expect(
            MapStatusPresentation(
                isUpdating: false,
                completedUnits: 0,
                totalUnits: 0,
                warning: nil,
                lastUpdated: nil
            ) == .hidden
        )
    }
}
