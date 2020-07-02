import XCTest
@testable import MarvelApp

final class HeroDetailsViewModelTests: XCTestCase {

    private var provider: HeroesInformationProviderMock!
    private var container: DIContainer!
    private var viewModel: HeroDetailsViewModel!

    override func setUp() {
        provider = HeroesInformationProviderMock()
        container = DIContainer(
            provider: provider,
            heroesRepository: DIContainer.stub.heroesRepository,
            favouritesRepository: DIContainer.stub.favouritesRepository
        )
        viewModel = HeroDetailsViewModel(container: container, heroID: 0)
    }

    func test_whenHeroIsNotRetrieved_MakesRequest() {
        // Given
        container.heroesRepository.fetch { _ in }
        viewModel.state = .loading
        viewModel.heroDetails = nil

        // When
        viewModel.observe()

        // Then
        XCTAssertEqual(provider.didCallHeroDetails, true)
        XCTAssertEqual(viewModel.state, .loaded)
        XCTAssertNotNil(viewModel.heroDetails)
    }

    func test_whenHeroIsRetrieved_SkipsRequest() {
        // Given
        container.heroesRepository.fetch { _ in }
        viewModel = HeroDetailsViewModel(container: container, heroID: 1011334)
        viewModel.state = .loading
        viewModel.heroDetails = nil

        // When
        viewModel.observe()

        // Then
        XCTAssertEqual(provider.didCallHeroDetails, false)
        XCTAssertEqual(viewModel.state, .loaded)
        XCTAssertNotNil(viewModel.heroDetails)
    }

    func test_whenFavouriteActionIsCalled_UpdatesHeroToFavourite() {
        // Given
        container.heroesRepository.fetch { _ in }
        container.favouritesRepository.set(hero: ("3-D Man", 1011334), asFavourite: true)

        viewModel = HeroDetailsViewModel(container: container, heroID: 1011334)
        viewModel.state = .loading
        viewModel.heroDetails = nil

        // When
        viewModel.observe()
        let isFavourite = viewModel.isFavourite
        viewModel.toggleFavouriteHero()

        // Then
        XCTAssertEqual(isFavourite, true)
        XCTAssertEqual(viewModel.isFavourite, false)
        XCTAssertNotNil(viewModel.heroDetails)
    }
}

private class HeroesInformationProviderMock: HeroesInformationProvider {

    var didCallHeroDetails = false

    func getAllHeroes(offset: Int, completion: @escaping (Result<HeroesResponse, Error>) -> Void) {
        completion(.success(HeroesResponse.stub(resourceName: "characters_response")))
    }

    func getHeroes(nameStartsWith query: String, completion: @escaping (Result<HeroesResponse, Error>) -> Void) {
        completion(.success(HeroesResponse.stub(resourceName: "characters_search")))
    }

    func getHeroDetails(characterID id: Int, completion: @escaping (Result<HeroesResponse, Error>) -> Void) {
        didCallHeroDetails = true
        return completion(.success(HeroesResponse(count: 1, results: [Hero(id: id, name: "", comics: [], events: [], stories: [], series: [])])))
    }
}
