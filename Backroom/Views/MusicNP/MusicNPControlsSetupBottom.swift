import UIKit

@MainActor
protocol MusicNPRouteButtonConfiguring: MusicNPHitRectInsetting {
    var accessoryImage: UIImage? { get set }
    var isRouteLabelHidden: Bool { get set }
    var font: UIFont? { get set }
}

@MainActor
extension MusicNPMusicNowPlayingControlsViewController: MusicNPVolumeSliderDisplayingDelegate {
    // 0x1001c7120
    var isVolumeSliderObscured: Bool {
        guard let presented = presentedViewController, let volumeSlider else { return false }
        let frame = presented.view.convert(volumeSlider.frame, from: volumeSlider.superview)
        return presented.view.bounds.intersects(frame)
    }

    // 0x10019a094
    func setUpVolumeSlider() {
        let slider = MusicNPVolumeSlider()
        volumeSlider = slider
        slider.volumeDisplayingDelegate = self
        slider.accessibilityIdentifier = "volumeSlider"
    }

    // 0x10019a094
    func setUpRouteControls() {
        let label = UILabel()
        routeLabel = label
        label.textAlignment = .center
        let font = musicNPPreferredFont(forTextStyle: .caption1, weight: .semibold)
        label.font = font
        mainContainerView.addSubview(label)

        let routeButton = routeSharePlayTogetherControl.routeButton
        if let configuring = routeButton as? MusicNPRouteButtonConfiguring {
            configuring.accessoryImage = UIImage(systemName: "airplayaudio")
            configuring.isRouteLabelHidden = true
            configuring.font = font
            configuring.hitRectInsets = UIEdgeInsets(top: -10.0, left: -28.0, bottom: -20.0, right: -28.0)
        }
        routeButton.isExclusiveTouch = true
        routeButton.accessibilityIdentifier = "routeLabel"
        (routeButton as? UIControl)?.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.controlsSetupSource?.routeButtonTouchDown(controls: self)
        }, for: .touchDown)
        (routeButton as? UIControl)?.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.controlsSetupSource?.routeButtonTouchUpOutside(controls: self)
        }, for: .touchUpOutside)
        (routeButton as? UIControl)?.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.controlsSetupSource?.routeButtonTapped(controls: self)
        }, for: .touchUpInside)
    }

    // 0x10019a094
    func setUpLyricsButton() {
        let button = MusicNPMPButton(type: .custom)
        lyricsButton = button
        button.hitRectInsets = controlsSetupSource?.easyTouchDefaultHitRectInsets ?? .zero
        button.adjustsImageWhenDisabled = false
        for entry in lyricsButtonStateImages {
            button.setImage(entry.image, for: entry.state)
        }
        button.cornerConfiguration = .capsule()
        button.accessibilityIdentifier = "lyricsButton"
        button.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.controlsSetupSource?.lyricsButtonTapped(controls: self)
        }, for: .touchUpInside)
    }

    // 0x10019a094
    func setUpQueueButton() {
        let button = MusicNPMPButton(type: .custom)
        queueButton = button
        button.hitRectInsets = controlsSetupSource?.easyTouchDefaultHitRectInsets ?? .zero
        let image = UIImage(systemName: "list.bullet")?.applyingSymbolConfiguration(bottomButtonsConfiguration)
        button.setImage(image, for: .normal)
        button.cornerConfiguration = .capsule()
        button.accessibilityIdentifier = "queueButton"
        button.backgroundColor = .clear
        button.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.controlsSetupSource?.queueButtonTapped(controls: self)
        }, for: .touchUpInside)
        updateLyricsButton()
        updateQueueButton()
    }

    // 0x10019a094
    func setUpQueueModeBadge() {
        let badge = UIImageView()
        queueModeBadgeView = badge
        badge.backgroundColor = MusicNPControlsColors.DAT_1014d2dc8
        badge.contentMode = .center
        badge.layer.cornerRadius = specs[22] * 0.5
        badge.isHidden = true
        badge.accessibilityIdentifier = "queueModeBadgeView"
        controlsSetupSource?.updateQueueModeBadgeMask(controls: self)
    }
}
