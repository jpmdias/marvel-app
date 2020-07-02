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
    @Published var isFavourite: Bool
    var heroDetails: HeroDetails?
    var error: Error?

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
        if heroDetails == nil {
            getHeroDetails()
        }

        guard cancelBag.isEmpty else { return }

        container.favouritesRepository.favourites
            .map { $0.values.contains(self.heroID) }
            .sink { [weak self] value in self?.isFavourite = value }
            .store(in: &cancelBag)
    }

    func toggleFavouriteHero() {
        guard let name = heroDetails?.name else { return }
        container.favouritesRepository.set(
            hero: (name, heroID),
            asFavourite: !isFavourite
        )
    }

    func getHeroDetails() {
        if
            let hero = container.heroesRepository.heroes.value
                .first(where: { $0.id == heroID })
        {
            heroDetails = buildDetails(for: hero)
            state = .loaded
        } else {
            fetchDetails()
        }
    }

    private func buildDetails(for hero: Hero) -> HeroDetails {
        HeroDetails(
            name: hero.name,
            comics: hero.comics.map(\.name).suffix(3),
            events: hero.events.map(\.name).suffix(3),
            stories: hero.stories.map(\.name).suffix(3),
            series: hero.series.map(\.name).suffix(3)
        )
    }

    private func fetchDetails() {
        state = .loading
        container.provider.getHeroDetails(characterID: heroID) { [weak self] result in
            switch result {
                case .success(let response):
                    self?.heroDetails = self?.buildDetails(for: response.results[0])
                    self?.state = .loaded
                case .failure(let error):
                    self?.error = error
                    self?.state = .failed
            }
        }
    }

}
