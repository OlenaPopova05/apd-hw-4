import XCTest
@testable import Catinder

final class DiscoveryModelTests: XCTestCase {
    @MainActor
    func testOverlappingRequestsLoadOnlyOneCat() async {
        let model = DiscoveryModel(service: FixtureCatService())
        var states: [DiscoveryModel.State] = []
        model.onStateChange = { states.append($0) }

        async let firstRequest: Void = model.loadCat()
        async let secondRequest: Void = model.loadCat()
        _ = await (firstRequest, secondRequest)

        XCTAssertEqual(states, [.loading, .loaded(FixtureCatService.cats[0])])
        await model.loadCat()
        XCTAssertEqual(model.state, .loaded(FixtureCatService.cats[1]))
    }
}
