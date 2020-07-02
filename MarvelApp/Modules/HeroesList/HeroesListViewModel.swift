import SwiftUI
import Combine

final class HeroesListViewModel: ObservableObject {

    // Ideally this would have associated values
    // Swift UI currently doesn't allow "if let" (soon)
    // conditions on body variable.
    // And workarounds that use AnyView
    // reduces performance.
    enum ContentState {
        case loading
        case failed // failed(error)
        case loaded // loaded(characters)
        case fetchingMore
    }

    @Published var state: ContentState
    @Published var query: String
    @Published var heroes: [Hero]
    @Published var error: Error?

    let container: DIContainer

    private var cancelBag = Set<AnyCancellable>()

    init(container: DIContainer) {
        self.container = container
        self.state = .loading
        self.query = ""
        self.heroes = []

        container.heroesRepository.heroes
            .sink { [weak self] heroes in
                guard let self = self else { return }
                self.heroes = Array(heroes).sorted(by: \.name)
                self.state = .loaded
            }
            .store(in: &cancelBag)

        fetchData()
    }

    func fetchData() {
        if heroes.isEmpty {
            state = .loading
        } else {
            state = .fetchingMore
        }
        container.heroesRepository.fetch { [weak self] in
            guard let self = self else { return }
            if self.heroes.isEmpty {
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
