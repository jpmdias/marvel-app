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

    var body: some View {
        VStack {
            if viewModel.state == .loading {
                loadingView
            } else if viewModel.state == .failed {
                failedView
            } else if viewModel.heroDetails != nil {
                List {
                    Section(header: Text("Comics")) {
                        ForEach(viewModel.heroDetails!.comics, id: \.self) { comic in
                            Text(comic)
                        }
                    }
                    Section(header: Text("Events")) {
                        ForEach(viewModel.heroDetails!.events, id: \.self) { event in
                            Text(event)
                        }
                    }
                    Section(header: Text("Stories")) {
                        ForEach(viewModel.heroDetails!.stories, id: \.self) { story in
                            Text(story)
                        }
                    }
                    Section(header: Text("Series")) {
                        ForEach(viewModel.heroDetails!.series, id: \.self) { serie in
                            Text(serie)
                        }
                    }
                }
            }
        }
        .navigationBarTitle(viewModel.heroDetails?.name ?? "")
        .onAppear {
            self.viewModel.observe()
        }
    }
}

#if DEBUG
struct HeroDetailsView_Previews: PreviewProvider {
    static var previews: some View {
        HeroDetailsView(viewModel: .init(heroID: 0, repository: HeroesRepositoryImpl.init(provider: ServiceAPI.shared)))
    }
}
#endif
