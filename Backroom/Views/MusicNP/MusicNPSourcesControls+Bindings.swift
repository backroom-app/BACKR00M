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
        return previousIdentifier != currentIdentifier // 0x10098f00c
    }

    // 0x1001cc608
    func ingestNowPlaying(controls: MusicNPMusicNowPlayingControlsViewController) {
        let track = (nowPlaying(controls: controls)?.tracklist?.playingItem as? MusicNPControlsItem)?.track // guess
        let dataSource = controls.glissandoDataSource as? MusicNPGlissandoDataSource // 0x100033874
        var metadata = MusicNPTrackMetadata.notDefined // 0x1001ceaf4
        if nowPlaying(controls: controls) != nil {
            metadata = dataSource?.metadata(for: track) ?? .notDefined
        } else if controls.nowPlayingPath != nil {
            metadata = MusicNPTrackMetadata(title: .none, subtitle: .none, isSystemMusic: false) // guess: TrackMetadata.init(path, false)
        }
        let hasContent = metadata.isSystemMusic // 0x1001cc608

        controls.timeControl.isHidden = !hasContent
        controls.titlesStackView.titleAttributes.color = titleColor(isNotPlaying: !hasContent, controls: controls) // 0x1001c2f20
        (controls._lazyGlissCoordinator as? MusicNPGlissCoordinator)?.setItem(metadata, animationDirection: nil, animation: nil) // 0x1001c62d0, 0x100056680

        let route = routeIfAny(controls: controls)
        if let route {
            guard let volumeSlider = controls.volumeSlider else { fatalError() }
            volumeSlider.route = route // 0x1008e45b8
        }
        updateRouteControls(route, controls: controls)

        if let artworkView = controls.artworkView {
            artworkView.playerPath = controls.nowPlayingPath // 0x1000608c8
            updateArtwork(controls: controls) // 0x1001b3a10
        }

        let favorite = controls.favoriteSystemButton as? UIButton
        favorite?.setNeedsUpdateConfiguration() // 0x1001af864
        favorite?.isHidden = !favoriteIsAvailable(controls: controls) // 0x1001bab50

        let manager = controls.musicHapticsManager
        let hapticsEnabled = (manager as NSObject).responds(to: NSSelectorFromString("musicHapticsEnabled")) ? ((manager as NSObject).value(forKey: "musicHapticsEnabled") as? Bool ?? false) : manager.isActive // 0x101021bc0
        if hapticsEnabled, hasContent, let code = track?.isrc { // 0x1001cccc4 0x100b59f28 guess: the binary asks with the song's normalized store id; Backroom has only the isrc
            Task { @MainActor [weak controls] in // 0x1001be40c
                let available = await manager.isHapticTrackAvailable(forMediaMatching: code)
                guard let controls else { return }
                self.hapticsAvailabilityReply(available, controls: controls) // 0x1001be40c
            }
        }

        controls.titlesStackView.invalidateIntrinsicContentSize()

        let itemIdentifier = nowPlaying(controls: controls)?.tracklist?.playingItem?.contentItemIdentifier ?? "<none>"
        Self.log.log("ingest title=\(metadata.title.string ?? "nil", privacy: .private) artist=\(metadata.subtitle.string ?? "nil", privacy: .private) item=\(itemIdentifier, privacy: .private) artwork=\(track?.artworkURL?.absoluteString ?? "nil", privacy: .private)") // 0x1001cc608
    }

    // 0x1001be40c
    func hapticsAvailabilityReply(_ available: Bool, controls: MusicNPMusicNowPlayingControlsViewController) {
        DispatchQueue.main.async { [weak controls] in
            guard let controls else { return }
            // 0x1001cfc98
            if available {
                controls.hapticsState = MusicNPAudioTrait(rawValue: controls.musicHapticsManager.isActive ? 1 : 2) ?? .dolbyAtmos
            } else {
                controls.hapticsState = MusicNPAudioTrait(rawValue: 0) ?? .dolbyAtmos
            }
            self.updatePlayingItemAudioTraitButton(controls.playingItemAudioTrait(source: self), controls: controls) // 0x10102f9e0
        }
    }

    // 0x1001c2f20
    func titleColor(isNotPlaying: Bool, controls: MusicNPMusicNowPlayingControlsViewController) -> UIColor {
        let glow = controls.traitCollection[MusicNPMotionBackgroundTrait.self] // 0x1001c2f20
        if isNotPlaying {
            return glow ? MusicNPControlsColors.DAT_1014d2da8 : UIColor.systemGray // 0x1001c2f20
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
                _ = routeLabel.perform(NSSelectorFromString("setRoute:"), with: route) // 0x1001bdf30
            }
            routeLabel.isHidden = !route.isRoutingToWirelessDevice()
            routeButton.isRouteLabelHidden = true
        }
        var font = musicNPPreferredFont(forTextStyle: .caption1, weight: .semibold) // 0x1001bdf30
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
        guard (nowPlaying(controls: controls)?.tracklist?.playingItem as? MusicNPControlsItem) != nil // 0x1001bab7c 0x1001babf8
        else { return false }
        return true // 0x100c49fa0 0x1001bac68 0x100b5a8d8 guess: Backroom has no favorite command, one library and no add status, so any song can be favorited
    }
}
