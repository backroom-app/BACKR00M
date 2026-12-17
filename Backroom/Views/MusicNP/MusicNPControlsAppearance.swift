import UIKit

@MainActor
enum MusicNPControlsColors {
    // 0x1005c4418
    static let DAT_1014d2dc0: UIColor = .tertiaryLabel
    // 0x1005c444c
    static let DAT_1014d2da0: UIColor = UIColor(white: 1.0, alpha: 0.94)
    // 0x1005c44a8
    static let DAT_1014d2dd0: UIColor = UIColor(white: 1.0, alpha: 0.08)
    // 0x1005c4504
    static let DAT_1014d2dc8: UIColor = UIColor { traits in
        // 0x1005c452c
        if traits.userInterfaceStyle != .dark {
            return UIColor(red: 255.0 / 255.0, green: 235.0 / 255.0, blue: 238.0 / 255.0, alpha: 1.0)
        }
        return musicTintNormal.withAlphaComponent(0.2)
    }
    // 0x1005c45b8
    static let DAT_1014d2da8: UIColor = UIColor(white: 1.0, alpha: 0.45)
    // 0x1005c4614
    static let DAT_1014d2de0: UIColor = UIColor(white: 1.0, alpha: 0.18)
    // 0x1005c4670
    static let DAT_1014d2dd8: UIColor = UIColor(white: 1.0, alpha: 0.25)
    // 0x10048cea8
    static let DAT_1014d2bb0: UIColor = UIColor { traits in
        traits.accessibilityContrast == .high ? musicTintNormal : .secondaryLabel
    }
    // 0x10048cfec
    static let DAT_1014d2ba8: UIColor = UIColor { traits in
        traits.accessibilityContrast == .high ? musicTintNormal : .label
    }
    // 0x100cfd67c
    static let musicTintNormal: UIColor = UIColor { traits in
        // 0x100cfd6a4
        let style = traits.userInterfaceStyle
        let contrast = traits.accessibilityContrast
        switch style {
        case .unspecified, .light:
            if contrast == .high {
                return UIColor(red: 204.0 / 255.0, green: 0.0 / 255.0, blue: 20.0 / 255.0, alpha: 1.0)
            }
            return UIColor(red: 250.0 / 255.0, green: 35.0 / 255.0, blue: 59.0 / 255.0, alpha: 1.0)
        case .dark:
            if contrast == .high {
                return UIColor(red: 250.0 / 255.0, green: 88.0 / 255.0, blue: 106.0 / 255.0, alpha: 1.0)
            }
            return UIColor(red: 250.0 / 255.0, green: 45.0 / 255.0, blue: 72.0 / 255.0, alpha: 1.0)
        @unknown default:
            fatalError("Dyanmic Color Trait: Unhandled combination of `UIUserInterfaceStyle` and `UIAccessibilityContrast`")
        }
    }
}

