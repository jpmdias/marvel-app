import SwiftUI
import Combine

final class HeroDetailsViewModel: ObservableObject {

    struct HeroDetails {
        let name: String
        let comics: [String]
        let events: [String]
        let stories: [String]
        let series: [String]
    }

    // Ideally this would have associated values
    // Swift UI currently doesn't allow "if let" (soon)
    // conditions on body variable.
    // And workarounds that use AnyView
    // reduces performance.
    enum ContentState {
        case loading
        case failed // failed(error)
        case loaded // loaded(hero)
    }

    @Published var state: ContentState
    @Published var heroDetails: HeroDetails?
    @Published var error: Error?
    @Published var isFavourite: Bool

    let container: DIContainer
    private let heroID: Int

    private var cancelBag = Set<AnyCancellable>()

    init(container: DIContainer, heroID: Int) {
        self.container = container
        self.heroID = heroID
        self.state = .loading
        self.heroDetails = nil
        self.isFavourite = false
    }

    func observe() {
        guard cancelBag.isEmpty else { return }

        container.favouritesRepository.favourites
            .map { $0.values.contains(self.heroID) }
            .sink { [weak self] value in self?.isFavourite = value }
            .store(in: &cancelBag)

        container.heroesRepository.heroes
            .sink { [weak self] _ in
                guard self?.heroDetails == nil && self?.state == .loading else { return }
                self?.buildHeroDetails()
            }
            .store(in: &cancelBag)
    }

    func toggleFavouriteHero() {
        guard let name = heroDetails?.name else { return }
        container.favouritesRepository.set(
            hero: (name, heroID),
            asFavourite: !isFavourite
        )
    }

    func buildHeroDetails() {
        guard
            let hero = container.heroesRepository.heroes.value.first(where: { $0.id == heroID })
        else {
            return fetchDetails()
        }
        
        heroDetails = HeroDetails(
            name: hero.name,
            comics: hero.comics.map(\.name).suffix(3),
            events: hero.events.map(\.name).suffix(3),
            stories: hero.stories.map(\.name).suffix(3),
            series: hero.series.map(\.name).suffix(3)
        )
        state = .loaded
    }

    private func fetchDetails() {
        state = .loading
        container.heroesRepository.fetchDetails(forCharacter: heroID) { [weak self] error in
            self?.error = error
            self?.state = .failed
        }
    }

}
