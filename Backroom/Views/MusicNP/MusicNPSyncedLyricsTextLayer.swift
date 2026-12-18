import UIKit

struct MusicNPLyricsWord {
    enum Emphasis {
        case factor(Double)
        case none
    }

    var originalStartTime: Double
    var originalEndTime: Double
    let text: String
    let syllables: [MusicNPLyricsSyllable]
    let emphasis: Emphasis
}

extension MusicNPSyncedLyricsLineLayer {
    @MainActor
    final class Word {
        final class WordLayer: MusicNPNoAnimationLayer {}

        struct CrossfadeAnimationParameters {
            var defaultColor: CGColor
            var selectedColor: CGColor
        }

        let correspondingLyricWord: MusicNPLyricsWord
        var text: String
        var range: NSRange
        var index: Int
        var run: CTRun?
        var originalFrame: CGRect = .zero
        var frame: CGRect = .zero
        var layer: CALayer?
        var crossfadeAnimationParameters: CrossfadeAnimationParameters?
        var overlayLayer: MusicNPNoAnimationLayer?
        var syllables: [Syllable] = []
        // 0x100e7b1a8
        var animationStatus: MusicNPLyricsAnimationStatus = .initialState
        var widthOffset: CGFloat = 0
        var deglowAnimator: MusicNPLayerPropertyAnimator?
        var xOffset: CGFloat = 0

        init(correspondingLyricWord: MusicNPLyricsWord, text: String, range: NSRange, index: Int) {
            self.correspondingLyricWord = correspondingLyricWord
            self.text = text
            self.range = range
            self.index = index
        }

        // 0x100e8d1b4
        func cancelAnimations() {
            layer?.removeAllAnimations()
            if let animator = deglowAnimator {
                for layer in animator.layers {
                    for key in animator.layerAnimationMap[layer] ?? [] where layer.animation(forKey: key) is CABasicAnimation {
                        layer.removeAnimation(forKey: key)
                    }
                }
                for completion in animator.completionHandlers {
                    completion()
                }
                animator.reset()
            }
            deglowAnimator = nil
            fadeOutGlow()
            for glyph in syllables.flatMap({ $0.glyphs }) {
                if let glyphLayer = glyph.layer {
                    glyphLayer.reset(to: glyph.frame)
                }
            }
            animationStatus = .initialState
        }

        // 0x100e8c534
        func makeLayer(specs: MusicNPLyricsSpecs, crossfadeAnimationParameters parameters: CrossfadeAnimationParameters?, animator: MusicNPLayerPropertyAnimator?) -> CALayer {
            if let layer {
                layer.rasterizationScale = specs.metric08
                if layer is Syllable.SyllableLayer {
                    let syllable = syllables[0]
                    let origin = overlayLayer == nil ? CGPoint(x: frame.origin.x, y: syllable.frame.origin.y) : .zero
                    _ = syllable.makeLayer(specs: specs, animator: animator, frame: CGRect(origin: origin, size: syllable.frame.size))
                } else {
                    let rect = CGRect(origin: overlayLayer == nil ? frame.origin : .zero, size: frame.size)
                    addSublayers(to: layer, specs: specs, animator: animator)
                    if let animator {
                        animator.addAnimations(to: [layer]) {
                            // 0x100e8e3b4
                            layer.frame = rect
                        }
                    } else {
                        layer.frame = rect
                    }
                }
                guard let overlayLayer else {
                    return layer
                }
                if let animator {
                    animator.addAnimations(to: [overlayLayer]) {
                        // 0x100e8e3a4
                        overlayLayer.frame = self.frame
                    }
                } else {
                    overlayLayer.frame = frame
                }
                return overlayLayer
            }
            let created: CALayer
            if case .none = correspondingLyricWord.emphasis, syllables.count == 1 {
                let syllable = syllables[0]
                created = syllable.makeLayer(specs: specs, animator: animator, frame: CGRect(origin: CGPoint(x: frame.origin.x, y: syllable.frame.origin.y), size: syllable.frame.size))
            } else {
                let wordLayer = WordLayer()
                wordLayer.name = "Word " + text
                wordLayer.frame = frame
                addSublayers(to: wordLayer, specs: specs, animator: animator)
                created = wordLayer
            }
            created.rasterizationScale = specs.metric08
            created.shouldRasterize = true
            created.shadowColor = specs.color228
            created.shadowRadius = specs.metric238
            created.shadowOpacity = 0
            created.shadowOffset = .zero
            layer = created
            if let parameters {
                crossfadeAnimationParameters = parameters
                let overlay = MusicNPNoAnimationLayer()
                overlay.name = "WordOverlayLayer " + text
                overlay.backgroundColor = parameters.defaultColor
                overlay.mask = created
                overlay.frame = created.frame
                created.frame = CGRect(origin: .zero, size: created.frame.size)
                overlayLayer = overlay
                return overlay
            }
            overlayLayer?.removeFromSuperlayer()
            overlayLayer = nil
            crossfadeAnimationParameters = nil
            return created
        }

