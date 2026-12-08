import SwiftUI

struct OnlineAlbumView: View {
    var body: some View {
        Button("Shuffle") { StartPlayback.album([], shuffled: true) }
    }
}
