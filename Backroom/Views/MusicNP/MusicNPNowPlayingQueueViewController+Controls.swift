import UIKit

extension MusicNPNowPlayingQueueViewController {
    // 0x1002def48
    func configureControls(_ controls: MusicNPNowPlayingQueueControlsView) {
        guard let player = _playerResponse else {
            if controls.autoPlayState != 2 {
                controls.autoPlayState = 2
                controls.autoPlayButton.setNeedsUpdateConfiguration()
            }
            if controls.shuffleType != nil {
                controls.shuffleType = nil
                controls.shuffleButton.setNeedsUpdateConfiguration()
            }
            if controls.repeatType != nil {
                controls.repeatType = nil
                controls.repeatButton.setNeedsUpdateConfiguration()
            }
            if controls.transitionsActive != 2 {
                controls.transitionsActive = 2
                controls.transitionsButton.setNeedsUpdateConfiguration()
            }
            return
        }
        if traitCollection[MusicNPMotionBackgroundTrait.self] {
            controls.backgroundColor = .clear
            controls.contentView.layer.compositingFilter = "plusL"
        } else {
            controls.backgroundColor = .systemBackground
            controls.contentView.layer.compositingFilter = nil
        }
        let shuffleType = player.isShuffled ? 1 : 0
        if controls.shuffleType != shuffleType {
            controls.shuffleType = shuffleType
            controls.shuffleButton.setNeedsUpdateConfiguration()
        }
        let repeatType: Int
        switch player.repeatMode {
        case .off: repeatType = 0
        case .one: repeatType = 1
        case .all: repeatType = 2
        }
        if controls.repeatType != repeatType {
            controls.repeatType = repeatType
            controls.repeatButton.setNeedsUpdateConfiguration()
        }
        if controls.autoPlayState != 2 {
            controls.autoPlayState = 2
            controls.autoPlayButton.setNeedsUpdateConfiguration()
        }
        let transitionsActive: UInt8 = player.isCrossfadeEnabled ? 1 : 0
        if controls.transitionsActive == 2 || controls.transitionsActive != transitionsActive {
            controls.transitionsActive = transitionsActive
            controls.transitionsButton.setNeedsUpdateConfiguration()
        }
        if controls.transitionStyle != 0 {
            controls.transitionStyle = 0
            controls.transitionsButton.setNeedsUpdateConfiguration()
        }
        // 0x1002df840
        controls.shuffleButtonAction = { [weak self] in
            self?._playerResponse?.toggleShuffle()
        }
        // 0x1002dfa30
        controls.repeatButtonAction = { [weak self] in
            guard let player = self?._playerResponse else { return }
            let supportedRepeatTypes: [PlaybackCoordinator.RepeatMode] = [.off, .all, .one]
            let index = supportedRepeatTypes.firstIndex(of: player.repeatMode).map { ($0 + 1) % supportedRepeatTypes.count } ?? 0
            player.setRepeatMode(supportedRepeatTypes[index])
        }
        controls.autoPlayButtonAction = nil
        controls.transitionsButtonAction = { [weak self] in
            self?._playerResponse?.toggleCrossfade()
        }
    }
}
