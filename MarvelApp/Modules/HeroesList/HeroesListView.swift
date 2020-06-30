import SwiftUI

struct HeroesListView: View {

    @ObservedObject var viewModel: HeroesListViewModel

    var body: some View {
        NavigationView {
            List {
                if viewModel.state == .loading {
                    ActivityIndicatorView()
                } else if viewModel.state == .failed {

                } else {
                    SearchBarView(placeholder: "Search a Marvel character", text: $viewModel.query)
                        .listRowInsets(EdgeInsets(top: 0, leading: 8, bottom: 0, trailing: 8))
                }

            }
            .navigationBarTitle("Marvel Heroes")
            .onAppear {
                self.viewModel.startObserve()
            }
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
