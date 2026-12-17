import SwiftUI

struct OrangeLine: View {
    @State private var playError: String?

    var body: some View {
        VStack {
            if let playError {
                Text(playError)
                    .font(.footnote).foregroundStyle(.orange)
            }
            Text("Songs")
        }
    }
}