        // 0x100e8dd4c
        func addSublayers(to layer: CALayer, specs: MusicNPLyricsSpecs, animator: MusicNPLayerPropertyAnimator?) {
            if case .none = correspondingLyricWord.emphasis {
                for syllable in syllables {
                    layer.addSublayer(syllable.makeLayer(specs: specs, animator: animator, frame: nil))
                }
                return
            }
            // 0x100e8ce7c
            for glyph in syllables.flatMap({ $0.glyphs }) {
                layer.addSublayer(glyph.makeLayer(specs: specs, animator: animator))
            }
        }
    }
}

extension MusicNPSyncedLyricsSpring {
    // 0x100e67ea0
    init(dampingRatio: Double, response: Double) {
        let mass = Double(1)
        let factor = Double(2) * .pi / response
        let stiffness = mass * (factor * factor)
        let damping = dampingRatio * (2 * (mass * stiffness).squareRoot())
        let animation = CASpringAnimation()
        animation.mass = mass
        animation.stiffness = stiffness
        animation.damping = damping
        self.init(mass: mass, stiffness: stiffness, damping: damping, initialVelocity: 0, isEnabled: true, duration: animation.settlingDuration)
    }
}

extension MusicNPLayerPropertyAnimator {
    // 0x100e666e4
    func reset() {
        animations = []
        completionHandlers = []
        layerAnimationMap = [:]
        layers = []
        totalAnimations = 0
        completionCount = 0
        state = .inactive
    }
}

@MainActor
final class MusicNPSBSTextContentLayer: MusicNPNoAnimationLayer {
    nonisolated(unsafe) var progress: Double = 0
    var textLayer: TextLayer?
    var backgroundTextLayer: TextLayer?
    nonisolated(unsafe) var specs: MusicNPLyricsSpecs {
        didSet {
            nonisolated(unsafe) let layer = self
            MainActor.assumeIsolated { layer.specsDidChange() }
        }
    }
    nonisolated(unsafe) var isScrolling: Bool = true {
        didSet {
            nonisolated(unsafe) let layer = self
            let changed = oldValue != isScrolling
            MainActor.assumeIsolated { layer.isScrollingDidChange(changed) }
        }
    }
    nonisolated(unsafe) var isSelected: Bool = false
    var lastSizedWidth: CGFloat = 0

    @MainActor
    final class TextLayer: MusicNPNoAnimationLayer {
        enum Kind: UInt8 {
            case primary = 0
            case secondary = 1
        }

        enum TranslationLabelUpdate {
            case update(NSAttributedString, CGRect)
            case insert
            case remove
        }

