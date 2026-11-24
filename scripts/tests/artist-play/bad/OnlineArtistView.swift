import SwiftUI

struct OnlineArtistView: View {
    var body: some View {
        Button { } label: {
            Image(systemName: "play.fill")
                .frame(width: 44, height: 44)
                .background(Color.pink, in: Circle())
        }
    }
}
