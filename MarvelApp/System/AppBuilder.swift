import SwiftUI

enum AppBuilder {
    
    static func makeHeroesListView(container: DIContainer) -> some View {
        let viewModel = HeroesListViewModel(container: container)
        return HeroesListView(viewModel: viewModel)
    }
    
    static func makeHeroSearchView(container: DIContainer) -> some View {
        let viewModel = HeroSearchViewModel(container: container)
        return HeroSearchView(viewModel: viewModel)
    }
    
    static func makeHeroDetailsView(container: DIContainer, heroID: Int) -> some View {
        let viewModel = HeroDetailsViewModel(container: container, heroID: heroID)
        return HeroDetailsView(viewModel: viewModel)
    }
}
