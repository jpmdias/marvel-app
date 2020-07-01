import Combine

protocol HeroesRepository {
    var heroes: CurrentValueSubject<Set<Hero>, Never> { get }

    func fetch(onFailure: @escaping (Error) -> Void)
    func fetchDetails(forCharacter id: Int, onFailure: @escaping (Error) -> Void)
}

final class HeroesRepositoryImpl: HeroesRepository {

    var heroes: CurrentValueSubject<Set<Hero>, Never>

    private let provider: HeroesInformationProvider
    private var offset: Int

    init(provider: HeroesInformationProvider) {
        self.provider = provider
        self.offset = 0
        self.heroes = .init([])
    }

    func fetch(onFailure: @escaping (Error) -> Void) {
        provider.getAllHeroes(offset: offset) { [weak self] in
            switch $0 {
                case .success(let response): self?.store(response: response)
                case .failure(let error): onFailure(error)
            }
        }
    }

    func fetchDetails(forCharacter id: Int, onFailure: @escaping (Error) -> Void) {
        provider.getHeroDetails(characterID: id) { [weak self] in
            switch $0 {
                case .success(let response): self?.store(response: response)
                case .failure(let error): onFailure(error)
            }
        }
    }

    private func store(response: HeroesResponse) {
        heroes.value.formUnion(response.results)
        offset += response.count
    }
}
