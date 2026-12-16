import SwiftUI

struct FavoritesView: View {
    private let state = LibraryState.shared

    var body: some View {
        let items = state.favoriteSongs
        Group {
            if items.isEmpty {
                emptyList
            } else {
                SongListPage(name: "Favorites", listKey: "favorites", curator: "Mixed", items: items,
                             marksFavorites: false,
                             onRemoveSong: { state.apply(.favorite($0, false)) })
            }
        }
    }

    private var emptyList: some View {
        VStack(spacing: Design.Space.ml) {
            Image(icon: "star")
                .font(.system(size: Design.Library.favoritesEmptyIcon))
                .foregroundStyle(.white.opacity(0.4))
            Text("No favorites yet")
                .font(.system(size: Design.TextSize.subheadline, weight: .semibold))
                .foregroundStyle(.white.opacity(0.55))
            Text("Star a song from its album or the Now Playing screen and it lands here.")
                .font(.system(size: Design.TextSize.footnote))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, Design.Library.favoritesEmptyInset)
    }
}
