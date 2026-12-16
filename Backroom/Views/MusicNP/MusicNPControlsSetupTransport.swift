import UIKit

@MainActor
extension MusicNPMusicNowPlayingControlsViewController {
    // 0x10019a094
    func setUpShuffleAndRepeatButtons() {
        shuffleButton.selectedColor = .white
        shuffleButton.updateAppearance()
        shuffleButton.isGlowEnabled = true
        shuffleButton.updateAppearance()
        guard let view else { fatalError() }
        shuffleButton.selectedBackgroundColor = view.tintColor
        shuffleButton.updateAppearance()
        shuffleButton.accessibilityIdentifier = "shuffleButton"
        shuffleButton.addAction(UIAction { [weak self] _ in
            self?.shuffleButtonTapped()
        }, for: .touchUpInside)

        repeatButton.selectedColor = .white
        repeatButton.updateAppearance()
        repeatButton.isGlowEnabled = true
        repeatButton.updateAppearance()
        repeatButton.selectedBackgroundColor = view.tintColor
        repeatButton.updateAppearance()
        repeatButton.accessibilityIdentifier = "repeatButton"
        repeatButton.addAction(UIAction { [weak self] _ in
            self?.repeatButtonTapped()
        }, for: .touchUpInside)
    }

    // 0x10019e82c
    func shuffleButtonTapped() {
        nowPlaying?.toggleShuffle()
    }

    // 0x10019eb48
    func repeatButtonTapped() {
        guard let nowPlaying else { return }
        switch nowPlaying.repeatMode {
        case .off: nowPlaying.setRepeatMode(.all)
        case .all: nowPlaying.setRepeatMode(.one)
        case .one: nowPlaying.setRepeatMode(.off)
        }
    }

    // 0x10019a094
    func setUpTransportButtons() {
        let tint = controlsSetupSource?.transportTintColor

        let left = MusicNPNowPlayingTransportButton(type: .custom)
        leftButton = left
        left.showsLargeContentViewer = true
        left.setImage(UIImage(systemName: "backward.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 68.0, weight: .medium)), for: .normal)
        (left as AnyObject as? MusicNPHitRectInsetting)?.hitRectInsets = UIEdgeInsets(top: -25.0, left: -30.0, bottom: -25.0, right: 0)
        left.tintColor = tint
        left.accessibilityIdentifier = "leftButton"
        left.layer.allowsGroupBlending = false
        left.addAction(UIAction { [weak self] _ in
            self?.nowPlaying?.skipToPrevious()
        }, for: .touchUpInside)
        left.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.controlsSetupSource?.transportHoldBegan(forward: false, controls: self)
        }, for: UIControl.Event(rawValue: 0x1000000))
        left.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.controlsSetupSource?.transportHoldEnded(forward: false, controls: self)
        }, for: UIControl.Event(rawValue: 0x2000000))

        let right = MusicNPNowPlayingTransportButton(type: .custom)
        rightButton = right
        right.showsLargeContentViewer = true
        right.setImage(UIImage(systemName: "forward.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 68.0, weight: .medium)), for: .normal)
        right.tintColor = tint
        (right as AnyObject as? MusicNPHitRectInsetting)?.hitRectInsets = UIEdgeInsets(top: -25.0, left: 0, bottom: -25.0, right: -30.0)
        right.accessibilityIdentifier = "rightButton"
        right.layer.allowsGroupBlending = false
        right.addAction(UIAction { [weak self] _ in
            self?.nowPlaying?.skipToNext()
        }, for: .touchUpInside)
        right.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.controlsSetupSource?.transportHoldBegan(forward: true, controls: self)
        }, for: UIControl.Event(rawValue: 0x1000000))
        right.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.controlsSetupSource?.transportHoldEnded(forward: true, controls: self)
        }, for: UIControl.Event(rawValue: 0x2000000))

        let playPause = MusicNPNowPlayingTransportButton(type: .custom)
        playPauseStopButton = playPause
        playPause.tintColor = tint
        (playPause as AnyObject as? MusicNPHitRectInsetting)?.hitRectInsets = controlsSetupSource?.easyTouchDefaultHitRectInsets ?? .zero
        playPause.showsLargeContentViewer = true
        playPause.accessibilityIdentifier = "playPauseStopButton"
        playPause.layer.allowsGroupBlending = false
        playPause.addAction(UIAction { [weak self] _ in
            self?.nowPlaying?.togglePlayPause()
        }, for: .touchUpInside)

        mainContainerView.addSubview(left)
        mainContainerView.addSubview(playPause)
        mainContainerView.addSubview(right)
    }
}
