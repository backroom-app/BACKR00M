import UIKit

class MusicNPNoAnimationLayer: CALayer {
    override func action(forKey event: String) -> (any CAAction)? {
        nil
    }
}

final class MusicNPNoAnimationGradientLayer: CAGradientLayer {
    override func action(forKey event: String) -> (any CAAction)? {
        nil
    }
}

final class MusicNPLineProgressGradientLayer: CALayer {
    enum Direction: UInt8 {
        case leadingToTrailing = 0
        case trailingToLeading = 1
    }

    var outerPadding: CGSize? {
        didSet {
            outerPaddingDidChange(from: oldValue)
        }
    }
    var horizontalPaddingLayer: CALayer?
    var gradientLayer: CAGradientLayer
    var fillLayer: CALayer
    var color: CGColor
    var featherWidth: CGFloat
    var direction: Direction

    // 0x100e6c13c
    init(kind: UInt8, specs: MusicNPLyricsSpecs, direction: UInt8, on lineLayer: CALayer) {
        let font = specs.titleFont as CTFont
        let lineHeight = (CTFontGetAscent(font) + CTFontGetDescent(font)) * specs.metric108 + specs.metric238 * 2
        let pad = abs(lineHeight - lineLayer.frame.height) * 0.5
        let x: CGFloat
        let y: CGFloat
        if direction == 1 {
            x = pad * 0.5 + lineLayer.frame.width
            y = -pad
        } else {
            x = -pad
            y = -pad
        }
        let height = pad * 2 + lineLayer.frame.height
        outerPadding = nil
        horizontalPaddingLayer = nil
        gradientLayer = MusicNPNoAnimationGradientLayer()
        fillLayer = MusicNPNoAnimationLayer()
        color = kind == 1 ? specs.color1E0 : specs.color1D0
        featherWidth = specs.metric250
        self.direction = direction != 0 ? .trailingToLeading : .leadingToTrailing
        super.init()
        frame = CGRect(x: x, y: y, width: pad, height: height)
        masksToBounds = true
        addSublayer(fillLayer)
        addSublayer(gradientLayer)
        let trailing = self.direction == .trailingToLeading
        gradientLayer.startPoint = CGPoint(x: trailing ? 1 : 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: trailing ? 0 : 1, y: 0)
        layoutGradientLayers()
        updateColors()
        lineLayer.addSublayer(self)
    }

    override init(layer: Any) {
        let other = layer as? MusicNPLineProgressGradientLayer
        outerPadding = other?.outerPadding
        horizontalPaddingLayer = other?.horizontalPaddingLayer
        gradientLayer = other?.gradientLayer ?? MusicNPNoAnimationGradientLayer()
        fillLayer = other?.fillLayer ?? MusicNPNoAnimationLayer()
        color = other?.color ?? CGColor(gray: 1, alpha: 1)
        featherWidth = other?.featherWidth ?? 0
        direction = other?.direction ?? .leadingToTrailing
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x100ef6320
    func outerPaddingDidChange(from oldValue: CGSize?) {
        if oldValue == outerPadding {
            return
        }
        masksToBounds = outerPadding == nil
        if outerPadding == nil {
            horizontalPaddingLayer?.removeFromSuperlayer()
            horizontalPaddingLayer = nil
        } else if horizontalPaddingLayer == nil {
            let padding = MusicNPNoAnimationLayer()
            padding.backgroundColor = color
            addSublayer(padding)
            horizontalPaddingLayer = padding
        }
        setNeedsLayout()
    }

    // 0x100ef6458
    override func layoutSublayers() {
        super.layoutSublayers()
        layoutGradientLayers()
    }

    // 0x100ef6580
    func layoutGradientLayers() {
        let gradientX: CGFloat
        let gradientWidth = featherWidth
        let fillX: CGFloat
        if direction == .trailingToLeading {
            gradientX = 0
            fillX = featherWidth
        } else {
            gradientX = bounds.width - featherWidth
            fillX = gradientX > 0 ? 0 : gradientX
        }
        let verticalPadding = outerPadding?.height ?? 0
        gradientLayer.frame = CGRect(x: gradientX, y: -verticalPadding, width: gradientWidth, height: verticalPadding * 2 + bounds.height)
        let fillWidth = bounds.width - featherWidth
        fillLayer.frame = CGRect(x: fillX, y: 0, width: fillWidth >= 0 ? fillWidth : 0, height: bounds.height)
        guard let outerPadding, let padding = horizontalPaddingLayer else {
            return
        }
        let x = direction == .trailingToLeading ? fillLayer.frame.maxX : fillLayer.frame.minX - outerPadding.width
        padding.frame = CGRect(x: x, y: -outerPadding.height, width: outerPadding.width, height: outerPadding.height * 2)
    }

    // 0x100ef6778
    func updateColors() {
        gradientLayer.colors = [color, color.copy(alpha: 0)].compactMap { $0 }
        fillLayer.backgroundColor = color
    }
}

@MainActor
protocol MusicNPSyncedLyricsLineContentLayer: CALayer {
    func setSelected(_ selected: Bool, animated: Bool)
    func size(selected: Bool, fitting size: CGSize) -> CGSize
    func cancelAnimations()
}

class MusicNPSyncedLyricsLineLayer: MusicNPNoAnimationLayer {
    static let blurKeyPath = "filters.gaussianBlur.inputRadius"
    static let brightnessKeyPath = "filters.colorBrightness.inputAmount"

