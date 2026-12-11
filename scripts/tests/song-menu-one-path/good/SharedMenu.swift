import SwiftUI

struct SharedMenu: View {
    let song: MediaItem

    var body: some View {
        Text(song.title)
            .songMenu(song)
    }
}
