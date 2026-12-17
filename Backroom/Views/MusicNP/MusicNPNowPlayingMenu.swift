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
        guard let nowPlaying else { return [] } // 0x1001c4860
        var sections: [UIMenu] = []
        sections.append(UIMenu(title: "", options: .displayInline, children: [createQueuePlaylistAction(nowPlaying)])) // guess
        let navigation = goToArtistActions(for: nowPlaying.currentTrack)
        if !navigation.isEmpty {
            sections.append(UIMenu(title: "", options: .displayInline, children: navigation)) // guess
        }
        return sections
    }

    // 0x1003673ec
    func createQueuePlaylistAction(_ nowPlaying: PlaybackCoordinator) -> UIAction {
        UIAction(title: "Create Playlist\u{2026}", image: UIImage.icon(systemName: "list.bullet")) { _ in // guess
            AddToPlaylist.askName(nowPlaying.queue)
        }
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
