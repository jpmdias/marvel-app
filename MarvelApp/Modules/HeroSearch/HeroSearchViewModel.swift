import SwiftUI
import Combine

final class HeroSearchViewModel: ObservableObject {

    // Ideally this would have associated values
    // Swift UI currently doesn't allow "if let" (soon)
    // conditions on body variable.
    // And workarounds that use AnyView
    // reduces performance.
    enum ContentState {
        case empty
        case loading
        case failed // failed(error)
        case loaded // loaded(results)
    }

    @Published var state: ContentState
    @Published var query: String
    var error: Error?
    var results: [Hero]?

    let container: DIContainer

    private var cancelBag = Set<AnyCancellable>()

    init(container: DIContainer) {
        self.container = container
        self.query = ""
        self.results = nil
        self.state = .empty
    }

    func observe() {
        guard cancelBag.isEmpty else { return }
        
        $query
            .throttle(for: 0.5, scheduler: DispatchQueue.main, latest: true)
            .sink { [weak self] in self?.search(query: $0) }
            .store(in: &cancelBag)
    }

    func search(query: String) {
        guard !query.isEmpty else {
            results = nil
            state = .empty
            return
        }
        state = .loading
        container.provider.getHeroes(nameStartsWith: query) { [weak self] result in
            switch result {
                case .success(let response):
                    self?.results = response.results
                    self?.state = .loaded
                case .failure(let error):
                    self?.error = error
                    self?.state = .failed
            }
        }
    }
}
