
import XCTest
@testable import Catinder

final class FavoritesStoreTests: XCTestCase {

    private func makeDefaults() -> (UserDefaults, String) {
        let suite = "FavoritesStoreTests." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        return (defaults, suite)
    }

    @MainActor
    func testDuplicatesAndRemovalPreserveInsertionOrder() async {
        let (defaults, suite) = makeDefaults()

        defer {
            defaults.removePersistentDomain(forName: suite)
        }

        let store = FavoritesStore(defaults: defaults)
        let milo = FixtureCatService.cats[0]
        let luna = FixtureCatService.cats[1]

        let sameID = Cat(
            id: milo.id,
            breedID: "other",
            breedName: "Other",
            imageName: "cat"
        )

        store.add(milo)
        store.add(luna)
        store.add(sameID)

        XCTAssertEqual(store.cats, [milo, luna])

        store.remove(id: milo.id)
        XCTAssertEqual(store.cats, [luna])

        store.add(milo)
        XCTAssertEqual(store.cats, [luna, milo])
    }

    @MainActor
    func testRelaunchRestoresFullCatsInSavedOrderAndKeepsRemovals() async {
        let (defaults, suite) = makeDefaults()

        defer {
            defaults.removePersistentDomain(forName: suite)
        }

        let store = FavoritesStore(defaults: defaults)

        let cat = Cat(
            id: "iris",
            breedID: "ragdoll",
            breedName: "Ragdoll",
            imageName: "pawprint.fill"
        )

        let milo = FixtureCatService.cats[0]

        store.add(cat)
        store.add(milo)

        let restored = FavoritesStore(defaults: defaults)
        XCTAssertEqual(restored.cats, [cat, milo])

        restored.remove(id: milo.id)

        XCTAssertEqual(
            FavoritesStore(defaults: defaults).cats,
            [cat]
        )
    }

    @MainActor
    func testResetClearsSavedFavoritesAcrossLaunches() async {
        let (defaults, suite) = makeDefaults()

        defer {
            defaults.removePersistentDomain(forName: suite)
        }

        FavoritesStore(defaults: defaults)
            .add(FixtureCatService.cats[0])

        XCTAssertTrue(
            FavoritesStore(defaults: defaults, reset: true)
                .cats.isEmpty
        )

        XCTAssertTrue(
            FavoritesStore(defaults: defaults).cats.isEmpty
        )
    }
}
