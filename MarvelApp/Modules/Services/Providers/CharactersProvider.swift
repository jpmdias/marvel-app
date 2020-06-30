import Foundation
import Combine

protocol CharactersProvider {
    func getAllCharacters(offset: Int, completion: @escaping (Result<CharactersResponse, Error>) -> Void)
    func getCharacters(nameStartsWith query: String, completion: @escaping (Result<CharactersResponse, Error>) -> Void)
    func getInformation(characterID id: Int, completion: @escaping (Result<CharactersResponse, Error>) -> Void)
}

extension ServiceAPI: CharactersProvider {

    func getAllCharacters(offset: Int, completion: @escaping (Result<CharactersResponse, Error>) -> Void) {
        get(path: "characters", params: ["offset": String(offset), "limit": "15"], completion: completion)
    }

    func getCharacters(nameStartsWith query: String, completion: @escaping (Result<CharactersResponse, Error>) -> Void) {
        get(path: "characters", params: ["limit": "100", "nameStartsWith": query], completion: completion)
    }

    func getInformation(characterID id: Int, completion: @escaping (Result<CharactersResponse, Error>) -> Void) {
         get(path: "characters/\(id)", completion: completion)
    }
}