        nonisolated(unsafe) var text: String = ""
        nonisolated(unsafe) var words: [MusicNPLyricsWord] = []
        nonisolated(unsafe) var specs: MusicNPLyricsSpecs {
            didSet {
                nonisolated(unsafe) let layer = self
                let previous = oldValue
                MainActor.assumeIsolated { layer.specsDidChange(from: previous) }
            }
        }
        nonisolated(unsafe) var isScrolling: Bool = true
        nonisolated(unsafe) var isSelected: Bool = false
        var currentAnimators: [MusicNPLayerPropertyAnimator] = []
        nonisolated(unsafe) var progress: Double = 0
        nonisolated(unsafe) var alignment: NSTextAlignment = .natural
        nonisolated(unsafe) var direction: UInt8 = 0
        nonisolated(unsafe) var lastSizedWidth: CGFloat = 0
        nonisolated(unsafe) var adjustedText: String
        nonisolated(unsafe) var kind: Kind
        nonisolated(unsafe) var transliteratedText: String?
        nonisolated(unsafe) var transliteratedWords: [MusicNPLyricsWord]?
        nonisolated(unsafe) var translatedText: String?
        nonisolated(unsafe) var language: Locale.Language?
        nonisolated(unsafe) var translationLanguage: Locale.Language?
        var pendingTranslationUpdate: TranslationLabelUpdate?
        var translationLabel: MusicNPTextKitLabel?
        let textBuilder = MusicNPSyncedLyricsTextContainer.Builder()

        var lines: [MusicNPSyncedLyricsLineLayer.Line] {
            textBuilder.textContainer?.lines ?? []
        }

        init(specs: MusicNPLyricsSpecs, text: String, words: [MusicNPLyricsWord], kind: Kind) {
            self.specs = specs
            self.text = text
            self.words = words
            adjustedText = text
            self.kind = kind
            super.init()
        }

