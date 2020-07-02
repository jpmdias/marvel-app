import Foundation
import Combine

protocol HeroesInformationProvider {
    func getAllHeroes(offset: Int, completion: @escaping (Result<HeroesResponse, Error>) -> Void)
    func getHeroes(nameStartsWith query: String, completion: @escaping (Result<HeroesResponse, Error>) -> Void)
    func getHeroDetails(characterID id: Int, completion: @escaping (Result<HeroesResponse, Error>) -> Void)
}

extension ServiceAPI: HeroesInformationProvider {
    
    func getAllHeroes(offset: Int, completion: @escaping (Result<HeroesResponse, Error>) -> Void) {
        get(path: "characters", params: ["offset": String(offset), "limit": "15"], completion: completion)
    }
    
    func getHeroes(nameStartsWith query: String, completion: @escaping (Result<HeroesResponse, Error>) -> Void) {
        get(path: "characters", params: ["limit": "100", "nameStartsWith": query], completion: completion)
    }
    
    func getHeroDetails(characterID id: Int, completion: @escaping (Result<HeroesResponse, Error>) -> Void) {
        get(path: "characters/\(id)", completion: completion)
    }
}