@MainActor
extension MusicNPMusicNowPlayingControlsViewController {
    // 0x1001c3058
    func updateControlsAppearance() {
        let routeTitleLabel = routeLabel
        let views: [UIView] = [
            titlesStackView,
            timeControl,
            smartTransitionIndicatorView,
            shuffleButton,
            repeatButton,
            volumeSlider,
            lyricsButton,
            queueModeBadgeView,
            queueButton,
            routeTitleLabel,
            routeSharePlayTogetherControl.containerView,
        ].compactMap { $0 }
        routeTitleLabel?.superview?.layer.allowsGroupBlending = false
        let transportImageViews: [UIImageView] = [leftButton, playPauseStopButton, rightButton].compactMap { $0?.imageView }
        guard let view else { return }
        if !traitCollection[MusicNPMotionBackgroundTrait.self] {
            for each in views {
                each.layer.compositingFilter = nil
            }
            for each in transportImageViews {
                each.layer.compositingFilter = nil
            }
            playingItemAudioTraitButton?.layer.compositingFilter = nil
            timeControl?.liveLabel.textColor = .systemGray
            timeControl?.liveLabelTextColor = .systemGray
            timeControl?.elapsedTrackColor = .systemGray
            timeControl?.remainingTrackColor = .systemFill
            timeControl?.trackingTintColor = .label
            timeControl?.timeLabelTextColor = .systemGray
            volumeSlider?.elapsedTrackColor = .systemGray
            volumeSlider?.remainingTrackColor = .systemFill
            volumeSlider?.trackingColor = .label
            volumeSlider?.tintColor = .systemGray
            queueButton?.tintColor = view.tintColor
            queueModeBadgeView?.backgroundColor = MusicNPControlsColors.DAT_1014d2dc8
            queueModeBadgeView?.tintColor = view.tintColor
            shuffleButton.selectedColor = view.tintColor
            repeatButton.selectedColor = view.tintColor
            shuffleButton.defaultColor = MusicNPControlsColors.DAT_1014d2da8
            repeatButton.defaultColor = MusicNPControlsColors.DAT_1014d2da8
        } else {
            for each in views {
                each.layer.compositingFilter = "plusL"
            }
            for each in transportImageViews {
                each.layer.compositingFilter = "plusL"
            }
            playingItemAudioTraitButton?.layer.compositingFilter = "plusL"
            timeControl?.liveLabel.textColor = MusicNPControlsColors.DAT_1014d2da0
            timeControl?.liveLabelTextColor = MusicNPControlsColors.DAT_1014d2da0
            timeControl?.timeLabelTextColor = MusicNPControlsColors.DAT_1014d2dd8
            timeControl?.elapsedTrackColor = MusicNPControlsColors.DAT_1014d2da8
            timeControl?.remainingTrackColor = MusicNPControlsColors.DAT_1014d2de0
            timeControl?.trackingTintColor = .white
            volumeSlider?.elapsedTrackColor = MusicNPControlsColors.DAT_1014d2da8
            volumeSlider?.remainingTrackColor = MusicNPControlsColors.DAT_1014d2de0
            volumeSlider?.trackingColor = .white
            volumeSlider?.tintColor = MusicNPControlsColors.DAT_1014d2da8
            queueButton?.tintColor = MusicNPControlsColors.DAT_1014d2da8
            queueModeBadgeView?.backgroundColor = MusicNPControlsColors.DAT_1014d2dd0
            queueModeBadgeView?.tintColor = MusicNPControlsColors.DAT_1014d2da0
            shuffleButton.selectedColor = .white
            repeatButton.selectedColor = .white
            shuffleButton.defaultColor = MusicNPControlsColors.DAT_1014d2de0
            repeatButton.defaultColor = MusicNPControlsColors.DAT_1014d2de0
        }
        _lazyContextSystemButton.map { ($0 as? UIButton)?.setNeedsUpdateConfiguration() }
        _lazyFavoriteSystemButton.map { ($0 as? UIButton)?.setNeedsUpdateConfiguration() }
        updateLyricsButton()
        updateQueueButton()
        routeSharePlayTogetherControl.routeButton.tintColor = MusicNPControlsColors.DAT_1014d2bb0
        routeLabel?.textColor = MusicNPControlsColors.DAT_1014d2ba8
        shuffleButton.selectedBackgroundColor = view.tintColor
        repeatButton.selectedBackgroundColor = view.tintColor
    }

    // 0x1001bf054
    func updateLyricsButton() {
        let tracklist = (controlsSetupSource as? MusicNPPlayingItemChangeSource)?.nowPlaying(controls: self)?.tracklist
        let motionBackgroundOff = !traitCollection[MusicNPMotionBackgroundTrait.self]
        guard let lyricsButton else { return }
        let isSelected = lyricsButton.isSelected
        var supportsLyrics = false
        if let tracklist {
            if let item = tracklist.playingItem as? MusicNPControlsItem, MusicNPLyricsPanelHooks.source?.playingItemSupportsShowLyrics(item.track) == true {
                supportsLyrics = true
            } else {
                supportsLyrics = tracklist.musicNPSingActive ?? false
            }
        }
        lyricsButton.transform = CGAffineTransform(translationX: 0, y: isSelected ? 1.0 : 0.0)
        if !(isSelected || supportsLyrics) {
            lyricsButton.tintColor = motionBackgroundOff ? .quaternaryLabel : MusicNPControlsColors.DAT_1014d2dd0
            lyricsButton.backgroundColor = motionBackgroundOff ? .clear : .black
            lyricsButton.isEnabled = false
            return
        }
        lyricsButton.isEnabled = true
        if motionBackgroundOff {
            lyricsButton.tintColor = isSelected ? .systemBackground : MusicNPControlsColors.musicTintNormal
            lyricsButton.backgroundColor = isSelected ? MusicNPControlsColors.musicTintNormal : .clear
        } else {
            lyricsButton.tintColor = isSelected ? .black : MusicNPControlsColors.DAT_1014d2da8
            lyricsButton.backgroundColor = isSelected ? MusicNPControlsColors.DAT_1014d2da8 : .black
        }
    }

    // 0x1001bec88
    func updateQueueButton() {
        let motionBackgroundOff = !traitCollection[MusicNPMotionBackgroundTrait.self]
        guard let queueButton else { return }
        let isSelected = queueButton.isSelected
        if motionBackgroundOff {
            queueButton.tintColor = isSelected ? .systemBackground : MusicNPControlsColors.musicTintNormal
            queueButton.backgroundColor = isSelected ? MusicNPControlsColors.musicTintNormal : .clear
        } else {
            queueButton.tintColor = isSelected ? .black : MusicNPControlsColors.DAT_1014d2da8
            queueButton.backgroundColor = isSelected ? MusicNPControlsColors.DAT_1014d2da8 : .black
        }
    }
}
