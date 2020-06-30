import SwiftUI

struct ErrorRetryView: View {

    let error: Error
    let retryAction: (() -> Void)

    var body: some View {
        Group {
            HStack {
                Spacer()
                VStack(spacing: 4) {
                    Text(error.localizedDescription).font(.headline)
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
struct RetryView_Previews: PreviewProvider {
    static var previews: some View {
        ErrorRetryView(error: APIError.invalidURL, retryAction: {})
    }
}
#endif
