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
        guard let track = nowPlaying?.currentTrack else { return [] }
        var children: [UIMenuElement] = []
        children.append(UIAction(title: "Add to Playlist", image: UIImage(systemName: "text.badge.plus")) { _ in // guess
            AddToPlaylist.present([track])
        })
        if track.albumTitle != nil { // guess
            children.append(UIAction(title: "Go to Album", image: UIImage(systemName: "square.stack")) { _ in // guess
                LibraryJump.shared.open(TrackDestination.album(for: track))
            })
        }
        children.append(UIAction(title: "Share", image: UIImage(systemName: "square.and.arrow.up")) { _ in // guess
            ShareKit.song(track)
        })
        children.append(contentsOf: goToArtistActions(for: track))
        return children
    }

    // 0x1001c9920
    func goToArtistActions(for track: MediaItem) -> [UIMenuElement] {
        guard !track.artistName.isEmpty, view.window?.windowScene != nil else { return [] }
        return [
            UIAction(title: "Go to Artist", image: UIImage(systemName: "music.mic")) { _ in // guess
                LibraryJump.shared.open(TrackDestination.artist(for: track))
            },
        ]
    }
}
