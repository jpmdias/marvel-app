import SwiftUI
import Combine

final class HeroesListViewModel: ObservableObject {

    enum ContentState {
        case loading
        case failed
        case loaded
        case search
    }

    // State
    @Published var state: ContentState
    @Published var query: String
    @Published var characters: [Hero]
    @Published var error: Error?
    @Published var results: [Hero]?

    // Properties
    let repository: CharactersRepository
    private var subscriptionToken: AnyCancellable?

    deinit {
        subscriptionToken?.cancel()
        subscriptionToken = nil
    }

    init(repository: CharactersRepository) {
        self.repository = repository
        self.state = .loading
        self.query = ""
        self.characters = []
        self.results = nil

        repository.characters
            .sink { [weak self] characters in
                guard let self = self else { return }
                self.characters = Array(characters).sorted(by: \.name)
                if self.state == .search {
                    self.search(query: self.query)
                } else {
                    self.state = .loaded
                }
            }

        fetchData()
    }

    func fetchData() {
        if self.characters.isEmpty {
            self.state = .loading
        }
        repository.fetch { [weak self] in
            guard let self = self else { return }
            if self.characters.isEmpty {
                self.state = .failed
                self.error = $0
            }
        }
    }

    func search(query: String) {
        guard !query.isEmpty else {
            state = .loaded
            results = nil
            return
        }

        state = .search
        repository.fetch(startingWith: query) { _ in }
        results = characters.filter { $0.name.starts(with: query) }
    }

    func startObserve() {
        guard subscriptionToken == nil else { return }

        subscriptionToken = $query
            .throttle(for: 1, scheduler: DispatchQueue.main, latest: true)
            .sink { [weak self] in self?.search(query: $0) }
    }
}
