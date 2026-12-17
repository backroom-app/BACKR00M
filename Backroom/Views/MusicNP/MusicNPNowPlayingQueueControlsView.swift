import UIKit

@MainActor
enum MusicNPNowPlayingQueueControlsValues {
    // 0x100278534
    static let DAT_1014d26d8 = UIColor.label.withAlphaComponent(0.08)
    // 0x100278590
    static var DAT_1014d26c0: UIColor {
        UITraitCollection.current.userInterfaceIdiom.rawValue == 6 ? .white : UIColor.label.withAlphaComponent(0.45)
    }
    // 0x100278630
    static let DAT_1014d26d0 = UIColor.label
    // 0x100278664
    static let DAT_1014d26c8 = UIColor { traits in
        // 0x100278724
        UIColor.label.withAlphaComponent(traits.accessibilityContrast == .high ? 0.15 : 0.08)
    }
    // 0x1002787a0
    static let DAT_1014d26e8 = UIButton.Configuration.CornerStyle.capsule
    // 0x100278820
    static let DAT_1014d26e0: CGFloat = 5.0
}

@MainActor
final class MusicNPNowPlayingQueueControlsView: UICollectionReusableView {
    static let reuseIdentifier = "Controls"

    let contentView = UIStackView()
    let backdropView = MusicNPBackdropView(frame: .zero)
    let autoPlayButton = UIButton()
    let shuffleButton = UIButton()
    let repeatButton = UIButton()
    let useListeningHistoryButton = UIButton()
    let transitionsButton = UIButton()
    var shuffleType: Int? = nil
    var repeatType: Int? = nil
    var autoPlayState: UInt8 = 2
    var useListeningHistory: UInt8 = 2
    var transitionsActive: UInt8 = 2
    var transitionStyle: Int = MusicNPNowPlayingTransitionsButton.source.transitionStyleForCatalogPlayback
    var autoPlayButtonAction: (() -> Void)?
    var shuffleButtonAction: (() -> Void)?
    var repeatButtonAction: (() -> Void)?
    var useListeningHistoryButtonAction: (() -> Void)?
    var transitionsButtonAction: (() -> Void)?

