import UIKit

enum MusicNPAudioTrait: UInt8 {
    case hapticsMusic = 0
    case hapticsMusicSlash = 1
    case hiResLossless = 2
    case dolbyAtmos = 3
    case dolbyAudio = 4
    case lossy = 5
    case lossless = 6
    case none = 7
    case spatialAudio = 8
    case unset = 9
}

@MainActor
protocol MusicNPAudioBadgeSource: AnyObject {
    var musicNPAudioTrait: MusicNPAudioTrait { get }
    var musicNPAudioBadgeTint: UIColor { get }
    var musicNPAudioBadgeDarkTint: UIColor { get }
    var musicNPAudioBadgeUsesDarkTint: Bool { get }
}

@MainActor
extension MusicNPMusicNowPlayingControlsViewController {
    // 0x1001aec18
    func audioBadgeImage(for trait: MusicNPAudioTrait) -> UIImage? {
        switch trait {
        case .hapticsMusic:
            return UIImage(systemName: "apple.haptics.and.music.note")
        case .hapticsMusicSlash:
            return UIImage(systemName: "apple.haptics.and.exclamationmark.triangle")
        case .hiResLossless:
            return UIImage(systemName: "apple.haptics.and.music.note.slash")
        case .dolbyAtmos:
            return UIImage(named: "detail.label.dolby.atmos", in: nil, with: nil) // guess
        case .dolbyAudio:
            return UIImage(named: "detail.label.dolby.audio", in: nil, with: nil) // guess
        case .lossy, .lossless:
            return UIImage(named: "detail.label.lossless", in: nil, with: nil) // guess
        case .none:
            return nil
        case .spatialAudio, .unset:
            return UIImage(systemName: "person.spatialaudio.stereo.fill")
        }
    }

    // 0x1001aedec
    func audioBadgeTitle(for trait: MusicNPAudioTrait) -> String? {
        switch trait {
        case .hapticsMusic:
            return String(localized: "Haptics Unavailable")
        case .hapticsMusicSlash:
            return String(localized: "Music Haptics")
        case .hiResLossless:
            return String(localized: "Haptics Paused")
        case .dolbyAtmos, .dolbyAudio:
            return nil
        case .lossy:
            return String(localized: "Hi\u{2011}Res\u{00A0}Lossless")
        case .lossless:
            return String(localized: "Lossless")
        case .none:
            return nil
        case .spatialAudio, .unset:
            return String(localized: "Spatial Audio")
        }
    }

    // 0x1001adf3c
    func updatePlayingItemAudioTraitBadge(source: MusicNPAudioBadgeSource) {
        let trait = source.musicNPAudioTrait
        let tint = MusicNPNowPlayingTransitionsButton.DAT_1014d2dc0
        guard let button = playingItemAudioTraitButton else { return }

        var configuration: UIButton.Configuration?
        var identifier: String?

        switch trait {
        case .dolbyAtmos, .dolbyAudio:
            var plain = UIButton.Configuration.plain()
            var background = UIBackgroundConfiguration.clear()
            background.backgroundColor = UIColor.clear
            plain.background = background
            let font = UIFont.preferredFont(forTextStyle: .caption1, compatibleWith: UITraitCollection(preferredContentSizeCategory: .extraExtraLarge))
            plain.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(font: font)
            if let image = audioBadgeImage(for: trait) {
                plain.image = image.withTintColor(tint, renderingMode: .alwaysOriginal)
            }
            configuration = plain
            identifier = "nowPlayingAudioBadgeDolbyButton"
        case .none, .unset:
            configuration = nil
        case .spatialAudio:
            var plain = UIButton.Configuration.plain()
            var background = UIBackgroundConfiguration.clear()
            background.backgroundColor = UIColor.clear
            plain.background = background
            if let image = audioBadgeImage(for: trait) {
                plain.image = image.withTintColor(tint, renderingMode: .alwaysOriginal)
                plain.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(textStyle: .caption2, scale: .medium)
                var attributes = AttributeContainer()
                attributes.font = UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: .caption1).pointSize, weight: .medium)
                if let title = audioBadgeTitle(for: trait) {
                    plain.attributedTitle = AttributedString(title, attributes: attributes)
                }
            }
            plain.contentInsets = .zero
            plain.imagePadding = 4
            configuration = plain
            identifier = "nowPlayingAudioBadgeSpatialButton"
        default:
            var bordered = UIButton.Configuration.borderedTinted()
            let glow = MusicNPNowPlayingShuffleButton.source?.isGlowTraitOn(traitCollection) ?? false
            let color = glow ? MusicNPNowPlayingTransitionsButton.DAT_1014d2da8 : UIColor.tertiaryLabel
            let font = UIFont.preferredFont(forTextStyle: .caption2, weight: .bold)
            bordered.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(font: font, scale: .medium)
            if let image = audioBadgeImage(for: trait) {
                bordered.image = image.withTintColor(color, renderingMode: .alwaysOriginal)
            }
            var attributes = AttributeContainer()
            attributes.font = UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: .caption2).pointSize, weight: .medium)
            attributes.foregroundColor = color
            if let title = audioBadgeTitle(for: trait) {
                bordered.attributedTitle = AttributedString(title, attributes: attributes)
            }
            bordered.contentInsets = NSDirectionalEdgeInsets(top: 2.5, leading: 7, bottom: 2.5, trailing: 7)
            bordered.imagePadding = 4
            bordered.background.cornerRadius = 5
            configuration = bordered
            identifier = "nowPlayingAudioBadgeLosslessButton"
        }

        button.configuration = configuration
        if let identifier { button.accessibilityIdentifier = identifier }
        button.isUserInteractionEnabled = (0x66 >> UInt(source.musicNPAudioTrait.rawValue)) & 1 == 1
        button.layoutIfNeeded()
        view.setNeedsLayout()
    }
}