    var specs: MusicNPLyricsSpecs
    var line: (any MusicNPSyncedLyricsLine)? {
        didSet {
            nonisolated(unsafe) let layer = self
            MainActor.assumeIsolated { layer.installContentLayer() }
        }
    }
    var transliteratedLine: (any MusicNPSyncedLyricsLine)?
    var translatedLine: (any MusicNPSyncedLyricsLine)?
    var alignment: NSTextAlignment = .natural
    var isScrolling: Bool = true
    var isSelected: Bool = false
    var containerLayer = MusicNPNoAnimationLayer()
    var contentLayer: (any MusicNPSyncedLyricsLineContentLayer)?
    var backgroundLayer: CALayer?
    var blurFilter: NSObject
    var blurRadius: CGFloat = 0
    var isLineFocused: Bool = false
    var brightnessFilter: NSObject?
    var previousBlurRadius: CGFloat?
    var isHighlighted: Bool = false

    @MainActor
    init(specs: MusicNPLyricsSpecs, line: (any MusicNPSyncedLyricsLine)?) {
        self.specs = specs
        self.line = line
        self.blurFilter = MusicNPLayerPropertyAnimator.source?.filter(ofType: "gaussianBlur") ?? NSObject()
        super.init()
        addSublayer(containerLayer)
        setAffineTransform(self.specs.deselectedTransform) // 0x100ea4110 // guess
        shouldRasterize = true
        rasterizationScale = CGFloat(self.specs.metric08)
        blurFilter.setValue(NSNumber(value: 0), forKey: "inputRadius")
        let brightness = MusicNPLayerPropertyAnimator.source?.filter(ofType: "colorBrightness") ?? NSObject()
        brightness.setValue(NSNumber(value: 0), forKey: "inputAmount")
        filters = [blurFilter, brightness]
        brightnessFilter = brightness
    }

