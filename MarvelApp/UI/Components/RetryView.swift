import SwiftUI

struct ErrorRetryView: View {
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
    }
}

#if DEBUG
struct RetryView_Previews: PreviewProvider {
    static var previews: some View {
        ErrorRetryView()
    }
}
#endif