        override init(layer: Any) {
            let other = layer as? TextLayer
            specs = other?.specs ?? MusicNPLyricsSpecs.defaultSpecs()
            text = other?.text ?? ""
            words = other?.words ?? []
            isScrolling = other?.isScrolling ?? true
            isSelected = other?.isSelected ?? false
            progress = other?.progress ?? 0
            alignment = other?.alignment ?? .natural
            direction = other?.direction ?? 0
            lastSizedWidth = other?.lastSizedWidth ?? 0
            adjustedText = other?.adjustedText ?? ""
            kind = other?.kind ?? .primary
            transliteratedText = other?.transliteratedText
            transliteratedWords = other?.transliteratedWords
            translatedText = other?.translatedText
            language = other?.language
            translationLanguage = other?.translationLanguage
            super.init(layer: layer)
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        // 0x100e6d2e8
        func specsDidChange(from previous: MusicNPLyricsSpecs) {
            if specs.affectsLayout(comparedTo: previous) {
                textBuilder.textContainer?.removeLayers()
                textBuilder.textContainer = nil
                setNeedsLayout()
            } else {
                layoutText()
            }
        }

        // 0x100e6ec10
        func cancelAnimations() {
            for animator in currentAnimators where animator.state == .active {
                for layer in animator.layers {
                    for key in animator.layerAnimationMap[layer] ?? [] where layer.animation(forKey: key) is CABasicAnimation {
                        layer.removeAnimation(forKey: key)
                    }
                }
                for completion in animator.completionHandlers {
                    completion()
                }
                animator.reset()
            }
            currentAnimators = []
        }

        // 0x100e6fc04
        override func layoutSublayers() {
            nonisolated(unsafe) let layer = self
            MainActor.assumeIsolated { layer.layoutSublayersOnMain() }
        }

        // 0x100e6fae0
        func layoutSublayersOnMain() {
            super.layoutSublayers()
            let force = needsLayout(width: bounds.width)
            if force {
                adjustedText = adjustedText.replacingOccurrences(of: "\n", with: "")
                lastSizedWidth = bounds.width
            }
            layoutText(force: force, size: bounds.size)
            layoutText()
            setProgress(progress, animated: false)
        }

        // 0x100e6f804
        func needsLayout(width: CGFloat) -> Bool {
            guard let container = textBuilder.textContainer else {
                return true
            }
            if abs(width - lastSizedWidth) < 1 {
                return false
            }
            if abs(width - container.frame.width) < 1 {
                return false
            }
            guard let label = translationLabel else {
                return true
            }
            var labelWidth = label.frame.width
            if case .update(_, let rect) = pendingTranslationUpdate {
                labelWidth = rect.width
            }
            return abs(width - labelWidth) >= 1
        }

        // 0x100e6f92c
        func sizeThatFits(_ size: CGSize) -> CGSize {
            if size == .zero {
                return .zero
            }
            let force = needsLayout(width: size.width)
            if force {
                adjustedText = adjustedText.replacingOccurrences(of: "\n", with: "")
                lastSizedWidth = size.width
            }
            layoutText(force: force, size: size)
            guard let container = textBuilder.textContainer else {
                return .zero
            }
            var height = container.frame.height
            if let label = translationLabel {
                switch pendingTranslationUpdate {
                case .remove:
                    break
                case .update(_, let rect):
                    height = rect.maxY
                default:
                    height = label.frame.maxY
                }
            }
            return CGSize(width: container.frame.width, height: height)
        }

        // 0x100e761fc
        func layoutText(force: Bool, size: CGSize) {
            let frameBefore = textBuilder.textContainer?.frame
            _ = textBuilder.layoutText(force: force, size: size, input: MusicNPSyncedLyricsTextContainer.Input(
                text: text,
                adjustedText: adjustedText,
                words: words,
                transliteratedText: transliteratedText,
                transliteratedWords: transliteratedWords,
                language: language,
                specs: specs,
                kind: kind.rawValue,
                alignment: alignment,
                direction: direction
            ), updateTranslationLabel: { [self] width, force in
                updateTranslationLabel(width: width, force: force)
            })
            if frameBefore != textBuilder.textContainer?.frame {
                setNeedsLayout() // guess
            }
        }

        var lineBackgroundColor: CGColor {
            if isSelected {
                return kind == .secondary ? specs.color1A0 : specs.color170
            }
            return specs.color180
        }

        // 0x100e6fef4
        func layoutText() {
            guard bounds.width > 0, let container = textBuilder.textContainer else {
                return
            }
            let metadata = textBuilder.textLayoutDiffMetadata
            let sameTransliteration = transliteratedText == metadata?.previousTransliteratedText
            var animations: [() -> Void] = []
            var runsDiff = false
            if let metadata, !sameTransliteration, UIView.areAnimationsEnabled {
                let resolvedDirection = textBuilder.renderedDirection == 2 ? direction : textBuilder.renderedDirection
                if resolvedDirection == 1, alignment == .right {
                    runsDiff = true
                    animations = moveLayers(of: container, from: metadata)
                }
            }
            if !runsDiff {
                if alignment == .center {
                    container.frame.origin.x = (bounds.maxX - container.frame.width) * 0.5
                } else if alignment == .right {
                    container.frame.origin.x = bounds.maxX - container.frame.width
                }
            }
            var animator: MusicNPLayerPropertyAnimator?
            if UIView.areAnimationsEnabled {
                var spring: MusicNPSyncedLyricsSpring?
                if sameTransliteration {
                    switch pendingTranslationUpdate {
                    case .remove:
                        spring = specs.lineSpring
                    case .insert:
                        spring = specs.scrollSpring
                    default:
                        spring = nil
                    }
                } else {
                    spring = transliteratedText != nil ? specs.scrollSpring : specs.lineSpring
                }
                if let spring {
                    let created = MusicNPLayerPropertyAnimator(delay: 0, layers: [], animationCurve: .spring(spring))
                    track(created)
                    animator = created
                }
            }
            let color = lineBackgroundColor
            for line in container.lines {
                addSublayer(line.makeLayer(color: color, kind: kind.rawValue, specs: specs, animator: animator))
            }
            if let animator {
                if let pending = pendingTranslationUpdate {
                    applyTranslationLabelUpdate(pending, animator: animator)
                    pendingTranslationUpdate = nil
                }
                if !sameTransliteration, textBuilder.textLayoutDiffMetadata != nil {
                    for animation in animations {
                        animation() // 0x100e72bf0 guess
                    }
                    textBuilder.textLayoutDiffMetadata = nil
                }
                animator.startAnimation(afterDelay: 0)
            }
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            removeStaleLayers(in: container)
            CATransaction.commit()
            pendingTranslationUpdate = nil
            textBuilder.textLayoutDiffMetadata = nil
        }

        // 0x100e6fc4c
        func track(_ animator: MusicNPLayerPropertyAnimator) {
            currentAnimators.append(animator)
            animator.completionHandlers.append { [weak animator, weak self] in // 0x100e6fe34
                guard let animator, let self else {
                    return
                }
                self.currentAnimators.removeAll { $0 === animator }
            }
        }

        // 0x100e6ff4c
        func moveLayers(of container: MusicNPSyncedLyricsTextContainer, from metadata: MusicNPSyncedLyricsTextContainer.TextLayoutDiffMetadata) -> [() -> Void] {
            for line in metadata.reusedLines {
                guard let previousFrame = metadata.previousLineFrames[ObjectIdentifier(line)] else {
                    continue
                }
                let removed = (metadata.previousWords[ObjectIdentifier(line)] ?? []).filter { word in
                    !line.words.contains { $0 === word }
                }
                for word in removed {
                    guard let layer = word.layer else {
                        continue
                    }
                    layer.frame.origin.x -= previousFrame.width - line.frame.width
                }
            }
            let finalFrame = container.frame
            container.frame = metadata.previousTextContainerFrame
            var animations: [() -> Void] = [{ container.frame = finalFrame }] // 0x100e89818
            for line in container.lines {
                let finalLineFrame = line.frame
                var shift: CGFloat = 0
                if finalFrame.width < finalLineFrame.maxX {
                    shift = finalLineFrame.maxX - finalFrame.width
                }
                var moved = line.frame
                moved.origin.x = shift + (container.frame.width - line.frame.width)
                line.frame = moved
                if !moved.equalTo(finalLineFrame) {
                    line.lastProgressedToSyllable = nil
                }
                animations.append { // 0x100e70f18
                    line.frame = finalLineFrame
                    if !finalLineFrame.equalTo(moved) {
                        line.lastProgressedToSyllable = nil
                    }
                }
            }
            return animations
        }

        // 0x100e71048
        func removeStaleLayers(in container: MusicNPSyncedLyricsTextContainer) {
            if let metadata = textBuilder.textLayoutDiffMetadata {
                for line in metadata.reusedLines {
                    let removed = (metadata.previousWords[ObjectIdentifier(line)] ?? []).filter { word in
                        !line.words.contains { $0 === word }
                    }
                    for word in removed {
                        Self.removeLayers(of: word)
                    }
                }
                for line in metadata.previousLines where !container.lines.contains(where: { $0 === line }) {
                    for word in line.words {
                        Self.removeLayers(of: word)
                    }
                    line.layer?.removeFromSuperlayer()
                    line.layer = nil
                }
            }
            switch pendingTranslationUpdate {
            case .remove:
                translationLabel?.removeFromSuperlayer()
                translationLabel = nil
            case .update(_, let frame):
                translationLabel?.frame = frame
            default:
                break
            }
        }

        static func removeLayers(of word: MusicNPSyncedLyricsLineLayer.Word) {
            for syllable in word.syllables {
                for glyph in syllable.glyphs {
                    glyph.layer?.removeFromSuperlayer()
                    glyph.layer = nil
                }
                syllable.layer?.removeFromSuperlayer()
                syllable.layer = nil
                syllable.animationStatus = .initialState
            }
            word.layer?.removeFromSuperlayer()
            word.layer = nil
            word.animationStatus = .initialState
        }

        // 0x100e6d424
        func setSelected(_ selected: Bool, animated: Bool) {
            if selected == isSelected {
                return
            }
            isSelected = selected
            if textBuilder.textContainer != nil, let translated = translatedText, let label = translationLabel {
                label.attributedText = makeTranslationText(translated)
            }
            let color = lineBackgroundColor
            let opacity: Float = selected ? 1 : 0
            var words: [MusicNPSyncedLyricsLineLayer.Word] = []
            for line in lines {
                guard let lineLayer = line.layer else {
                    continue
                }
                let lineWords = line.words
                if animated {
                    let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [], animationCurve: .spring(specs.lineChangeSpring(for: nil)))
                    if let background = lineLayer.backgroundColorLayer {
                        animator.addAnimations {
                            // 0x100e89a3c
                            background.backgroundColor = color
                        }
                    }
                    if let gradient = lineLayer.gradientLayer {
                        animator.addAnimations {
                            // 0x100e899d8
                            gradient.opacity = opacity
                        }
                    }
                    for word in lineWords {
                        if word.crossfadeAnimationParameters != nil {
                            word.crossfadeAnimationParameters?.defaultColor = color
                        }
                        if let overlay = word.overlayLayer {
                            animator.addAnimations {
                                // 0x100e89998
                                overlay.backgroundColor = color
                            }
                        }
                    }
                    animator.startAnimation(afterDelay: nil)
                } else {
                    lineLayer.gradientLayer?.opacity = opacity
                    lineLayer.backgroundColorLayer?.backgroundColor = color
                    for word in lineWords {
                        if word.crossfadeAnimationParameters != nil {
                            word.crossfadeAnimationParameters?.defaultColor = color
                        }
                        word.overlayLayer?.backgroundColor = color
                    }
                }
                words.append(contentsOf: lineWords)
            }
            for word in words {
                word.cancelAnimations()
                for syllable in word.syllables {
                    guard let syllableLayer = syllable.layer else {
                        continue
                    }
                    let animator: MusicNPLayerPropertyAnimator
                    switch syllable.animationStatus {
                    case .animating(let running?), .reverseAnimating(let running?):
                        running.stopAnimation(keepingPresentation: true)
                        animator = running
                    default:
                        let settling = CASpringAnimation()
                        settling.mass = 1
                        settling.stiffness = 14
                        settling.damping = 7
                        let spring = MusicNPSyncedLyricsSpring(mass: 1, stiffness: 14, damping: 7, initialVelocity: 0, isEnabled: true, duration: settling.settlingDuration)
                        animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [syllableLayer], animationCurve: .spring(spring))
                    }
                    animator.addAnimations {
                        // 0x100e8992c, 0x100e8a2d0
                        syllableLayer.setAffineTransform(.identity)
                    }
                    animator.addCompletion {
                        // 0x100e89934, 0x100e8a304
                        syllable.animationStatus = .initialState
                    }
                    syllable.animationStatus = .reverseAnimating(animator)
                    animator.startAnimation(afterDelay: nil)
                }
            }
        }

