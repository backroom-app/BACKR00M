import UIKit

struct MusicNPSyncedLyricsSpring {
    var mass: Double
    var stiffness: Double
    var damping: Double
    var initialVelocity: Double
    var isEnabled: Bool
    var duration: Double? = nil

    func animation() -> CASpringAnimation {
        let animation = CASpringAnimation()
        animation.mass = mass
        animation.stiffness = stiffness
        animation.damping = damping
        return animation
    }
}

struct MusicNPLyricsSpringTimingParameters {
    let mass: Double
    let stiffness: Double
    let damping: Double
}

struct MusicNPLyricsSpecs {
    var isStatic: Bool
    var metric08: Double
    var firstLineStartingPosition: Double
    var anchorValue: Double
    var metric20: Double
    var metric28: Double
    var metric30: Double
    var anchorMode: UInt8
    var staticTopContentInset: Double
    var staticBottomContentInset: Double
    var metric50: Double
    var metric58: Double
    var flag60: Bool
    var metric68: Double
    var flag70: Bool
    var lineSpacing: Double
    var backgroundVocalsTopSpacing: Double
    var backgroundVocalsDeselectedTransform: CGAffineTransform
    var lineDelay: Double
    var metricC0: Double
    var modeC8: Int
    var metricD0: Double
    var flagD8: Bool
    var titleFont: UIFont
    var subtitleFont: UIFont
    var lineFont: UIFont
    var emphasizedLineFont: UIFont
    var metric100: Double
    var metric108: Double
    var calloutFont: UIFont
    var title3Font: UIFont
    var captionFont: UIFont
    var metric128: Double
    var metric130: Double
    var secondaryTitle3Font: UIFont
    var subheadlineBoldFont: UIFont
    var metric148: Double
    var metric150: Double
    var subheadlineFont: UIFont
    var color160: CGColor
    var color168: UIColor
    var color170: CGColor
    var color178: UIColor
    var color180: CGColor
    var color188: UIColor
    var color190: CGColor
    var color198: UIColor
    var color1A0: CGColor
    var color1A8: UIColor
    var color1B0: CGColor
    var color1B8: UIColor
    var color1C0: CGColor?
    var color1C8: UIColor?
    var color1D0: CGColor
    var tintColor1D8: UIColor
    var color1E0: CGColor
    var tintColor1E8: UIColor
    var deselectedTransform: CGAffineTransform
    var metric220: Double
    var color228: CGColor
    var color230: UIColor
    var metric238: Double
    var metric240: Double
    var metric248: Double
    var metric250: Double
    var pressedTransform: CGAffineTransform
    var metric288: Double
    var color290: CGColor
    var color298: UIColor
    var metric2A0: Double
    var metric2A8: Double
    var metric2B0: Int
    var instrumentalBreakViewHeight: Double
    var metric2C0: Double
    var metric2C8: Double
    var metric2D0: Double
    var vocalGroupWidthCoefficient: Double
    var metric2E0: Double
    var metric2E8: Double
    var showsVerticalScrollIndicator: Bool
    var lineBlurEnabled: Bool
    var hidePreviousLines: Bool
    var snapScrollToLines: Bool
    var flag2F4: Bool
    var autoSnapAfterScroll: Bool
    var lineChangeSpringTimingParametersValues: MusicNPLyricsSpringTimingParameters
    var scrollSpring: MusicNPSyncedLyricsSpring
    var lineSpring: MusicNPSyncedLyricsSpring
    var metric368: Double

