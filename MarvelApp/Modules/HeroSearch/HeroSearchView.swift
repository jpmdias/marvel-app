import SwiftUI

struct HeroSearchView: View {

    @ObservedObject private(set) var viewModel: HeroSearchViewModel

    var loadingView: some View {
        Group {
            Spacer()
            ActivityIndicatorView()
            Spacer()
        }
    }

    var failedView: some View {
        Group {
            Spacer()
            ErrorRetryView(contextError: viewModel.error) {
                self.viewModel.search(query: self.viewModel.query)
            }
            Spacer()
        }
    }

    var body: some View {
        VStack {
            SearchBarView(placeholder: "Search a Marvel character", text: $viewModel.query)
            if viewModel.state == .loading {
                loadingView
            } else if viewModel.state == .failed {
                failedView
            } else {
                List {
                    if viewModel.results != nil {
                        if viewModel.results!.isEmpty {
                            Text("No results found")
                        } else {
                            ForEach(viewModel.results!) { character in
                                NavigationLink(destination: HeroDetailsView()) {
                                    Text(character.name)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationBarTitle("Search")
    }
}

#if DEBUG
struct HeroesSearchView_Previews: PreviewProvider {
    static var previews: some View {
        HeroSearchView(viewModel: .init(provider: ServiceAPI.shared))
    }
}
#endif
