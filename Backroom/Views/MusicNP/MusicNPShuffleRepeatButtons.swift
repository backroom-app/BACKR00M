import UIKit

@MainActor
protocol MusicNPShuffleRepeatSource {
    var glowTraitDefinition: any UITraitDefinition.Type { get }
    func isGlowTraitOn(_ traits: UITraitCollection) -> Bool
}

@MainActor
final class MusicNPNowPlayingShuffleButton: MusicNPHitMyRectButton {
    var shuffleType: UInt = 0
    var defaultColor: UIColor?
    var selectedColor: UIColor?
    var selectedBackgroundColor: UIColor?
    var dimmedBackgroundColor: UIColor?
    var isGlowEnabled: Bool = false

    static var source: (any MusicNPShuffleRepeatSource)?

    // 0x1007874e4
    override init(frame: CGRect) {
        super.init(frame: frame)
        setImage(UIImage(systemName: "shuffle"), for: .normal)
        let font = UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: .subheadline).pointSize, weight: .bold)
        setPreferredSymbolConfiguration(UIImage.SymbolConfiguration(font: font, scale: .large), forImageIn: .normal)
        accessibilityIdentifier = "nowPlayingShuffleButton"
        if let def = Self.source?.glowTraitDefinition {
            registerForTraitChanges([def]) { (self: MusicNPNowPlayingShuffleButton, _: UITraitCollection) in
                self.updateAppearance()
            }
        }
        updateAppearance()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    // 0x10003a02c
    func updateAppearance() {
        precondition(shuffleType <= 2)
        isSelected = (6 >> shuffleType) & 1 == 1
        tintColor = isSelected ? selectedColor : defaultColor
        var opacity: Float = 0
        if isSelected && isGlowEnabled {
            if Self.source?.isGlowTraitOn(traitCollection) == true { opacity = Float(bitPattern: 0x3ecccccd) }
        }
        layer.shadowColor = UIColor.white.cgColor
        layer.shadowOpacity = opacity
        layer.shadowOffset = .zero
        layer.shadowRadius = 6
    }
}

@MainActor
final class MusicNPNowPlayingRepeatButton: MusicNPHitMyRectButton {
    var repeatType: UInt = 0
    var defaultColor: UIColor?
    var selectedColor: UIColor?
    var selectedBackgroundColor: UIColor?
    var dimmedBackgroundColor: UIColor?
    var isGlowEnabled: Bool = false

    static var source: (any MusicNPShuffleRepeatSource)?

    // 0x100933710
    override init(frame: CGRect) {
        super.init(frame: frame)
        setImage(Self.image(for: repeatType), for: .normal)
        let font = UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: .subheadline).pointSize, weight: .bold)
        setPreferredSymbolConfiguration(UIImage.SymbolConfiguration(font: font, scale: .large), forImageIn: .normal)
        layer.cornerCurve = .continuous
        layer.cornerRadius = 7
        accessibilityIdentifier = "nowPlayingRepeatButton"
        if let def = Self.source?.glowTraitDefinition {
            registerForTraitChanges([def]) { (self: MusicNPNowPlayingRepeatButton, _: UITraitCollection) in
                self.updateAppearance()
            }
        }
        updateAppearance()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    // 0x10003a6dc
    static func image(for type: UInt) -> UIImage? {
        switch type {
        case 0, 2: return UIImage(systemName: "repeat")
        case 1: return UIImage(systemName: "repeat.1")
        default: preconditionFailure("MPRepeatType \(type)")
        }
    }

    // 0x10003a3b8
    func updateAppearance() {
        let glowOn = Self.source?.isGlowTraitOn(traitCollection) == true
        precondition(repeatType <= 2)
        isSelected = (6 >> repeatType) & 1 == 1
        setImage(Self.image(for: repeatType), for: .normal)
        tintColor = isSelected ? selectedColor : defaultColor
        let glow = isSelected && isGlowEnabled && glowOn
        layer.shadowColor = UIColor.white.cgColor
        layer.shadowOpacity = glow ? Float(bitPattern: 0x3ecccccd) : 0
        layer.shadowOffset = .zero
        layer.shadowRadius = 6
    }
}

@MainActor
extension MusicNPMusicNowPlayingControlsViewController {
    // 0x1001bec88
    func updateShuffleAndRepeatButtonsVisibility() {
        if MusicNPNowPlayingContentView.layoutFlag(currentLayoutType.rawValue) {
            if let nowPlaying {
                let shuffleType: UInt = nowPlaying.isShuffled ? 1 : 0
                if shuffleButton.shuffleType != shuffleType {
                    shuffleButton.shuffleType = shuffleType
                    shuffleButton.updateAppearance()
                }
                let repeatType: UInt = switch nowPlaying.repeatMode {
                case .off: 0
                case .one: 1
                case .all: 2
                }
                if repeatButton.repeatType != repeatType {
                    repeatButton.repeatType = repeatType
                    repeatButton.updateAppearance()
                }
                shuffleButton.isHidden = false
                repeatButton.isHidden = false
            }
        } else {
            shuffleButton.isHidden = true
            repeatButton.isHidden = true
        }
        updateQueueButton()
    }
}