        // 0x100e6e6c4
        func setProgress(_ value: Double, animated: Bool) {
            progress = value
            if isSelected {
                let time = value + specs.metric220
                guard animated else {
                    // 0x100e6eb8c
                    CATransaction.begin()
                    CATransaction.setDisableActions(true)
                    for line in lines {
                        line.setProgress(time, specs: specs)
                    }
                    CATransaction.commit()
                    return
                }
                for line in lines {
                    line.setProgress(time, specs: specs)
                }
                return
            }
            for line in lines {
                line.ignoreProgress = true
                // 0x100e6a0b0
                DispatchQueue.main.asyncAfter(deadline: .now() + specs.metric2E0) { [weak line] in
                    line?.ignoreProgress = false
                }
                guard line.animationKind != 1, let gradient = line.layer?.gradientLayer else {
                    continue
                }
                let font = specs.titleFont as CTFont
                let lineHeight = (CTFontGetAscent(font) + CTFontGetDescent(font)) * specs.metric108 + specs.metric238 * 2
                let pad = abs(lineHeight - line.frame.height) * 0.5
                let x = line.direction == 1 ? pad + line.frame.width : -pad
                gradient.frame = CGRect(x: x, y: -pad, width: pad, height: pad * 2 + line.maxSublayerHeight)
            }
        }
    }

    init(specs: MusicNPLyricsSpecs, text: String, words: [MusicNPLyricsWord]) {
        self.specs = specs
        super.init()
        let primary = TextLayer(specs: specs, text: text, words: words, kind: .primary)
        textLayer = primary
        addSublayer(primary)
    }

    override init(layer: Any) {
        let other = layer as? MusicNPSBSTextContentLayer
        specs = other?.specs ?? MusicNPLyricsSpecs.defaultSpecs()
        progress = other?.progress ?? 0
        isScrolling = other?.isScrolling ?? true
        isSelected = other?.isSelected ?? false
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x100e8ecb4
    func specsDidChange() {
        textLayer?.specs = specs
        backgroundTextLayer?.specs = specs
    }

    // 0x100e8ee9c
    func isScrollingDidChange(_ changed: Bool) {
        if !changed {
            return
        }
        textLayer?.isScrolling = isScrolling
        backgroundTextLayer?.isScrolling = isScrolling
    }

    // 0x100e8efec
    func setSelected(_ selected: Bool, animated: Bool) {
        if selected == isSelected {
            return
        }
        isSelected = selected
        textLayer!.setSelected(selected, animated: animated)
        guard let background = backgroundTextLayer else {
            return
        }
        background.setSelected(selected, animated: animated)
        // 0x100e8f3cc
        let animations = { [weak self] in
            guard let self else {
                return
            }
            background.setAffineTransform(selected ? .identity : self.specs.backgroundVocalsDeselectedTransform)
            background.opacity = selected ? 1 : 0
        }
        guard animated else {
            animations()
            return
        }
        let spring = selected
            ? MusicNPSyncedLyricsSpring(mass: 1, stiffness: 30, damping: 9, initialVelocity: 0, isEnabled: true)
            : MusicNPSyncedLyricsSpring(dampingRatio: 1, response: 0.2)
        let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [background], animationCurve: .spring(spring))
        animator.addAnimations(animations)
        animator.startAnimation(afterDelay: 0)
    }

    // 0x100e8f5e4
    func cancelAnimations() {
        textLayer?.cancelAnimations()
        backgroundTextLayer?.cancelAnimations()
    }

    // 0x100e914ec
    override func layoutSublayers() {
        super.layoutSublayers()
        backgroundTextLayer?.frame = bounds
        textLayer?.frame = bounds
        lastSizedWidth = bounds.width
    }

    // 0x100e8f490
    func setProgress(_ elapsed: Double, animated: Bool) {
        guard progress != elapsed else {
            return
        }
        progress = elapsed
        let text = textLayer!
        if text.progress != elapsed, !(elapsed < text.progress && text.progress - elapsed < 0.5) {
            text.progress = elapsed
            text.setProgress(elapsed, animated: animated)
        }
        guard let background = backgroundTextLayer else {
            return
        }
        if background.progress != elapsed, !(elapsed < background.progress && background.progress - elapsed < 0.5) {
            background.progress = elapsed
            background.setProgress(elapsed, animated: animated)
        }
    }

    // 0x100e9122c
    func size(selected: Bool, fitting size: CGSize) -> CGSize {
        var height = textLayer!.sizeThatFits(size).height
        if selected, let background = backgroundTextLayer {
            height = background.sizeThatFits(size).height + height + specs.backgroundVocalsTopSpacing
        }
        return CGSize(width: size.width, height: height)
    }

    static func words(for line: any MusicNPSyncedLyricsLine) -> (String, [MusicNPLyricsWord])? {
        guard let source = line as? MusicNPBackroomSyncedLine else {
            return nil
        }
        let text = source.text
        let nsText = text as NSString
        var result: [MusicNPLyricsWord] = []
        var cursor = 0
        if !source.words.isEmpty {
            for entry in source.words {
                let trimmed = entry.text.trimmingCharacters(in: .whitespaces)
                if trimmed.isEmpty {
                    continue
                }
                let found = nsText.range(of: trimmed, options: [], range: NSRange(location: cursor, length: nsText.length - cursor))
                if found.location == NSNotFound {
                    continue
                }
                cursor = found.location + found.length
                result.append(lyricWord(text: trimmed, range: found, startTime: entry.start, endTime: entry.end))
            }
        }
        if result.isEmpty {
            var tokens: [NSRange] = []
            nsText.enumerateSubstrings(in: NSRange(location: 0, length: nsText.length), options: .byWords) { _, range, _, _ in
                tokens.append(range)
            }
            let span = max(source.endTime - source.startTime, 0.001)
            for (index, range) in tokens.enumerated() {
                let begin = source.startTime + span * Double(index) / Double(tokens.count)
                let end = source.startTime + span * Double(index + 1) / Double(tokens.count)
                result.append(lyricWord(text: nsText.substring(with: range), range: range, startTime: begin, endTime: end)) // guess
            }
        }
        return (text, result)
    }

    static func lyricWord(text: String, range: NSRange, startTime: Double, endTime: Double) -> MusicNPLyricsWord {
        MusicNPLyricsWord(
            originalStartTime: startTime,
            originalEndTime: endTime,
            text: text,
            syllables: [MusicNPLyricsSyllable(startTime: startTime, endTime: endTime, text: text, range: range, wordLength: range.length)],
            emphasis: .none
        )
    }
}