    override init(layer: Any) {
        let other = layer as? MusicNPSyncedLyricsLineLayer
        specs = other?.specs ?? MusicNPLyricsSpecs.defaultSpecs()
        line = other?.line
        transliteratedLine = other?.transliteratedLine
        translatedLine = other?.translatedLine
        alignment = other?.alignment ?? .natural
        isScrolling = other?.isScrolling ?? true
        isSelected = other?.isSelected ?? false
        blurFilter = other?.blurFilter ?? NSObject()
        blurRadius = other?.blurRadius ?? 0
        isLineFocused = other?.isLineFocused ?? false
        brightnessFilter = other?.brightnessFilter
        previousBlurRadius = other?.previousBlurRadius
        isHighlighted = other?.isHighlighted ?? false
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x100e9db28
    override func layoutSublayers() {
        super.layoutSublayers()
        containerLayer.frame = bounds
        contentLayer?.frame = bounds
        if let backgroundLayer {
            let pad = specs.metric2A8
            backgroundLayer.frame = CGRect(x: -pad, y: -pad, width: bounds.width + pad * 2, height: bounds.height + pad * 2) // guess
        }
    }

    // 0x100e9cdac
    @MainActor
    func updateHighlight(from previous: Bool) {
        if previous == isHighlighted {
            return
        }
        let background: CALayer
        if let existing = backgroundLayer {
            background = existing
        } else {
            let created = CALayer()
            created.backgroundColor = specs.color290
            created.opacity = 0
            created.cornerCurve = .continuous
            created.cornerRadius = specs.metric2A0
            insertSublayer(created, at: 0)
            backgroundLayer = created
            background = created
        }
        if isHighlighted {
            previousBlurRadius = blurRadius
            setBlurRadius(0, animated: true)
        } else if let saved = previousBlurRadius {
            setBlurRadius(saved, animated: true)
        }
        let highlighted = isHighlighted
        let delay = highlighted ? 0 : 0.1
        let fadeCurve: MusicNPLayerPropertyAnimator.AnimationCurve = highlighted
            ? .timingFunction(c1x: 0, c1y: 0, c2x: 0.55, c2y: 1.0, duration: 0.2)
            : .timingFunction(c1x: 0.25, c1y: 0.1, c2x: 0.25, c2y: 0.1, duration: 0.3)
        let fade = MusicNPLayerPropertyAnimator(delay: 0, layers: [background, containerLayer], animationCurve: fadeCurve)
        fade.addAnimations {
            background.opacity = highlighted ? 1 : 0
        }
        fade.startAnimation(afterDelay: delay)
        let spring = MusicNPSyncedLyricsSpring(
            mass: highlighted ? 1.0 : 2.0,
            stiffness: highlighted ? 322.0 : 300.0,
            damping: highlighted ? 24.0 : 50.0,
            initialVelocity: 0,
            isEnabled: true
        )
        let springAnimation = spring.animation()
        _ = springAnimation.settlingDuration
        let press = MusicNPLayerPropertyAnimator(delay: 0, layers: [background, containerLayer], animationCurve: .spring(spring))
        let container = containerLayer
        let pressed = specs.pressedTransform
        press.addAnimations {
            container.setAffineTransform(highlighted ? pressed : .identity)
        }
        press.startAnimation(afterDelay: delay)
    }

    // 0x100e9e274
    @MainActor
    func setBlurRadius(_ radius: CGFloat, animated: Bool) {
        if radius == blurRadius {
            return
        }
        if !animated {
            setValue(NSNumber(value: Double(radius)), forKeyPath: Self.blurKeyPath)
        } else {
            shouldRasterize = false
            let animator = MusicNPLayerPropertyAnimator(
                delay: 0,
                layers: [],
                animationCurve: .timingFunction(c1x: 0.33, c1y: 0, c2x: 0.2, c2y: 0.1, duration: 0.12)
            )
            animator.addAnimations(to: self, keyPath: Self.blurKeyPath) { [weak self] in
                self?.setValue(NSNumber(value: Double(radius)), forKeyPath: Self.blurKeyPath)
            }
            animator.startAnimation(afterDelay: nil)
        }
        blurRadius = radius
    }

    // 0x100e9e5a0
    @MainActor
    func setFocused(_ focused: Bool, animated: Bool) {
        if isSelected {
            return
        }
        if brightnessFilter == nil {
            let filter = MusicNPLayerPropertyAnimator.source?.filter(ofType: "colorBrightness") ?? NSObject()
            filter.setValue(NSNumber(value: 0), forKey: "inputAmount")
            filters = [blurFilter, filter]
            brightnessFilter = filter
        }
        let amount = specs.flag2F4 ? -1 : 1
        if !animated {
            setValue(NSNumber(value: focused ? amount : 0), forKeyPath: Self.brightnessKeyPath)
            let blur: NSNumber = focused ? NSNumber(value: 0) : NSNumber(value: Double(blurRadius))
            setValue(blur, forKeyPath: Self.blurKeyPath)
        } else {
            shouldRasterize = false
            let animator = MusicNPLayerPropertyAnimator(
                delay: 0,
                layers: [],
                animationCurve: .timingFunction(c1x: 0.33, c1y: 0, c2x: 0.2, c2y: 0.1, duration: 0.12)
            )
            animator.addAnimations(to: self, keyPath: Self.brightnessKeyPath) { [weak self] in
                self?.setValue(NSNumber(value: focused ? amount : 0), forKeyPath: Self.brightnessKeyPath)
            }
            let radius = blurRadius
            animator.addAnimations(to: self, keyPath: Self.blurKeyPath) { [weak self] in
                let blur: NSNumber = focused ? NSNumber(value: 0) : NSNumber(value: Double(radius))
                self?.setValue(blur, forKeyPath: Self.blurKeyPath)
            }
            animator.startAnimation(afterDelay: nil)
        }
        isLineFocused = focused
    }
}

extension MusicNPSyncedLyricsLineLayer {
    @MainActor
    final class Line {
        var words: [Word] = []
        var text: String = ""
        var characterRange = NSRange(location: 0, length: 0)
        var isTransliteration: Bool = false
        var animationKind: UInt8 = 0
        var direction: UInt8 = 0
        var startTime: Double = 0
        var endTime: Double = 0
        var frame: CGRect = .zero
        var layer: LineLayer?
        var ignoreProgress: Bool = false
        var lastProgressedToSyllable: Syllable?
        var maxSublayerHeight: CGFloat = 0

