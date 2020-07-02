import SwiftUI

struct HeroDetailsView: View {

    @ObservedObject private(set) var viewModel: HeroDetailsViewModel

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
                self.viewModel.buildHeroDetails()
            }
            Spacer()
        }
    }

    var favouriteButton: some View {
        Group {
            if viewModel.state == .loaded {
                Button(action: {
                    self.viewModel.toggleFavouriteHero()
                }) {
                    Image(systemName: viewModel.isFavourite ? "star.fill" : "star")
                }
            } else {
                EmptyView()
            }
        }
    }

    var body: some View {
        VStack {
            if viewModel.state == .loading {
                loadingView
            } else if viewModel.state == .failed {
                failedView
            } else if viewModel.heroDetails != nil {
                List {
                    presentSection(viewModel.heroDetails!.comics, title: "Comics")
                    presentSection(viewModel.heroDetails!.events, title: "Events")
                    presentSection(viewModel.heroDetails!.stories, title: "Stories")
                    presentSection(viewModel.heroDetails!.series, title: "Series")
                }
            }
        }
        .navigationBarTitle(viewModel.heroDetails?.name ?? "")
        .navigationBarItems(trailing: favouriteButton)
        .onAppear {
            self.viewModel.observe()
        }
    }

    func presentSection(_ data: [String], title: String) -> some View {
        Section(header: Text(title)) {
            if data.isEmpty {
                Text("No entries found.")
            } else {
                ForEach(data, id: \.self) { serie in
                    Text(serie)
                }
            }
        }
    }
}

#if DEBUG
struct HeroDetailsView_Previews: PreviewProvider {
    static var previews: some View {
        AppBuilder.makeHeroDetailsView(container: .stub, heroID: 1011334)
    }
}
#endif
