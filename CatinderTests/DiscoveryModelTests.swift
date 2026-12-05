import XCTest
@testable import Catinder

final class DiscoveryModelTests: XCTestCase {
    private func makeDefaults() -> UserDefaults {
        let suite = "DiscoveryModelTests." + UUID().uuidString
        addTeardownBlock { UserDefaults.standard.removePersistentDomain(forName: suite) }
        return UserDefaults(suiteName: suite)!
    }

    @MainActor
    func testOverlappingRequestsLoadOnlyOneCat() async {
        let model = DiscoveryModel(service: FixtureCatService(), defaults: makeDefaults())
        var states: [DiscoveryModel.State] = []
        model.onStateChange = { states.append($0) }

        async let firstRequest: Void = model.loadCat()
        async let secondRequest: Void = model.loadCat()
        _ = await (firstRequest, secondRequest)

        XCTAssertEqual(states, [.loading, .loaded(FixtureCatService.cats[0])])
        await model.loadCat()
        XCTAssertEqual(model.state, .loaded(FixtureCatService.cats[1]))
    }

    @MainActor
    func testRetryUsesSavedBreedOnNewLaunch() async {
        let defaults = makeDefaults()
        let firstLaunch = DiscoveryModel(service: FixtureCatService(), defaults: defaults)
        await firstLaunch.loadCat(selecting: .siamese)

        let relaunched = DiscoveryModel(service: FixtureCatService(failFirst: true), defaults: defaults)
        XCTAssertEqual(relaunched.selectedBreed, .siamese)
        await relaunched.loadCat()
        XCTAssertEqual(relaunched.state, .failed)
        await relaunched.loadCat()
        XCTAssertEqual(relaunched.state, .loaded(FixtureCatService.cats[1]))

        DiscoveryModel.resetBreed(in: defaults)
        let reset = DiscoveryModel(service: FixtureCatService(), defaults: defaults)
        XCTAssertEqual(reset.selectedBreed, .all)
    }
}