extension MusicNPSyncedLyricsLineLayer {
    @MainActor
    func installContentLayer() {
        if let instrumental = line as? any MusicNPSyncedLyricsInstrumentalLine {
            contentLayer?.removeFromSuperlayer()
            let content = MusicNPSyncedLyricsInstrumentalContentLayer(line: instrumental, specs: specs)
            content.alignment = alignment
            contentLayer = content
            containerLayer.addSublayer(content)
            return
        }
        guard let line, let (text, words) = MusicNPSBSTextContentLayer.words(for: line) else {
            return
        }
        contentLayer?.removeFromSuperlayer()
        let content = MusicNPSBSTextContentLayer(specs: specs, text: text, words: words)
        if let translated = (translatedLine as? MusicNPSyncedLyricsTextLine)?.text {
            content.textLayer?.translatedText = translated
            content.textLayer?.translationLanguage = Locale.Language(identifier: LyricTranslation.target)
        }
        contentLayer = content
        containerLayer.addSublayer(content)
    }

    @MainActor
    static func make(specs: MusicNPLyricsSpecs, line: (any MusicNPSyncedLyricsLine)?) -> MusicNPSyncedLyricsLineLayer {
        let layer = MusicNPSyncedLyricsLineLayer(specs: specs, line: line)
        layer.installContentLayer()
        return layer
    }

    // 0x100e9dc90
    @MainActor
    func startScrolling() {
        isScrolling = true
        (contentLayer as? MusicNPSBSTextContentLayer)?.isScrolling = isScrolling
        setSelected(false, curve: nil)
    }

    // 0x100e9ddd0
    @MainActor
    func setSelected(_ selected: Bool, curve: MusicNPLayerPropertyAnimator.AnimationCurve?) {
        if selected == isSelected {
            return
        }
        if selected && isLineFocused {
            setFocused(false, animated: curve != nil)
        }
        isSelected = selected
        guard let curve else {
            setAffineTransform(selected ? .identity : specs.deselectedTransform)
            contentLayer?.setSelected(selected, animated: false)
            return
        }
        let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [self], animationCurve: curve)
        // 0x100e9e1e0
        animator.addAnimations { [weak self] in
            guard let self else {
                return
            }
            self.setAffineTransform(selected ? .identity : self.specs.deselectedTransform)
        }
        animator.startAnimation(afterDelay: 0)
        contentLayer?.setSelected(selected, animated: true)
    }
}

extension MusicNPSBSTextContentLayer: MusicNPSyncedLyricsLineContentLayer {}
