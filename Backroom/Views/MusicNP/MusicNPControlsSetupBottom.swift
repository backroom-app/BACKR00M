import UIKit

@MainActor
protocol MusicNPRouteButtonConfiguring: MusicNPHitRectInsetting {
    var accessoryImage: UIImage? { get set }
    var isRouteLabelHidden: Bool { get set }
    var font: UIFont? { get set }
}

@MainActor
extension MusicNPMusicNowPlayingControlsViewController: MusicNPVolumeSliderDisplayingDelegate {
    func volumeSliderWindowScene(_ slider: MusicNPVolumeSlider) -> UIWindowScene? {
        view.window?.windowScene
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
        label.adjustsFontForContentSizeCategory = true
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
        routeButton.showsLargeContentViewer = true
        routeButton.accessibilityIdentifier = "routeLabel"
        routeButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.controlsSetupSource?.routeButtonTouchDown(controls: self)
        }, for: .touchDown)
        routeButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.controlsSetupSource?.routeButtonTouchUpOutside(controls: self)
        }, for: .touchUpOutside)
        routeButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.isPresentingRoutePicker = true
            self.controlsSetupSource?.routeButtonTapped(controls: self)
        }, for: .touchUpInside)
    }

    // 0x10019a094
    func setUpLyricsButton() {
        let button = MusicNPMPButton(type: .custom)
        lyricsButton = button
        button.hitRectInsets = controlsSetupSource?.easyTouchDefaultHitRectInsets ?? .zero
        button.adjustsImageWhenHighlighted = false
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
        controlsSetupSource?.updateLyricsButton(controls: self)
        controlsSetupSource?.refreshControlStates(controls: self)
    }

    // 0x10019a094
    func setUpQueueModeBadge() {
        let badge = UIImageView()
        queueModeBadgeView = badge
        badge.backgroundColor = controlsSetupSource?.queueModeBadgeBackgroundColor
        badge.contentMode = .center
        badge.layer.cornerRadius = specs.queueModeBadgeDiameter * 0.5
        badge.isHidden = true
        badge.accessibilityIdentifier = "queueModeBadgeView"
        controlsSetupSource?.updateQueueModeBadgeMask(controls: self)
    }
}
