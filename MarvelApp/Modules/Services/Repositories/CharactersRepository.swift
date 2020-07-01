import Combine

protocol CharactersRepository {
    var characters: CurrentValueSubject<Set<Hero>, Never> { get }

    func fetch(onFailure: @escaping (Error) -> Void)
    func fetch(startingWith: String, onFailure: @escaping (Error) -> Void)
    func fetchDetails(withCharacterID id: Int, onFailure: @escaping (Error) -> Void)
}

final class CharactersRepositoryImpl: CharactersRepository {

    var characters: CurrentValueSubject<Set<Hero>, Never>

    private let provider: CharactersProvider
    private var offset: Int

    init(provider: CharactersProvider) {
        self.provider = provider
        self.offset = 0
        self.characters = .init([])
    }

    func fetch(onFailure: @escaping (Error) -> Void) {
        provider.getAllCharacters(offset: offset) { [weak self] in
            switch $0 {
                case .success(let response): self?.store(response: response)
                case .failure(let error): onFailure(error)
            }
        }
    }

    func fetch(startingWith value: String, onFailure: @escaping (Error) -> Void) {
        provider.getCharacters(nameStartsWith: value) { [weak self] in
            switch $0 {
                case .success(let response): self?.store(response: response)
                case .failure(let error): onFailure(error)
            }
        }
    }

    func fetchDetails(withCharacterID id: Int, onFailure: @escaping (Error) -> Void) {
        provider.getInformation(characterID: id) { [weak self] in
            switch $0 {
                case .success(let response): self?.store(response: response)
                case .failure(let error): onFailure(error)
            }
        }
    }

    private func store(response: CharactersResponse) {
        characters.value.formUnion(response.results)
        offset += response.count
    }
}
