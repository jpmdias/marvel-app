struct HeroesInformationProviderStub: HeroesInformationProvider {
    
    func getAllHeroes(offset: Int, completion: @escaping (Result<HeroesResponse, Error>) -> Void) {
        completion(.success(HeroesResponse.stub(resourceName: "characters_response")))
    }
    
    func getHeroes(nameStartsWith query: String, completion: @escaping (Result<HeroesResponse, Error>) -> Void) {
        completion(.success(HeroesResponse.stub(resourceName: "characters_search")))
    }
    
    func getHeroDetails(characterID id: Int, completion: @escaping (Result<HeroesResponse, Error>) -> Void) {
        completion(.success(HeroesResponse.stub(resourceName: "character_details")))
    }
}
