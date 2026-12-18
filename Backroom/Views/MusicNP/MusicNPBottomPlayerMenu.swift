import UIKit

@MainActor
enum MusicNPActionMenuBuilder {
    // 0x100a7df30 0x100a7c124
    static func children(for track: MediaItem, anchor: UIView?, shareTitle: String = "Share") -> [UIMenuElement] {
        let shown = LibraryState.shared.shown(track)
        var quick: [UIMenuElement] = []
        if shown.place == .online {
            quick.append(UIAction(title: "Add", image: UIImage.icon(systemName: "plus.circle")) { _ in // 0x100aa3480 0x100aa3668
                LibraryState.shared.apply(.addedToLibrary([track])) // guess
            })
        }
        quick.append(UIAction(
            title: shown.isFavorite ? "Undo Favorite" : "Favorite", // 0x100b178fc 0x100b1750c
            image: UIImage.icon(systemName: shown.isFavorite ? "star.slash" : "star") // 0x100b17924 0x100b1767c
        ) { _ in
            LibraryState.shared.apply(.favoriteToggled(track)) // guess
        })
        quick.append(UIAction(title: shareTitle, image: UIImage.icon(systemName: "square.and.arrow.up")) { _ in // 0x100af8dd4 0x100af8de8
            ShareKit.song(track) // guess
        })
        let quickRow = UIMenu(title: "", options: .displayInline, children: quick)
        quickRow.preferredElementSize = quick.count > 1 ? .medium : .large // 0x100a65e64

        let library = UIMenu(title: "", options: .displayInline, children: [
            UIAction(title: "Add to Playlist", image: UIImage.icon(systemName: "text.badge.plus")) { _ in // 0x100aa4700 0x100aa48e4
                AddToPlaylist.present([track]) // guess
            },
        ])

        var navigation: [UIMenuElement] = []
        if let album = track.albumTitle, !album.isEmpty {
            let goToAlbum = UIAction(title: "Go to Album", image: UIImage.icon(systemName: "music.square")) { _ in // 0x100ae1e1c 0x100a81aac
                LibraryJump.shared.open(TrackDestination.album(for: track)) // guess
            }
            goToAlbum.subtitle = album // 0x100ae78c0
            navigation.append(goToAlbum)
        }
        if !track.artistName.isEmpty, anchor?.window?.windowScene != nil { // 0x1001c9920
            navigation.append(UIAction(title: "Go to Artist", image: UIImage.icon(systemName: "music.mic")) { _ in // 0x100ae5d44 0x100ae5f40
                LibraryJump.shared.open(TrackDestination.artist(for: track))
            })
        }
        navigation.append(UIAction(title: "View Credits", image: UIImage.icon(systemName: "info.circle")) { _ in // 0x100ae4ce0 0x100ae4d00
            TrackInfoPresenter.trackInfo(track, from: anchor) // guess
        })
        if LyricsService.cachedHasLyrics(for: track) == true {
            navigation.append(UIAction(title: "Share Lyrics", image: UIImage.icon(systemName: "quote.bubble")) { _ in // 0x100afa9ec 0x100afabe8 guess
                Task {
                    guard let lyrics = await LyricsService.lyrics(for: track) else { return }
                    ShareKit.present([lyrics.lines.map(\.text).joined(separator: "\n")]) // guess
                }
            })
        }
        return [quickRow, library, UIMenu(title: "", options: .displayInline, children: navigation)] // 0x100a7df30 0x101130b22
    }
}