        // 0x100e6b260
        @discardableResult
        func makeLayer(color: CGColor, kind: UInt8, specs: MusicNPLyricsSpecs, animator: MusicNPLayerPropertyAnimator? = nil) -> LineLayer {
            let previousMaxSublayerHeight = maxSublayerHeight
            maxSublayerHeight = frame.height
            let lineLayer: LineLayer
            let container: CALayer
            if let existing = layer {
                lineLayer = existing
                updateLineLayer(existing, color: color, kind: kind, specs: specs)
                container = existing.mask ?? existing.sublayers?.first ?? MusicNPNoAnimationLayer() // 0x100e69a50
                let lineFrame = frame
                let animations = {
                    lineLayer.frame = lineFrame
                    container.frame = CGRect(x: 0, y: 0, width: lineFrame.width, height: lineFrame.height)
                }
                if let animator {
                    animator.addAnimations(to: [lineLayer, container]) { // 0x100e6cb60
                        animations()
                    }
                } else {
                    animations()
                }
            } else {
                lineLayer = LineLayer(kind: kind, specs: specs, direction: direction, animationKind: animationKind, frame: frame)
                if animationKind == 0 {
                    let background = MusicNPNoAnimationLayer()
                    background.backgroundColor = color
                    lineLayer.addSublayer(background)
                    lineLayer.backgroundColorLayer = background
                    lineLayer.gradientLayer = MusicNPLineProgressGradientLayer(kind: kind, specs: specs, direction: direction, on: lineLayer)
                }
                lineLayer.name = "LineLayer " + text
                container = MusicNPNoAnimationLayer()
                container.frame = CGRect(x: 0, y: 0, width: frame.width, height: frame.height)
                layer = lineLayer
            }
            let parameters = animationKind == 1 ? Word.CrossfadeAnimationParameters(defaultColor: color, selectedColor: kind == 1 ? specs.color1E0 : specs.color1D0) : nil
            for word in words {
                if word.layer == nil {
                    CATransaction.begin()
                    CATransaction.setDisableActions(true)
                    // 0x100e6bc64
                    let wordLayer = word.makeLayer(specs: specs, crossfadeAnimationParameters: parameters, animator: animator)
                    container.addSublayer(wordLayer)
                    if maxSublayerHeight < wordLayer.frame.height {
                        maxSublayerHeight = wordLayer.frame.height
                    }
                    CATransaction.commit()
                } else {
                    let wordLayer = word.makeLayer(specs: specs, crossfadeAnimationParameters: parameters, animator: animator)
                    container.addSublayer(wordLayer)
                    if maxSublayerHeight < wordLayer.frame.height {
                        maxSublayerHeight = wordLayer.frame.height
                    }
                }
            }
            if animationKind == 1 {
                lineLayer.addSublayer(container)
            } else {
                lineLayer.mask = container
            }
            if maxSublayerHeight != previousMaxSublayerHeight, let gradient = lineLayer.gradientLayer {
                let font = specs.titleFont as CTFont
                let lineHeight = (CTFontGetAscent(font) + CTFontGetDescent(font)) * specs.metric108 + specs.metric238 * 2 // 0x100e06b70
                let pad = abs(lineHeight - frame.height) * 0.5
                var rect = gradient.frame
                rect.size.height = pad * 2 + maxSublayerHeight // 0x100e6ba2c
                gradient.frame = rect
            }
            return lineLayer
        }

