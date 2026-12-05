import Foundation

enum BreedFilter: String, CaseIterable {
    case all, tabby, siamese

    var breedID: String? { self == .all ? nil : rawValue }
}

@MainActor
final class DiscoveryModel {
    enum State: Equatable {
        case idle
        case loading
        case loaded(Cat)
        case failed
    }

    private let service: CatService
    private static let filterKey = "discovery.breed"
    private let defaults: UserDefaults
    private(set) var selectedBreed: BreedFilter
    private(set) var state: State = .idle {
        didSet { onStateChange?(state) } // didSet -- Property Observer
    }
    var onStateChange: ((State) -> Void)?

    init(service: CatService, defaults: UserDefaults = .standard) {
        self.service = service
        self.defaults = defaults
        selectedBreed = defaults.string(forKey: Self.filterKey).flatMap(BreedFilter.init(rawValue:)) ?? .all
    }

    static func resetBreed(in defaults: UserDefaults = .standard) {
        defaults.set(BreedFilter.all.rawValue, forKey: filterKey)
    }

    func loadCat(selecting breed: BreedFilter? = nil) async {
        guard state != .loading else { return }
        if let breed {
            selectedBreed = breed
            defaults.set(breed.rawValue, forKey: Self.filterKey)
        }
        state = .loading
        do {
            let cat = try await service.nextCat(breedID: selectedBreed.breedID)
            state = .loaded(cat)
        } catch {
            state = .failed
        }
    }
}
