import XCTest
@testable import MarvelApp

final class HeroesListViewModelTests: XCTestCase {

    private var container: DIContainer!
    private var viewModel: HeroesListViewModel!

    override func setUp() {
        container = .stub
        viewModel = HeroesListViewModel(container: container)
    }

    func test_whenDataIsFetched_stateUpdatesToLoaded() {
        // Given
        viewModel.state = .loading
        viewModel.heroes = []

        // When
        viewModel.observe()
        viewModel.fetchData()

        // Then
        XCTAssertEqual(viewModel.state, .loaded)
        XCTAssertEqual(viewModel.heroes.isEmpty, false)
    }
}
