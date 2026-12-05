@MainActor
final class FavoritesStore {
    private(set) var cats: [Cat] = []

    func contains(id: String) -> Bool {
        cats.contains { $0.id == id }
    }

    func add(_ cat: Cat) {
        guard !contains(id: cat.id) else { return }
        cats.append(cat)
    }

    func remove(id: String) {
        cats.removeAll { $0.id == id }
    }
}
