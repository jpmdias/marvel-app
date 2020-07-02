import SwiftUI
import Combine

struct DIContainer: EnvironmentKey {
    
    let provider: HeroesInformationProvider
    let heroesRepository: HeroesRepository
    let favouritesRepository: FavouriteHeroesRepository
    
    static var defaultValue: DIContainer { Self.stub }
    
    static var stub: DIContainer {
        let stubProvider = HeroesInformationProviderStub()
        return DIContainer(
            provider: stubProvider,
            heroesRepository: HeroesRepositoryImpl(provider: stubProvider),
            favouritesRepository: FavouriteHeroesRepositoryImpl()
        )
    }
}
