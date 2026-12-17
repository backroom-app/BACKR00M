import UIKit

enum MusicNPTransportControlsIntent: Equatable {
    case jump(Double)
    case skip(Int)
    case play
    case pause
    case stop

    var tag: UInt8 {
        switch self {
        case .jump: 0
        case .skip: 1
        case .play, .pause, .stop: 2
        }
    }

    // 0x1003edf38
    var systemImageName: String? {
        switch self {
        case .jump(let seconds):
            if seconds > 0 { return "goforward." + String(Int(seconds)) }
            if seconds < 0 { return "gobackward." + String(Int(abs(seconds))) }
            return nil
        case .skip(let direction):
            if direction == 1 { return "forward.fill" }
            if direction == -1 { return "backward.fill" }
            return nil
        case .play: return "play.fill"
        case .pause: return "pause.fill"
        case .stop: return "square.fill"
        }
    }
}

struct MusicNPTransportButtonConfiguration {
    var intent: MusicNPTransportControlsIntent
    var handlers: [UInt: @MainActor () -> Void]
}

enum MusicNPTransportFontMetrics {
    // 0x10068f604
    static let body = UIFontMetrics(forTextStyle: .body)
}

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

    // 0x1001a0458
    func updateTransportButtons(left leftConfiguration: MusicNPTransportButtonConfiguration?, middle middleConfiguration: MusicNPTransportButtonConfiguration?, right rightConfiguration: MusicNPTransportButtonConfiguration?) {
        let entries: [(MusicNPTransportButtonConfiguration?, MusicNPNowPlayingTransportButton?, MusicNPTransportControlsIntent)] = [
            (leftConfiguration, leftButton, .skip(-1)),
            (middleConfiguration, playPauseStopButton, .play),
            (rightConfiguration, rightButton, .skip(1)),
        ]
        for (configuration, button, defaultIntent) in entries {
            guard let button else { continue }
            if let configuration {
                let intent = configuration.intent
                switch intent {
                case .skip(-1):
                    button.packageDefinition = .skipBackward
                case .skip(1):
                    button.packageDefinition = .skipForward
                case .play:
                    button.packageDefinition = MusicNPCAPackageDefinition.play.scaled(byX: 0.92, y: 0.92)
                case .pause:
                    button.packageDefinition = MusicNPCAPackageDefinition.pause.scaled(byX: 0.92, y: 0.92)
                case .stop:
                    button.packageDefinition = MusicNPCAPackageDefinition.stop.scaled(byX: 0.92, y: 0.92)
                default:
                    button.packageDefinition = nil
                    button.setImage(transportImage(for: intent), for: .normal)
                }
                button.isEnabled = !configuration.handlers.isEmpty
            } else {
                button.packageDefinition = nil
                button.setImage(transportImage(for: defaultIntent), for: .normal)
                button.isEnabled = false
            }
            if button.isEnabled {
                button.isHidden = false
            } else if let playingItem = (controlsSetupSource as? MusicNPPlayingItemChangeSource)?.nowPlaying(controls: self)?.tracklist?.playingItem {
                button.isHidden = playingItem.musicNPDuration.isIndefinite
            } else {
                button.isHidden = false
            }
        }
    }

    private func transportImage(for intent: MusicNPTransportControlsIntent) -> UIImage? {
        guard let name = intent.systemImageName else { return nil }
        let isSkip = intent.tag < 2
        let configuration = UIImage.SymbolConfiguration(
            pointSize: MusicNPTransportFontMetrics.body.scaledValue(for: isSkip ? 28 : 44),
            weight: isSkip ? .medium : .bold,
            scale: .large
        )
        return UIImage(systemName: name, withConfiguration: configuration)
    }
}

