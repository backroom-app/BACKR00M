import UIKit
import os

@MainActor
protocol MusicNPNowPlayingTransitionsSource {
    var transitionStyleForCatalogPlayback: Int { get }
    var glowTraits: [UITrait] { get }
    func glowTraitIsSet(_ traitCollection: UITraitCollection) -> Bool
    var unselectedGlowTint: UIColor { get }
}

@MainActor
struct MusicNPDefaultTransitionsSource: MusicNPNowPlayingTransitionsSource {
    var transitionStyleForCatalogPlayback: Int { 0 }
    var glowTraits: [UITrait] { [UITraitUserInterfaceStyle.self] }
    func glowTraitIsSet(_ traitCollection: UITraitCollection) -> Bool {
        traitCollection.userInterfaceStyle == .dark
    }
    var unselectedGlowTint: UIColor { MusicNPNowPlayingTransitionsButton.DAT_1014d2da8 }
}

@MainActor
final class MusicNPNowPlayingTransitionsButton: UIButton {
    static var source: any MusicNPNowPlayingTransitionsSource = MusicNPDefaultTransitionsSource()

    // 0x1005c45b8
    static let DAT_1014d2da8: UIColor = UIColor.white.withAlphaComponent(0.45)

    // 0x1005c4418
    static let DAT_1014d2dc0: UIColor = UIColor.tertiaryLabel

    var buttonState: MusicNPNowPlayingQueueHeaderView.QueueButtonState
    var transitionStyle: Int
    var defaultColor: UIColor?
    var selectedColor: UIColor?
    var selectedBackgroundColor: UIColor?

    // 0x10034dc50
    static let logger = Logger(subsystem: "com.apple.amp.Music", category: "SmartTransition")

    // 0x10023cf74
    override init(frame: CGRect) {
        buttonState = MusicNPNowPlayingQueueHeaderView.QueueButtonState(rawValue: 0)!
        transitionStyle = Self.source.transitionStyleForCatalogPlayback
        defaultColor = nil
        selectedColor = nil
        selectedBackgroundColor = nil
        super.init(frame: frame)
        let normal = Self.image(transitionStyle: transitionStyle, flag: buttonState.rawValue == 2, traitCollection: traitCollection)
        var selected = Self.image(transitionStyle: transitionStyle, flag: false, traitCollection: traitCollection)
        if let image = selected {
            selected = image.withRenderingMode(.alwaysTemplate).withTintColor(.black)
        }
        setImage(normal, for: [])
        setImage(selected, for: .selected)
        updateAccessibility()
        updateAppearance()
        adjustsImageSizeForAccessibilityContentSizeCategory = true
        layer.cornerCurve = .continuous
        layer.cornerRadius = 7
        registerForTraitChanges(Self.source.glowTraits) { (button: MusicNPNowPlayingTransitionsButton, _: UITraitCollection) in
            button.updateAppearance()
        }
    }

    // 0x10023d7a8
    required init?(coder: NSCoder) {
        fatalError("Fatal error")
    }

    // 0x10027baf8
    static func image(transitionStyle: Int, flag: Bool, traitCollection: UITraitCollection) -> UIImage? {
        let skip = !flag || traitCollection.userInterfaceIdiom != .vision
        let name: String
        switch transitionStyle {
        case 0: name = "crossfade"
        case 1: name = "automix"
        default:
            Self.logger.error("Unknown MPTransitionStylePreference=\(transitionStyle)")
            name = "automix"
        }
        let image = UIImage(named: name)
        if image == nil || skip { return image }
        return image?.applyingSymbolConfiguration(.preferringMonochrome()) ?? image
    }

    // 0x10023d2b0
    func updateAppearance() {
        let glow = Self.source.glowTraitIsSet(traitCollection)
        isSelected = buttonState.rawValue == 1
        if buttonState.rawValue == 1 && glow {
            imageView?.layer.compositingFilter = CAFilter.destOut
        } else {
            imageView?.layer.compositingFilter = nil
        }
        if !glow {
            tintColor = isSelected ? selectedColor : defaultColor
            backgroundColor = isSelected ? selectedBackgroundColor : UIColor.clear
        } else {
            tintColor = isSelected ? selectedColor : Self.DAT_1014d2da8
            backgroundColor = isSelected ? selectedBackgroundColor : UIColor.clear
        }
    }

    // 0x10023d4e8
    func updateAccessibility() {
        if transitionStyle == 0 {
            accessibilityLabel = String(localized: "Crossfade")
            accessibilityIdentifier = "nowPlayingCrossfadeButton"
        } else {
            accessibilityLabel = String(localized: "AutoMix")
            accessibilityIdentifier = "nowPlayingAutoMixButton"
        }
    }
}

private enum CAFilter {
    static let destOut = "destOut"
}
