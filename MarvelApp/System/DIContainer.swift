import SwiftUI
import Combine

final class DIContainer: EnvironmentKey {

    let provider: ServiceAPI
    let heroesRepository: HeroesRepository
    let favouritesRepository: FavouriteHeroesRepository

    init(
        provider: ServiceAPI,
        heroesRepository: HeroesRepository,
        favouritesRepository: FavouriteHeroesRepository
    ) {
        self.provider = provider
        self.heroesRepository = heroesRepository
        self.favouritesRepository = favouritesRepository
    }

    static var defaultValue: DIContainer { Self.stub }

    static var stub: DIContainer {
        let stubProvider = HeroesInformationProviderStub()
        return DIContainer(
            provider: ServiceAPI(session: URLSession.shared),
            heroesRepository: HeroesRepositoryImpl(provider: stubProvider),
            favouritesRepository: FavouriteHeroesRepositoryImpl()
        )
    }
}
