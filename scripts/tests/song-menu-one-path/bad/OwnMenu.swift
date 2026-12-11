import SwiftUI

struct OwnMenu: View {
    let song: MediaItem

    var body: some View {
        Text(song.title)
            .contextMenu {
                Button { AddToPlaylist.present([song]) } label: {
                    Label("Add to Playlist…", icon: "text.badge.plus")
                }
                Button { ShareKit.song(song) } label: {
                    Label("Share…", icon: "square.and.arrow.up")
                }
            }
    }
}
