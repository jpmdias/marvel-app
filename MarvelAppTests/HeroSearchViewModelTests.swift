import XCTest
@testable import MarvelApp

final class HeroSearchViewModelTests: XCTestCase {

    private var container: DIContainer!
    private var viewModel: HeroSearchViewModel!

    override func setUp() {
        container = .stub
        viewModel = HeroSearchViewModel(container: container)
    }

    func test_whenQueryIsEmpty_StateUpdatesToEmpty() {
        // Given
        viewModel.state = .loading

        // When
        viewModel.search(query: "")

        // Then
        XCTAssertEqual(viewModel.state, .empty)
        XCTAssertEqual(viewModel.results, nil)
    }

    func test_whenResultsAreShown_stateUpdatesToLoaded() {
        // Given
        viewModel.state = .empty
        viewModel.results = nil

        // When
        viewModel.search(query: "Something")

        // Then
        XCTAssertEqual(viewModel.state, .loaded)
        XCTAssertNotNil(viewModel.results)
    }

    func test_whenQueryIsCleared_stateUpdatesToEmpty() {
        // Given
        viewModel.state = .empty
        viewModel.results = nil

        // When
        viewModel.search(query: "Something")
        viewModel.search(query: "")

        // Then
        XCTAssertEqual(viewModel.state, .empty)
        XCTAssertNil(viewModel.results)
    }

}