    // 0x100eca838
    static func defaultSpecs() -> MusicNPLyricsSpecs {
        func dynamic(_ other: @escaping @Sendable () -> UIColor, _ white: UIColor) -> UIColor {
            UIColor { traits in traits.userInterfaceIdiom == .tv ? other() : white }
        }
        let label = UIColor.label
        let white = UIColor.white
        let clear = CGColor(gray: 0, alpha: 0)
        let tint = UIColor.tintColor
        return MusicNPLyricsSpecs(
            isStatic: false,
            metric08: 1.0,
            firstLineStartingPosition: 60.0,
            anchorValue: 12.0,
            metric20: 0,
            metric28: 0,
            metric30: 0,
            anchorMode: 0x40,
            staticTopContentInset: 22.0,
            staticBottomContentInset: 30.0,
            metric50: 39.0,
            metric58: 0,
            flag60: true,
            metric68: 0,
            flag70: true,
            lineSpacing: 25.0,
            backgroundVocalsTopSpacing: 15.0,
            backgroundVocalsDeselectedTransform: CGAffineTransform(scaleX: 0.9, y: 0.9),
            lineDelay: 0.05,
            metricC0: 0.5,
            modeC8: 2,
            metricD0: 0,
            flagD8: true,
            titleFont: UIFont.preferredFont(forTextStyle: .largeTitle, weight: .bold),
            subtitleFont: UIFont.preferredFont(forTextStyle: .title2, weight: .bold),
            lineFont: UIFont.systemFont(ofSize: 22, weight: .bold),
            emphasizedLineFont: UIFont.systemFont(ofSize: 22, weight: .semibold),
            metric100: 1.0,
            metric108: 1.14,
            calloutFont: UIFont.preferredFont(forTextStyle: .callout, weight: .bold),
            title3Font: UIFont.preferredFont(forTextStyle: .title3, weight: .bold),
            captionFont: UIFont.systemFont(ofSize: 14, weight: .bold),
            metric128: 7,
            metric130: 4,
            secondaryTitle3Font: UIFont.preferredFont(forTextStyle: .title3, weight: .bold),
            subheadlineBoldFont: UIFont.preferredFont(forTextStyle: .subheadline, weight: .bold),
            metric148: 5,
            metric150: 5,
            subheadlineFont: UIFont.preferredFont(forTextStyle: .subheadline),
            color160: clear,
            color168: dynamic({ label }, white),
            color170: clear,
            color178: dynamic({ label.withAlphaComponent(0.85) }, white.withAlphaComponent(0.35)),
            color180: clear,
            color188: dynamic({ label.withAlphaComponent(0.4) }, white.withAlphaComponent(0.15)),
            color190: clear,
            color198: dynamic({ label.withAlphaComponent(0.85) }, white.withAlphaComponent(0.35)),
            color1A0: clear,
            color1A8: dynamic({ label.withAlphaComponent(0.65) }, white.withAlphaComponent(0.15)),
            color1B0: clear,
            color1B8: dynamic({ label.withAlphaComponent(0.4) }, white.withAlphaComponent(0.4)),
            color1C0: nil,
            color1C8: nil,
            color1D0: clear,
            tintColor1D8: dynamic({ tint }, white),
            color1E0: clear,
            tintColor1E8: dynamic({ tint.withAlphaComponent(0.15) }, white.withAlphaComponent(0.15)),
            deselectedTransform: CGAffineTransform(scaleX: 0.98, y: 0.98),
            metric220: 0.1,
            color228: clear,
            color230: white,
            metric238: 5.0,
            metric240: 0,
            metric248: 0.4,
            metric250: 30.0,
            pressedTransform: CGAffineTransform(scaleX: 0.95, y: 0.95),
            metric288: 0.85,
            color290: clear,
            color298: UIColor(white: 1.0, alpha: 0.07),
            metric2A0: 16.0,
            metric2A8: 0,
            metric2B0: 3,
            instrumentalBreakViewHeight: 40.0,
            metric2C0: 12.0,
            metric2C8: 8.0,
            metric2D0: 2.0,
            vocalGroupWidthCoefficient: 0.85,
            metric2E0: 0.1,
            metric2E8: 0.25,
            showsVerticalScrollIndicator: true,
            lineBlurEnabled: true,
            hidePreviousLines: false,
            snapScrollToLines: false,
            flag2F4: false,
            autoSnapAfterScroll: false,
            lineChangeSpringTimingParametersValues: MusicNPLyricsSpringTimingParameters(mass: 1, stiffness: 100, damping: 18),
            scrollSpring: MusicNPSyncedLyricsSpring(mass: 1.0, stiffness: 150, damping: 30, initialVelocity: 0, isEnabled: true),
            lineSpring: MusicNPSyncedLyricsSpring(mass: 1.0, stiffness: 130, damping: 30, initialVelocity: 0, isEnabled: true),
            metric368: 0
        )
    }

    // 0x100ec95ac
    func resolved(with traits: UITraitCollection) -> MusicNPLyricsSpecs {
        var specs = self
        specs.metric08 = traits.displayScale
        specs.color168 = color168.resolvedColor(with: traits)
        specs.color178 = color178.resolvedColor(with: traits)
        specs.color188 = color188.resolvedColor(with: traits)
        specs.color198 = color198.resolvedColor(with: traits)
        specs.color1A8 = color1A8.resolvedColor(with: traits)
        specs.color1B8 = color1B8.resolvedColor(with: traits)
        specs.tintColor1D8 = tintColor1D8.resolvedColor(with: traits)
        specs.tintColor1E8 = tintColor1E8.resolvedColor(with: traits)
        specs.color160 = specs.color168.cgColor
        specs.color170 = specs.color178.cgColor
        specs.color180 = specs.color188.cgColor
        specs.color190 = specs.color198.cgColor
        specs.color1A0 = specs.color1A8.cgColor
        specs.color1B0 = specs.color1B8.cgColor
        specs.color1D0 = specs.tintColor1D8.cgColor
        specs.color1E0 = specs.tintColor1E8.cgColor
        specs.color228 = color230.resolvedColor(with: traits).cgColor
        specs.color290 = color298.resolvedColor(with: traits).cgColor
        return specs
    }

    func affectsLayout(comparedTo other: MusicNPLyricsSpecs) -> Bool {
        anchorValue != other.anchorValue
            || anchorMode != other.anchorMode
            || staticTopContentInset != other.staticTopContentInset
            || lineSpacing != other.lineSpacing
            || instrumentalBreakViewHeight != other.instrumentalBreakViewHeight
            || lineFont != other.lineFont
            || titleFont != other.titleFont
            || emphasizedLineFont != other.emphasizedLineFont
    }
}

extension UIFont {
    static func preferredFont(forTextStyle style: UIFont.TextStyle, weight: UIFont.Weight) -> UIFont {
        let descriptor = UIFontDescriptor.preferredFontDescriptor(withTextStyle: style)
        let size = descriptor.pointSize
        return UIFont.systemFont(ofSize: size, weight: weight)
    }
}
