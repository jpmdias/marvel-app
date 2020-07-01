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
    @Published var error: Error?
    @Published var results: [Hero]?

    let provider: HeroesInformationProvider

    private var subscriptionToken: AnyCancellable?

    deinit {
        subscriptionToken?.cancel()
        subscriptionToken = nil
    }

    init(provider: HeroesInformationProvider) {
        self.provider = provider
        self.state = .empty
        self.query = ""
        self.results = nil
    }

    func observe() {
        subscriptionToken = $query
            .throttle(for: 1, scheduler: DispatchQueue.main, latest: true)
            .sink { [weak self] in self?.search(query: $0) }
    }

    func search(query: String) {
        guard !query.isEmpty else {
            state = .empty
            results = nil
            return
        }

        state = .loading
        provider.getHeroes(nameStartsWith: query) { [weak self] result in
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
