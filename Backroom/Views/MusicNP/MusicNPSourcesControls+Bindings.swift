import UIKit
import os

@MainActor
extension MusicNPControlsSources {
    // 0x1001aa694
    func updateBindings(controls: MusicNPMusicNowPlayingControlsViewController, from previous: (any MusicNPPlayingItemChangeResponse)?) {
        if nowPlaying(controls: controls) != nil {
            _ = playingItemIdentifierChanged(controls: controls, from: previous?.tracklist)
        }
        ingestNowPlaying(controls: controls)
    }

    // 0x10098f00c
    func playingItemIdentifierChanged(controls: MusicNPMusicNowPlayingControlsViewController, from previous: (any MusicNPPlayingItemChangeTracklist)?) -> Bool {
        let previousIdentifier = previous?.playingItem?.contentItemIdentifier
        let currentIdentifier = nowPlaying(controls: controls)?.tracklist?.playingItem?.contentItemIdentifier
        return previousIdentifier != currentIdentifier // guess
    }

    // 0x1001cc608
    func ingestNowPlaying(controls: MusicNPMusicNowPlayingControlsViewController) {
        let track = (nowPlaying(controls: controls)?.tracklist?.playingItem as? MusicNPControlsItem)?.track // guess
        let dataSource = controls.glissandoDataSource as? MusicNPGlissandoDataSource // 0x100033874
        let metadata = dataSource?.metadata(for: track) ?? .notDefined // 0x1001ceaf4
        let hasContent = track != nil // guess

        controls.timeControl.isHidden = !hasContent
        controls.titlesStackView.titleAttributes.color = titleColor(isNotPlaying: !hasContent, controls: controls) // 0x1001c2f20
        controls.titlesStackView.adopt(metadata, from: controls.titlesStackView.transition) // guess

        let route = routeIfAny(controls: controls)
        if let route {
            guard let volumeSlider = controls.volumeSlider else { fatalError() }
            volumeSlider.route = route // 0x1008e45b8
        }
        updateRouteControls(route, controls: controls)

        if let artworkView = controls.artworkView {
            artworkView.playerPath = controls.nowPlayingPath // 0x1000608c8
            updateArtwork(controls: controls) // guess
        }

        let favorite = controls.favoriteSystemButton as? UIButton
        favorite?.setNeedsUpdateConfiguration() // 0x1001af864
        favorite?.isHidden = !favoriteIsAvailable(controls: controls) // 0x1001bab50

        let manager = controls.musicHapticsManager
        if manager.isActive, hasContent, let code = track?.isrc { // guess
            Task { @MainActor [weak controls] in // 0x1001be40c
                let available = await manager.isHapticTrackAvailable(forMediaMatching: code)
                controls?.hapticsState = available ? .hapticsMusic : .hapticsMusicSlash // guess
            }
        }

        controls.titlesStackView.invalidateIntrinsicContentSize()

        Self.log.log("ingest title=\(metadata.title.string ?? "nil", privacy: .private) artist=\(metadata.subtitle.string ?? "nil", privacy: .private) item=\(track?.id ?? "<none>", privacy: .private) artwork=\(track?.artworkURL?.absoluteString ?? "nil", privacy: .private)") // guess
    }

    // 0x1001c2f20
    func titleColor(isNotPlaying: Bool, controls: MusicNPMusicNowPlayingControlsViewController) -> UIColor {
        let glow = controls.traitCollection.userInterfaceStyle == .dark // guess
        if isNotPlaying {
            return glow ? MusicNPControlsColors.DAT_1014d2da8 : UIColor.tertiaryLabel // guess
        }
        return glow ? MusicNPControlsColors.DAT_1014d2da0 : UIColor.label
    }

    // 0x1001bdf30
    func routeIfAny(controls: MusicNPMusicNowPlayingControlsViewController) -> MPAVEndpointRoute? {
        guard let path = controls.nowPlayingPath as? NSObject,
              path.responds(to: NSSelectorFromString("route")) else { return nil }
        return path.value(forKey: "route") as? MPAVEndpointRoute
    }

    // 0x1001bdf30
    func updateRouteControls(_ route: MPAVEndpointRoute?, controls: MusicNPMusicNowPlayingControlsViewController) {
        let routeButton = controls.routeSharePlayTogetherControl.routeButton
        if let route {
            routeButton.route = route
            guard let routeLabel = controls.routeLabel else { fatalError() }
            if routeLabel.responds(to: NSSelectorFromString("setRoute:")) {
                routeLabel.setValue(route, forKey: "route") // guess
            }
            routeLabel.isHidden = !route.isRoutingToWirelessDevice()
            routeButton.isRouteLabelHidden = true
        }
        var font = musicNPPreferredFont(forTextStyle: .caption1, weight: .semibold) // guess
        if UIContentSizeCategory.accessibilityLarge < controls.traitCollection.preferredContentSizeCategory {
            let capped = UIFont.preferredFont(forTextStyle: .caption1, compatibleWith: UITraitCollection(preferredContentSizeCategory: .accessibilityLarge))
            font = UIFont.systemFont(ofSize: capped.pointSize, weight: .semibold)
        }
        guard let routeLabel = controls.routeLabel else { fatalError() }
        routeLabel.font = font
        routeButton.font = font
    }

    // 0x1001bab50
    func favoriteIsAvailable(controls: MusicNPMusicNowPlayingControlsViewController) -> Bool {
        nowPlaying(controls: controls)?.tracklist?.playingItem != nil // guess
    }
}
