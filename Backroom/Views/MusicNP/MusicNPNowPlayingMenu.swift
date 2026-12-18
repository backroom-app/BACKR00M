import UIKit

extension MusicNPMusicNowPlayingControlsViewController {
    // 0x1001af088
    func makeContextButton() -> UIButton {
        let button = MusicNPHitMyRectButton(configuration: .plain(), primaryAction: nil)
        button.menu = UIMenu(children: [
            UIDeferredMenuElement.uncached { [weak self] completion in
                completion(self?.contextMenuChildren() ?? [])
            },
        ])
        button.configurationUpdateHandler = { [weak self] button in
            self?.updateContextButtonConfiguration(button)
        }
        button.preferredMenuElementOrder = .fixed
        button.hitRectAdjustment = .minimumSize(CGSize(width: specs[20], height: 68))
        button.isExclusiveTouch = true
        button.setContentCompressionResistancePriority(UILayoutPriority(1000), for: .horizontal)
        musicNPSetLayoutDebuggingIdentifier(button, "contextButton")
        button.accessibilityIdentifier = "NowPlayingMoreButton"
        button.minimumContentSizeCategory = .large
        button.maximumContentSizeCategory = .extraLarge
        return button
    }

    // 0x1001af550
    func updateContextButtonConfiguration(_ button: UIButton) {
        var configuration = UIButton.Configuration.plain()
        let glow = MusicNPNowPlayingShuffleButton.source?.isGlowTraitOn(button.traitCollection) ?? false
        button.tintColor = glow ? .white : nil
        configuration.image = UIImage(systemName: "ellipsis")
        configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(
            font: UIFont.preferredFont(forTextStyle: .title3, weight: .semibold),
            scale: .medium
        )
        button.configuration = configuration
    }

    // 0x1001af3a4
    func contextMenuChildren() -> [UIMenuElement] {
        guard let nowPlaying, let track = nowPlaying.currentTrack else { return [] } // 0x1001c4860
        let shown = LibraryState.shared.shown(track)
        var quick: [UIMenuElement] = []
        if shown.place == .online {
            quick.append(UIAction(title: "Add", image: UIImage.icon(systemName: "plus.circle")) { _ in // 0x100aa3480 0x100aa3668
                LibraryState.shared.apply(.addedToLibrary([track])) // guess
            })
        }
        quick.append(UIAction(
            title: shown.isFavorite ? "Undo" : "Favorite",
            image: UIImage.icon(systemName: shown.isFavorite ? "star.slash" : "star") // 0x100b1750c 0x100b178fc
        ) { _ in
            LibraryState.shared.apply(.favoriteToggled(track)) // guess
        })
        quick.append(UIAction(title: "Share Song", image: UIImage.icon(systemName: "square.and.arrow.up")) { _ in // 0x100af8dd4 0x100af8de8
            ShareKit.song(track) // guess
        })
        let quickRow = UIMenu(title: "", options: .displayInline, children: quick)
        quickRow.preferredElementSize = .medium // guess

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
        navigation.append(contentsOf: goToArtistActions(for: track))
        navigation.append(UIAction(title: "View Credits", image: UIImage.icon(systemName: "info.circle")) { [weak self] _ in // 0x100ae4ce0 0x100ae4d00
            TrackInfoPresenter.trackInfo(track, from: self?.view) // guess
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

    // 0x1001c9920
    func goToArtistActions(for track: MediaItem?) -> [UIMenuElement] {
        guard let track, !track.artistName.isEmpty, view.window?.windowScene != nil else { return [] }
        return [
            UIAction(title: "Go to Artist", image: UIImage.icon(systemName: "music.mic")) { _ in
                LibraryJump.shared.open(TrackDestination.artist(for: track))
            },
        ]
    }
}