        // 0x100e6bb08
        func updateLineLayer(_ lineLayer: LineLayer, color: CGColor, kind: UInt8, specs: MusicNPLyricsSpecs) {
            lineLayer.backgroundColorLayer?.backgroundColor = color
            lineLayer.kind = kind
            lineLayer.specs = specs
            guard let gradient = lineLayer.gradientLayer else {
                return
            }
            let previous = gradient.color
            gradient.color = kind == 1 ? specs.color1E0 : specs.color1D0
            if previous != gradient.color {
                gradient.updateColors() // 0x100ef6778
            }
        }

        // 0x100e6ad48
        func wordAndNextWord(at time: Double) -> (Word, Word?)? {
            for (index, word) in words.enumerated() {
                let start = word.syllables.first?.startTime ?? 0
                let end = word.syllables.last?.endTime ?? 0
                if (start..<end).contains(time) {
                    return (word, words.indices.contains(index + 1) ? words[index + 1] : nil)
                }
            }
            return nil
        }

        // 0x100e6be30
        var syllables: [Syllable] {
            words.flatMap { $0.syllables }
        }

        // 0x100e6a100
        func setProgress(_ time: Double, specs: MusicNPLyricsSpecs) {
            for word in words {
                if !isTransliteration {
                    for syllable in word.syllables {
                        syllable.setAnimationState(isBefore: time < syllable.startTime, specs: specs)
                    }
                }
                if animationKind == 1 {
                    word.setCrossfadeProgress(time: time)
                } else {
                    word.setEmphasisProgress(time: time, specs: specs)
                }
            }
            if ignoreProgress || animationKind != 0 {
                return
            }
            guard let lineLayer = layer, let gradient = lineLayer.gradientLayer else {
                return
            }
            let font = specs.titleFont as CTFont
            let lineHeight = (CTFontGetAscent(font) + CTFontGetDescent(font)) * specs.metric108 + specs.metric238 * 2
            let pad = abs(lineHeight - frame.height) * 0.5
            let feather = specs.metric250
            var rect = gradient.frame
            if endTime > time {
                if time < startTime {
                    lastProgressedToSyllable = nil
                    if direction == 1 {
                        rect.origin.x = pad * 0.5 + frame.width
                    } else {
                        rect.size.width = pad
                    }
                    gradient.frame = rect
                    gradient.setNeedsDisplay()
                    return
                }
                let found = wordAndNextWord(at: time)
                let all = syllables
                var syllable: Syllable?
                var nextSyllable: Syllable?
                for (index, candidate) in all.enumerated() where (candidate.startTime..<candidate.endTime).contains(time) {
                    syllable = candidate
                    nextSyllable = all.indices.contains(index + 1) ? all[index + 1] : nil
                    break
                }
                guard let (word, nextWord) = found, let syllable else {
                    gradient.setNeedsDisplay()
                    return
                }
                if let last = lastProgressedToSyllable, last === syllable {
                    return
                }
                let boundary = direction == 1 ? words.first?.syllables.first : words.last?.syllables.last
                let factor: CGFloat
                if let boundary, boundary === syllable {
                    factor = 1
                } else {
                    let wordLength = syllable.correspondingLyricSyllable.wordLength
                    if wordLength != 0 && wordLength < 3 {
                        factor = 0.5
                    } else if nextSyllable != nil && syllable.correspondingLyricSyllable.text.count < 3 {
                        factor = 0.25
                    } else {
                        factor = 0.12
                    }
                }
                if direction == 1 {
                    let x = word.frame.origin.x + syllable.frame.origin.x - feather * factor - pad
                    rect = CGRect(x: x, y: rect.minY, width: frame.width - x, height: rect.height)
                } else {
                    let reach: CGFloat
                    if let nextWord, syllable.correspondingLyricSyllable == word.syllables.last?.correspondingLyricSyllable {
                        reach = nextWord.frame.origin.x
                    } else {
                        reach = word.frame.origin.x + syllable.frame.maxX
                    }
                    rect.size.width = pad + (feather * factor + reach)
                }
                lineLayer.animateGradient(to: rect, duration: syllable.endTime - syllable.startTime)
                lastProgressedToSyllable = syllable
                gradient.setNeedsDisplay()
                return
            }
            if direction == 1 {
                rect = CGRect(x: -(feather + pad), y: rect.minY, width: pad + frame.width + feather, height: rect.height)
            } else {
                guard let lastWord = words.last, let lastSyllable = lastWord.syllables.last else {
                    gradient.setNeedsDisplay()
                    return
                }
                rect.size.width = pad + (feather + (lastWord.frame.origin.x + lastSyllable.frame.maxX))
            }
            gradient.frame = rect
            gradient.setNeedsDisplay()
        }

