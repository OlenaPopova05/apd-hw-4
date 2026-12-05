import Foundation

@MainActor
final class FavoritesStore {
    private static let storageKey = "favorites.cats"
    private let defaults: UserDefaults // apple local storage for small amount of data in key value pair format
    private(set) var cats: [Cat] = []

    init(defaults: UserDefaults = .standard, reset: Bool = false) {
        self.defaults = defaults
        if reset {
            save([])
        } else if let data = defaults.data(forKey: Self.storageKey),
                  let savedCats = try? JSONDecoder().decode([Cat].self, from: data) {
            cats = savedCats
        }
    }

    func contains(id: String) -> Bool {
        cats.contains { $0.id == id }
    }

    func add(_ cat: Cat) {
        guard !contains(id: cat.id) else { return }
        save(cats + [cat])
    }

    func remove(id: String) {
        save(cats.filter { $0.id != id })
    }

    private func save(_ updatedCats: [Cat]) {
        do {
            let data = try JSONEncoder().encode(updatedCats)
            defaults.set(data, forKey: Self.storageKey)
            cats = updatedCats
        } catch {
            assertionFailure("Could not encode favorites: \(error)")
        }
    }
}
