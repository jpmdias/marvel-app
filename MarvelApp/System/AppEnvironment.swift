import Foundation

struct AppEnvironment {
    let container: DIContainer
    
    static func build() -> AppEnvironment {
        let session = makeURLSession()
        let provider = ServiceAPI(session: session)
        let container = DIContainer(
            provider: provider,
            heroesRepository: HeroesRepositoryImpl(provider: provider),
            favouritesRepository: FavouriteHeroesRepositoryImpl()
        )
        return AppEnvironment(container: container)
    }
    
    private static func makeURLSession() -> URLSession {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 60
        configuration.timeoutIntervalForResource = 120
        configuration.waitsForConnectivity = true
        configuration.httpMaximumConnectionsPerHost = 5
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        configuration.urlCache = .shared
        return URLSession(configuration: configuration)
    }
}