        final class LineLayer: CALayer {
            var backgroundColorLayer: CALayer?
            var gradientLayer: MusicNPLineProgressGradientLayer?
            var kind: UInt8 = 0
            var specs: MusicNPLyricsSpecs
            var direction: UInt8 = 0
            var animationKind: UInt8 = 0

            init(specs: MusicNPLyricsSpecs) {
                self.specs = specs
                super.init()
            }

            init(kind: UInt8, specs: MusicNPLyricsSpecs, direction: UInt8, animationKind: UInt8, frame: CGRect) {
                backgroundColorLayer = nil
                gradientLayer = nil
                self.kind = kind
                self.specs = specs
                self.animationKind = animationKind
                self.direction = direction
                super.init()
                self.frame = frame
            }

            override init(layer: Any) {
                let other = layer as? LineLayer
                specs = other?.specs ?? MusicNPLyricsSpecs.defaultSpecs()
                kind = other?.kind ?? 0
                direction = other?.direction ?? 0
                animationKind = other?.animationKind ?? 0
                super.init(layer: layer)
            }

            required init?(coder: NSCoder) {
                fatalError("init(coder:) has not been implemented")
            }

            // 0x100e6b028
            @MainActor
            func animateGradient(to rect: CGRect, duration: Double) {
                guard let gradient = gradientLayer else {
                    return
                }
                let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [gradient], animationCurve: .linear(duration: duration))
                animator.addAnimations {
                    gradient.frame = rect
                    _ = gradient.perform(NSSelectorFromString("layoutBelowIfNeeded"))
                }
                animator.startAnimation(afterDelay: 0)
            }

            // 0x100e6c6c8
            override func layoutSublayers() {
                super.layoutSublayers()
                if let background = backgroundColorLayer {
                    background.frame = CGRect(
                        x: -frame.width,
                        y: -frame.height,
                        width: frame.width * 3.0,
                        height: frame.height * 3.0
                    )
                }
                if let gradient = gradientLayer {
                    gradient.outerPadding = frame.size
                }
            }
        }
    }
}

final class MusicNPSyncedLyricsLineView: UIControl {
    var lineLayer: MusicNPSyncedLyricsLineLayer
    var layoutAnimator: MusicNPLayerPropertyAnimator?

