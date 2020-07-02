import SwiftUI

struct HeroesListView: View {

    @ObservedObject private(set) var viewModel: HeroesListViewModel

    var body: some View {
        NavigationView {
            VStack {
                if viewModel.state == .loading {
                    loadingView
                } else if viewModel.state == .failed {
                    failedView
                } else {
                    List {
                        if !viewModel.favourites.isEmpty {
                            favouritesView
                        }
                        charactersView
                    }
                }
            }
            .navigationBarTitle("Marvel Heroes")
            .navigationBarItems(trailing: searchButton)
            .onAppear {
                self.viewModel.observe()
            }
        }
    }

    var loadingView: some View {
        ActivityIndicatorView()
    }

    var failedView: some View {
        ErrorRetryView(contextError: viewModel.error) {
            self.viewModel.fetchData()
        }
    }

    var fetchingMoreView: some View {
        HStack {
            Spacer()
            ActivityIndicatorView()
            Spacer()
        }
    }

    var favouritesView: some View {
        Section(header: Text("Favourites")) {
            ForEach(viewModel.favourites) { favourite in
                NavigationLink(
                    destination: LazyView(AppBuilder.makeHeroDetailsView(
                        container: self.viewModel.container,
                        heroID: favourite.id
                    ))
                ) {
                    Text(favourite.name)
                }
            }
        }
    }

    var charactersView: some View {
        Section(header:
            Text("Characters"),
                footer:
            Group {
                if viewModel.state == .fetchingMore {
                    fetchingMoreView
                }
            }
        ) {
            ForEach(viewModel.heroes) { hero in
                NavigationLink(
                    destination: LazyView(AppBuilder.makeHeroDetailsView(
                        container: self.viewModel.container,
                        heroID: hero.id))
                ) {
                    Text(hero.name)
                }
                .onAppear {
                    if self.viewModel.heroes.last?.id == hero.id {
                        self.viewModel.notifyLastRowAppeared()
                    }
                }
            }
        }
    }

    var searchButton: some View {
        NavigationLink(destination: LazyView(AppBuilder.makeHeroSearchView(container: self.viewModel.container))) {
            Image(systemName: "magnifyingglass")
                .imageScale(.large)
        }
    }
}

#if DEBUG
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        AppBuilder.makeHeroesListView(container: .stub)
    }
}
#endif
