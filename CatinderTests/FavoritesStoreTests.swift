import XCTest
@testable import Catinder

final class FavoritesStoreTests: XCTestCase {
    @MainActor
    func testDuplicatesAndRemovalPreserveInsertionOrder() {
        let store = FavoritesStore()
        let milo = FixtureCatService.cats[0]
        let luna = FixtureCatService.cats[1]
        let sameID = Cat(id: milo.id, breedID: "other", breedName: "Other", imageName: "cat")
        store.add(milo)
        store.add(luna)
        store.add(sameID)
        XCTAssertEqual(store.cats, [milo, luna])

        store.remove(id: milo.id)
        XCTAssertEqual(store.cats, [luna])
        store.add(milo)
        XCTAssertEqual(store.cats, [luna, milo])
    }
}
