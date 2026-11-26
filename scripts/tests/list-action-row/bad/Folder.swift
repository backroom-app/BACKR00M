import SwiftUI

struct Folder: View {
    var body: some View {
        List {
            Section {
                AlbumActionRow(hasThird: false, onPlay: {}, onShuffle: {}) { EmptyView() }
                    .listRowBackground(Color.clear)
            }
        }
    }
}
