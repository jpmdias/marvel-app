import SwiftUI

struct HeroesListView: View {

    @ObservedObject var viewModel: HeroesListViewModel

    var body: some View {
        NavigationView {
            VStack {
                if viewModel.state == .loading {
                    ActivityIndicatorView()
                } else if viewModel.state == .failed {
                    ErrorRetryView(error: viewModel.error!) {
                        self.viewModel.fetchData()
                    }
                } else {
                    List {
                        SearchBarView(placeholder: "Search a Marvel character", text: $viewModel.query)
                            .listRowInsets(EdgeInsets(top: 0, leading: 8, bottom: 0, trailing: 8))
                        if viewModel.state == .loaded {
                            Section(header: Text("Characters")) {
                                ForEach(viewModel.characters) { character in
                                    NavigationLink(destination: HeroDetailsView()) {
                                        Text(character.name)
                                    }
                                }
                            }
                        } else if viewModel.state == .search {
                            Text("Search")
                        }
                    }
                }

            }
            .onAppear {
                self.viewModel.startObserve()
            }
            .navigationBarTitle("Marvel Heroes")
        }
    }
}

#if DEBUG
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        HeroesListView(viewModel: .init(repository: CharactersRepositoryImpl(provider: ServiceAPI.shared)))
    }
}
#endif
