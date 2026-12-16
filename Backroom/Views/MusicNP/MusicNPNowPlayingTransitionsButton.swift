import UIKit

@MainActor
protocol MusicNPNowPlayingTransitionsSource {
    var transitionStyleForCatalogPlayback: Int { get }
    var glowTraits: [any UITrait.Type] { get }
    func glowTraitIsSet(_ traitCollection: UITraitCollection) -> Bool
    var unselectedGlowTint: UIColor { get }
}

@MainActor
struct MusicNPDefaultTransitionsSource: MusicNPNowPlayingTransitionsSource {
    var transitionStyleForCatalogPlayback: Int { 0 }
    var glowTraits: [any UITrait.Type] { [UITraitUserInterfaceStyle.self] }
    func glowTraitIsSet(_ traitCollection: UITraitCollection) -> Bool {
        traitCollection.userInterfaceStyle == .dark
    }
    var unselectedGlowTint: UIColor { .white }
}

@MainActor
final class MusicNPNowPlayingTransitionsButton: UIButton {
    static var source: any MusicNPNowPlayingTransitionsSource = MusicNPDefaultTransitionsSource()

    var buttonState: MusicNPNowPlayingQueueHeaderView.QueueButtonState
    var transitionStyle: Int
    var defaultColor: UIColor?
    var selectedColor: UIColor?
    var selectedBackgroundColor: UIColor?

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
        clipsToBounds = true
        layer.cornerCurve = .continuous
        layer.cornerRadius = 7
        registerForTraitChanges(Self.source.glowTraits + [UITraitUserInterfaceStyle.self]) { (button: MusicNPNowPlayingTransitionsButton, _: UITraitCollection) in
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
        default: return nil
        }
        let image = UIImage(named: name)
        if image == nil || skip { return image }
        return image?.applyingSymbolConfiguration(.preferringMulticolor()) ?? image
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
            tintColor = isSelected ? selectedColor : Self.source.unselectedGlowTint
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
    static let destOut: Any = "destOut"
}