    // 0x100278844
    override init(frame: CGRect) {
        super.init(frame: frame)
        maximumContentSizeCategory = .extraExtraExtraLarge
        let symbolConfiguration = UIImage.SymbolConfiguration(font: UIFont.preferredFont(forTextStyle: .callout, weight: .semibold))
            .applying(UIImage.SymbolConfiguration(scale: .medium))
        autoPlayButton.configurationUpdateHandler = { [weak self] button in
            self?.updateAutoPlayButtonConfiguration(button, symbolConfiguration: symbolConfiguration)
        }
        autoPlayButton.setNeedsUpdateConfiguration()
        shuffleButton.configurationUpdateHandler = { [weak self] button in
            self?.updateShuffleButtonConfiguration(button, symbolConfiguration: symbolConfiguration)
        }
        shuffleButton.setNeedsUpdateConfiguration()
        repeatButton.configurationUpdateHandler = { [weak self] button in
            self?.updateRepeatButtonConfiguration(button, symbolConfiguration: symbolConfiguration)
        }
        repeatButton.setNeedsUpdateConfiguration()
        transitionsButton.configurationUpdateHandler = { [weak self] button in
            self?.updateTransitionsButtonConfiguration(button)
        }
        transitionsButton.setNeedsUpdateConfiguration()
        autoPlayButton.addAction(UIAction { [weak self] _ in self?.autoPlayButtonAction?() }, for: .touchUpInside)
        shuffleButton.addAction(UIAction { [weak self] _ in self?.shuffleButtonAction?() }, for: .touchUpInside)
        repeatButton.addAction(UIAction { [weak self] _ in self?.repeatButtonAction?() }, for: .touchUpInside)
        useListeningHistoryButton.addAction(UIAction { [weak self] _ in self?.useListeningHistoryButtonAction?() }, for: .touchUpInside)
        transitionsButton.addAction(UIAction { [weak self] _ in self?.transitionsButtonAction?() }, for: .touchUpInside)
        contentView.spacing = 13.0
        contentView.axis = .horizontal
        contentView.distribution = .fillEqually
        contentView.addArrangedSubview(shuffleButton)
        contentView.addArrangedSubview(repeatButton)
        contentView.addArrangedSubview(autoPlayButton)
        contentView.addArrangedSubview(transitionsButton)
        addSubview(backdropView)
        addSubview(contentView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x10027b790
    override func layoutSubviews() {
        super.layoutSubviews()
        backdropView.frame = bounds
        contentView.frame = CGRect(
            x: layoutMargins.left,
            y: 0,
            width: frame.width - (layoutMargins.left + layoutMargins.right),
            height: frame.height - MusicNPNowPlayingQueueControlsValues.DAT_1014d26e0
        )
    }

    private func baseConfiguration(_ button: UIButton, systemImageName: String?, symbolConfiguration: UIImage.SymbolConfiguration, isOn: Bool, isUnavailable: Bool) -> UIButton.Configuration {
        var configuration = UIButton.Configuration.plain()
        if let systemImageName {
            configuration.image = UIImage(systemName: systemImageName)
        }
        configuration.preferredSymbolConfigurationForImage = symbolConfiguration
        configuration.cornerStyle = MusicNPNowPlayingQueueControlsValues.DAT_1014d26e8
        configuration.background.backgroundColor = isOn ? MusicNPNowPlayingQueueControlsValues.DAT_1014d26c0 : MusicNPNowPlayingQueueControlsValues.DAT_1014d26d8
        if isOn {
            if traitCollection.userInterfaceIdiom.rawValue != 6 {
                button.imageView?.layer.compositingFilter = "destOut"
            }
            configuration.baseForegroundColor = .black
        } else {
            button.imageView?.layer.compositingFilter = nil
            configuration.baseForegroundColor = isUnavailable ? MusicNPNowPlayingQueueControlsValues.DAT_1014d26c8 : MusicNPNowPlayingQueueControlsValues.DAT_1014d26d0
        }
        button.imageView?.superview?.layer.allowsGroupBlending = false
        return configuration
    }

    // 0x100279218
    func updateAutoPlayButtonConfiguration(_ button: UIButton, symbolConfiguration: UIImage.SymbolConfiguration) {
        let isOn = autoPlayState & 1 != 0
        button.configuration = baseConfiguration(button, systemImageName: "infinity", symbolConfiguration: symbolConfiguration, isOn: isOn, isUnavailable: autoPlayState == 2)
        button.accessibilityValue = isOn ? "On" : "Off"
        button.accessibilityLabel = "Auto Play"
        button.accessibilityIdentifier = "Music.NowPlaying.AutoPlayButton"
    }

    // 0x100279944
    func updateShuffleButtonConfiguration(_ button: UIButton, symbolConfiguration: UIImage.SymbolConfiguration) {
        let isOn = shuffleType == 1 || shuffleType == 2
        button.configuration = baseConfiguration(button, systemImageName: "shuffle", symbolConfiguration: symbolConfiguration, isOn: isOn, isUnavailable: shuffleType == nil)
        button.accessibilityValue = isOn ? "On" : "Off"
        button.accessibilityLabel = "Shuffle"
        button.accessibilityIdentifier = "Music.NowPlaying.ShuffleButton"
    }

    // 0x10027a0e0
    func updateRepeatButtonConfiguration(_ button: UIButton, symbolConfiguration: UIImage.SymbolConfiguration) {
        let isOn = repeatType == 1 || repeatType == 2
        button.configuration = baseConfiguration(button, systemImageName: repeatType == 1 ? "repeat.1" : "repeat", symbolConfiguration: symbolConfiguration, isOn: isOn, isUnavailable: repeatType == nil)
        switch repeatType {
        case 1: button.accessibilityValue = "One"
        case 2: button.accessibilityValue = "All"
        default: button.accessibilityValue = "Off"
        }
        button.accessibilityLabel = "Repeat"
        button.accessibilityIdentifier = "Music.NowPlaying.RepeatButton"
    }

    // 0x10027ae30
    func updateTransitionsButtonConfiguration(_ button: UIButton) {
        let isOn = transitionsActive & 1 != 0
        let symbolConfiguration = UIImage.SymbolConfiguration(font: UIFont.preferredFont(forTextStyle: .callout, weight: .regular))
            .applying(UIImage.SymbolConfiguration(scale: .medium))
        var configuration = baseConfiguration(button, systemImageName: nil, symbolConfiguration: symbolConfiguration, isOn: isOn, isUnavailable: transitionsActive == 2)
        configuration.image = MusicNPNowPlayingTransitionsButton.image(transitionStyle: transitionStyle, flag: transitionsActive == 2, traitCollection: traitCollection)
        button.configuration = configuration
        button.accessibilityValue = isOn ? "On" : "Off"
        button.accessibilityLabel = transitionStyle == 0 ? "Crossfade" : "AutoMix"
        button.accessibilityIdentifier = transitionStyle == 0 ? "Music.nowPlaying.CrossFadeButton" : "Music.nowPlaying.AutoMixButton"
    }
}
