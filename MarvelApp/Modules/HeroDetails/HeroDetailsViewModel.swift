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

    private let repository: HeroesRepository
    private let heroID: Int

    private var cancelBag = Set<AnyCancellable>()

    init(heroID: Int, repository: HeroesRepository) {
        self.heroID = heroID
        self.repository = repository
        self.state = .loading
        self.heroDetails = nil
    }

    func observe() {
        repository.heroes
            .sink { [weak self] _ in
                guard self?.heroDetails == nil && self?.state == .loading else { return }
                self?.buildHeroDetails()
            }
            .store(in: &cancelBag)
    }

    func buildHeroDetails() {
        guard let hero = repository.heroes.value.first(where: { $0.id == heroID }) else {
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
        repository.fetchDetails(forCharacter: heroID) { [weak self] error in
            self?.error = error
            self?.state = .failed
        }
    }

}
