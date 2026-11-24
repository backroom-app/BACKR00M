import SwiftUI

struct Folder: View {
    var body: some View {
        List {
            ListActionSection {
                AlbumActionRow(hasThird: false, onPlay: {}, onShuffle: {}) { EmptyView() }
            }
        }
    }
}
