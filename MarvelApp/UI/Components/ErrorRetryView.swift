import SwiftUI

struct ErrorRetryView: View {

    let contextError: Error?
    let retryAction: (() -> Void)

    var body: some View {
        Group {
            HStack {
                Spacer()
                VStack(spacing: 4) {
                    Text(contextError?.localizedDescription ?? "An error occured.").font(.headline)
                    Button(action: self.retryAction) {
                        Text("Retry")
                    }
                    .foregroundColor(Color.blue)
                    .buttonStyle(PlainButtonStyle())
                }
                Spacer()
            }
        }
    }
}

#if DEBUG
struct ErrorRetryView_Previews: PreviewProvider {
    static var previews: some View {
        ErrorRetryView(contextError: APIError.invalidURL, retryAction: {})
    }
}
#endif
