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
        var startTime: Double
        var endTime: Double
        var frame: CGRect = .zero
        var layer: CALayer?
        var crossfadeAnimationParameters: CrossfadeAnimationParameters?
        var overlayLayer: MusicNPNoAnimationLayer?
        var syllables: [Syllable] = []
        // 0x100e7b1a8
        var animationStatus: MusicNPLyricsAnimationStatus = .initialState
        var widthOffset: CGFloat = 0
        var deglowAnimator: MusicNPLayerPropertyAnimator?

        init(text: String, range: NSRange, index: Int, startTime: Double, endTime: Double) {
            self.correspondingLyricWord = MusicNPLyricsWord(
                originalStartTime: startTime,
                originalEndTime: endTime,
                text: text,
                syllables: [MusicNPLyricsSyllable(startTime: startTime, endTime: endTime, text: text, range: range, wordLength: range.length)],
                emphasis: .none
            )
            self.text = text
            self.range = range
            self.index = index
            self.startTime = startTime
            self.endTime = endTime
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

        nonisolated(unsafe) var text: String = ""
        nonisolated(unsafe) var words: [MusicNPSyncedLyricsLineLayer.Word] = []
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
        nonisolated(unsafe) var lastSizedWidth: CGFloat = 0
        nonisolated(unsafe) var kind: Kind
        var lines: [MusicNPSyncedLyricsLineLayer.Line] = []
        var textContainer: NSTextContainer?
        var textKitManager: NSLayoutManager?
        var textStorage: NSTextStorage?

        init(specs: MusicNPLyricsSpecs, text: String, words: [MusicNPSyncedLyricsLineLayer.Word], kind: Kind) {
            self.specs = specs
            self.text = text
            self.words = words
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
            lastSizedWidth = other?.lastSizedWidth ?? 0
            kind = other?.kind ?? .primary
            super.init(layer: layer)
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        // 0x100e6d2e8
        func specsDidChange(from previous: MusicNPLyricsSpecs) {
            if specs.affectsLayout(comparedTo: previous) {
                textContainer = nil
                setNeedsLayout()
            } else {
                layoutText(width: lastSizedWidth)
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
            super.layoutSublayers()
            nonisolated(unsafe) let layer = self
            MainActor.assumeIsolated { layer.layoutText(width: layer.bounds.width) }
        }

        func fittedSize(width: CGFloat) -> CGSize {
            let storage = NSTextStorage(string: text, attributes: [.font: specs.lineFont])
            let manager = NSLayoutManager()
            let container = NSTextContainer(size: CGSize(width: width, height: .greatestFiniteMagnitude))
            container.lineFragmentPadding = 0
            manager.addTextContainer(container)
            storage.addLayoutManager(manager)
            manager.ensureLayout(for: container)
            let used = manager.usedRect(for: container)
            return CGSize(width: ceil(used.width), height: ceil(used.height))
        }

        var lineBackgroundColor: CGColor {
            if isSelected {
                return kind == .secondary ? specs.color1A0 : specs.color170
            }
            return specs.color180
        }

        // 0x100e6fef4
        func layoutText(width: CGFloat) {
            guard width > 0, !text.isEmpty else {
                return
            }
            let storage = NSTextStorage(string: text, attributes: [.font: specs.lineFont])
            let manager = NSLayoutManager()
            let container = NSTextContainer(size: CGSize(width: width, height: .greatestFiniteMagnitude))
            container.lineFragmentPadding = 0
            manager.addTextContainer(container)
            storage.addLayoutManager(manager)
            manager.ensureLayout(for: container)
            textStorage = storage
            textKitManager = manager
            textContainer = container
            lastSizedWidth = width
            for line in lines {
                line.layer?.removeFromSuperlayer()
            }
            lines = []
            let nsText = text as NSString
            let fullRange = manager.glyphRange(for: container)
            manager.enumerateLineFragments(forGlyphRange: fullRange) { _, usedRect, _, lineGlyphRange, _ in
                let lineCharacters = manager.characterRange(forGlyphRange: lineGlyphRange, actualGlyphRange: nil)
                let line = MusicNPSyncedLyricsLineLayer.Line()
                line.text = nsText.substring(with: lineCharacters)
                line.characterRange = lineCharacters
                line.frame = usedRect
                var times: [Double] = []
                let ctLine = CTLineCreateWithAttributedString(NSAttributedString(string: line.text, attributes: [.font: self.specs.lineFont])) // guess
                var ascent: CGFloat = 0
                CTLineGetTypographicBounds(ctLine, &ascent, nil, nil)
                let runs = CTLineGetGlyphRuns(ctLine) as? [CTRun] ?? []
                for word in self.words {
                    let local = NSIntersectionRange(word.range, lineCharacters)
                    if local.length == 0 {
                        continue
                    }
                    let start = local.location - lineCharacters.location
                    let end = start + local.length
                    let lineWord = MusicNPSyncedLyricsLineLayer.Word(text: nsText.substring(with: local), range: local, index: word.index, startTime: word.startTime, endTime: word.endTime) // guess
                    for run in runs {
                        let runRange = CTRunGetStringRange(run)
                        let count = CTRunGetGlyphCount(run)
                        var indices = [CFIndex](repeating: 0, count: count)
                        CTRunGetStringIndices(run, CFRange(location: 0, length: count), &indices)
                        let glyphs = indices.indices.filter { indices[$0] >= start && indices[$0] < end }
                        guard let first = glyphs.first, let last = glyphs.last, runRange.length > 0 else {
                            continue
                        }
                        let characters = NSRange(location: indices[first], length: (last < count - 1 ? indices[last + 1] : runRange.location + runRange.length) - indices[first])
                        let minX = CTLineGetOffsetForStringIndex(ctLine, characters.location, nil)
                        let maxX = CTLineGetOffsetForStringIndex(ctLine, characters.location + characters.length, nil)
                        if lineWord.syllables.isEmpty {
                            lineWord.frame = CGRect(x: minX, y: 0, width: maxX - minX, height: usedRect.height) // guess
                        } else {
                            lineWord.frame.size.width = maxX - lineWord.frame.origin.x // guess
                        }
                        let syllableText = (line.text as NSString).substring(with: characters)
                        let syllable = MusicNPSyncedLyricsLineLayer.Syllable(
                            correspondingLyricSyllable: MusicNPLyricsSyllable(startTime: word.startTime, endTime: word.endTime, text: syllableText, range: characters, wordLength: local.length),
                            text: syllableText,
                            glyphs: [],
                            range: NSRange(location: first, length: last - first + 1),
                            run: run,
                            textPosition: CGPoint(x: -minX, y: ascent - usedRect.height),
                            startTime: word.startTime,
                            endTime: word.endTime,
                            frame: CGRect(x: minX - lineWord.frame.origin.x, y: 0, width: maxX - minX, height: usedRect.height)
                        ) // guess
                        lineWord.syllables.append(syllable)
                    }
                    if !lineWord.syllables.isEmpty {
                        line.words.append(lineWord)
                    }
                    times.append(word.startTime)
                    times.append(word.endTime)
                }
                line.startTime = times.min() ?? 0
                line.endTime = times.max() ?? 0
                let lineLayer = line.makeLayer(color: self.lineBackgroundColor, kind: self.kind.rawValue, specs: self.specs)
                self.addSublayer(lineLayer)
                self.lines.append(line)
            }
            setProgress(progress, animated: false) // guess
        }

        func setSelected(_ selected: Bool, animated: Bool) { // guess
            if selected == isSelected {
                return
            }
            isSelected = selected
            let color = lineBackgroundColor
            for line in lines {
                line.layer?.backgroundColorLayer?.backgroundColor = color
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

    init(specs: MusicNPLyricsSpecs, text: String, words: [MusicNPSyncedLyricsLineLayer.Word]) {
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
        var height = textLayer!.fittedSize(width: size.width).height
        if selected, let background = backgroundTextLayer {
            height = background.fittedSize(width: size.width).height + height + specs.backgroundVocalsTopSpacing
        }
        return CGSize(width: size.width, height: height)
    }

    static func words(for line: any MusicNPSyncedLyricsLine) -> (String, [MusicNPSyncedLyricsLineLayer.Word])? {
        guard let source = line as? MusicNPBackroomSyncedLine else {
            return nil
        }
        let text = source.text
        let nsText = text as NSString
        var result: [MusicNPSyncedLyricsLineLayer.Word] = []
        var cursor = 0
        if !source.words.isEmpty {
            for (index, entry) in source.words.enumerated() {
                let trimmed = entry.text.trimmingCharacters(in: .whitespaces)
                if trimmed.isEmpty {
                    continue
                }
                let found = nsText.range(of: trimmed, options: [], range: NSRange(location: cursor, length: nsText.length - cursor))
                if found.location == NSNotFound {
                    continue
                }
                cursor = found.location + found.length
                result.append(MusicNPSyncedLyricsLineLayer.Word(text: trimmed, range: found, index: index, startTime: entry.start, endTime: entry.end))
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
                result.append(MusicNPSyncedLyricsLineLayer.Word(text: nsText.substring(with: range), range: range, index: index, startTime: begin, endTime: end)) // guess
            }
        }
        return (text, result)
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
