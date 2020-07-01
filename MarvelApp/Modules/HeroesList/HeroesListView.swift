import SwiftUI

struct HeroesListView: View {

    @ObservedObject private(set) var viewModel: HeroesListViewModel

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

    var searchButton: some View {
        NavigationLink(destination: HeroSearchView(viewModel: .init(provider: ServiceAPI.shared))) {
            Image(systemName: "magnifyingglass")
                .imageScale(.large)
        }
    }

    var body: some View {
        NavigationView {
            VStack {
                if viewModel.state == .loading {
                    loadingView
                } else if viewModel.state == .failed {
                    failedView
                } else {
                    List {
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
                                NavigationLink(destination: HeroDetailsView(viewModel: .init(heroID: hero.id, repository: HeroesRepositoryImpl(provider: ServiceAPI.shared)))) {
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
                }

            }
            .navigationBarTitle("Marvel Heroes")
            .navigationBarItems(trailing: searchButton)
        }
    }
}

#if DEBUG
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        HeroesListView(
            viewModel: .init(
                repository: HeroesRepositoryImpl(
                    provider: ServiceAPI.shared
                )
            )
        )
    }
}
#endif
