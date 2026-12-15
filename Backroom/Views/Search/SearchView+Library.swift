import LNPopupController
import SwiftUI
import TipKit

extension SearchView {
    /// The Library half of search, extracted from `body` for the same reason as
    /// the catalog half below.
    @ViewBuilder
    var librarySections: some View {
        Section {
            ForEach(libraryHits) { hit in
                switch hit {
                case .album(let album): libraryAlbumRow(album)
                case .song(let song): librarySongRow(song)
                }
            }
        }
    }

    private func libraryAlbumRow(_ album: LocalAlbum) -> some View {
        Button { press { zoomGrid.open(album) } } label: {
            featureRow(artworkURL: album.artworkURL,
                       title: album.title,
                       subtitle: kindSubtitle("Album", artist: album.artistName),
                       zoomID: album.id) {
                chevron()
            }
        }
        .buttonStyle(.plain)
        .contextMenu {
            addToPlaylistButton(album.tracks)
            // Same text card the album screen shares (title line
            // + full numbered tracklist in canonical order).
            Button {
                ShareKit.present([ShareText.album(album.title, album.artistName,
                                                  trackTitles: AlbumPresentation.canonicalOrder(album.tracks).map(\.title))])
            } label: {
                Label("Share…", icon: "square.and.arrow.up")
            }
        }
        .plainMenuTint()
    }

    private func librarySongRow(_ song: MediaItem) -> some View {
        Button { press { playLocal(song) } } label: {
            featureRow(artworkURL: song.artworkURL,
                       title: song.title,
                       subtitle: kindSubtitle("Song", artist: song.artistName),
                       songID: song.id, shown: LibraryState.shared.shown(song)) {}
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .songMenu(song)
    }
}