    init(lineLayer: MusicNPSyncedLyricsLineLayer) {
        self.lineLayer = lineLayer
        super.init(frame: .zero)
        layer.addSublayer(lineLayer)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x100ee2014
    override var isHighlighted: Bool {
        get { super.isHighlighted }
        set {
            super.isHighlighted = newValue
            let previous = lineLayer.isHighlighted
            lineLayer.isHighlighted = isHighlighted
            lineLayer.updateHighlight(from: previous)
        }
    }

    // 0x100ee2524
    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let selected = isSelected
        guard let content = lineLayer.contentLayer else {
            return .zero
        }
        return content.size(selected: selected, fitting: size)
    }
}

extension MusicNPSyncedLyricsVisualExperienceManager {
    // 0x100ed1f9c
    func updateBlur(for visible: [MusicNPSyncedLyricsLineView]?) {
        guard let controller = delegate else {
            return
        }
        guard specs.lineBlurEnabled, controller.traitCollection.accessibilityContrast != .high else {
            for lineView in blurredLineViews {
                let layer = lineView.lineLayer
                if layer.blurRadius != 0 {
                    layer.setValue(NSNumber(value: 0.0), forKeyPath: MusicNPSyncedLyricsLineLayer.blurKeyPath)
                    layer.blurRadius = 0
                }
                blurredLineViews.remove(lineView)
            }
            return
        }
        if mode == .scroll {
            return
        }
        var lines: [MusicNPSyncedLyricsLineView]
        if let visible {
            lines = visible
        } else {
            let scrollView = controller.scrollView
            let height = controller.containerHeight > 0 ? controller.containerHeight : controller.view.frame.height
            let frame = controller.view.frame
            let rect = CGRect(x: scrollView.contentOffset.x, y: scrollView.contentOffset.y, width: frame.width, height: height)
            if let selected = manager?.selectedLines, !selected.isEmpty {
                lines = lineViews.filter { $0.frame.intersects(rect) }
            } else if !lineViews.isEmpty {
                lines = lineViews.filter { $0.frame.intersects(rect) }
            } else {
                return
            }
        }
        var previouslyBlurred = blurredLineViews
        for (index, lineView) in lines.enumerated() {
            let selected = manager?.selectedLines ?? []
            if let first = selected.first, let last = selected.last, let line = lineView.lineLayer.line {
                if line is any MusicNPSyncedLyricsSongwritersLine, last.index == line.index - 1 {
                    lineView.lineLayer.setBlurRadius(0, animated: true)
                    blurredLineViews.remove(lineView)
                } else {
                    let level: Double
                    if last.index < line.index {
                        level = Double(line.index - last.index) + 1.0
                    } else if line.index < first.index {
                        level = 3.0
                    } else {
                        level = 0.0
                    }
                    lineView.lineLayer.setBlurRadius(min(level, 4.0), animated: true)
                }
            } else {
                let radius = min(Double(index + 3), 4.0)
                let layer = lineView.lineLayer
                if radius != layer.blurRadius {
                    layer.shouldRasterize = false
                    let animator = MusicNPLayerPropertyAnimator(
                        delay: 0,
                        layers: [],
                        animationCurve: .timingFunction(c1x: 0.33, c1y: 0, c2x: 0.2, c2y: 0.1, duration: 0.12)
                    )
                    animator.addAnimations(to: layer, keyPath: MusicNPSyncedLyricsLineLayer.blurKeyPath) { [weak layer] in
                        layer?.setValue(NSNumber(value: radius), forKeyPath: MusicNPSyncedLyricsLineLayer.blurKeyPath)
                    }
                    animator.startAnimation(afterDelay: nil)
                    layer.blurRadius = radius
                }
                blurredLineViews.insert(lineView)
            }
            previouslyBlurred.remove(lineView)
        }
        for lineView in previouslyBlurred {
            let layer = lineView.lineLayer
            if layer.blurRadius != 0 {
                layer.setValue(NSNumber(value: 0.0), forKeyPath: MusicNPSyncedLyricsLineLayer.blurKeyPath)
                layer.blurRadius = 0
            }
            blurredLineViews.remove(lineView)
        }
    }
}
