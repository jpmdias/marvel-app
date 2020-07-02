import SwiftUI
import Combine

final class HeroesListViewModel: ObservableObject {

    struct Favourites: Identifiable {
        let name: String
        let id: Int
    }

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
    @Published var favourites: [Favourites]
    var heroes: [Hero]
    var error: Error?

    let container: DIContainer

    private var cancelBag = Set<AnyCancellable>()

    init(container: DIContainer) {
        self.container = container
        self.state = .loading
        self.heroes = []
        self.favourites = []

        fetchData()
    }

    func observe() {
        self.favourites = container.favouritesRepository.favourites.value
            .map { name, id in Favourites(name: name, id: id) }
            .sorted(by: \.name)

        guard cancelBag.isEmpty else { return }

        container.heroesRepository.heroes
            .dropFirst()
            .sink { [weak self] heroes in
                guard let self = self else { return }
                self.heroes = Array(heroes).sorted(by: \.name)
                self.state = .loaded
            }
            .store(in: &cancelBag)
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
                self.error = $0
                self.state = .failed
            }
        }
    }

    func notifyLastRowAppeared() {
        guard state == .loaded else { return }
        fetchData()
    }
}
