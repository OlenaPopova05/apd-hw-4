import Foundation

@MainActor
final class DiscoveryModel {
    enum State: Equatable {
        case idle
        case loading
        case loaded(Cat)
        case failed
    }

    private let service: CatService
    private(set) var state: State = .idle {
        didSet { onStateChange?(state) } // didSet -- Property Observer
    }
    var onStateChange: ((State) -> Void)?

    init(service: CatService) {
        self.service = service
    }

    func loadCat() async {
        guard state != .loading else { return }
        state = .loading
        do {
            let cat = try await service.nextCat(breedID: nil)
            state = .loaded(cat)
        } catch {
            state = .failed
        }
    }
}
