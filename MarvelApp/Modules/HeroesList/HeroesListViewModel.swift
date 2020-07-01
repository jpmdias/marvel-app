import SwiftUI
import Combine

final class HeroesListViewModel: ObservableObject {

    // Ideally this would have associated values
    // Swift UI currently doesn't allow "if let" (soon)
    // conditions on body variable.
    // And workarounds that use AnyView
    // reduces performance
    enum ContentState {
        case loading
        case failed // failed(error)
        case loaded // loaded(characters)
        case fetchingMore
    }

    // State
    @Published var state: ContentState
    @Published var query: String
    @Published var characters: [Hero]
    @Published var error: Error?

    // Properties
    private let repository: CharactersRepository

    private var cancelBag = Set<AnyCancellable>()

    init(repository: CharactersRepository) {
        self.repository = repository
        self.state = .loading
        self.query = ""
        self.characters = []

        repository.characters
            .sink { [weak self] characters in
                guard let self = self else { return }
                self.characters = Array(characters).sorted(by: \.name)
                self.state = .loaded
            }
            .store(in: &cancelBag)

        fetchData()
    }

    func fetchData() {
        if characters.isEmpty {
            state = .loading
        } else {
            state = .fetchingMore
        }
        repository.fetch { [weak self] in
            guard let self = self else { return }
            if self.characters.isEmpty {
                self.state = .failed
                self.error = $0
            }
        }
    }

    func notifyLastRowAppeared() {
        guard state == .loaded else { return }
        fetchData()
    }
}
