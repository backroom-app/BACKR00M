import UIKit

extension MusicNPSyncedLyricsLineLayer {
    @MainActor
    final class Word {
        var text: String
        var range: NSRange
        var index: Int
        var startTime: Double
        var endTime: Double
        var frame: CGRect = .zero
        var layer: MusicNPNoAnimationLayer?
        var overlayLayer: CALayer?
        var segments: [(layer: CATextLayer, mask: CAGradientLayer)] = []

        init(text: String, range: NSRange, index: Int, startTime: Double, endTime: Double) {
            self.text = text
            self.range = range
            self.index = index
            self.startTime = startTime
            self.endTime = endTime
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
    static let featherWidth: CGFloat = 0.12 // guess

    nonisolated(unsafe) var progress: Double = 0
    var textLayer: TextLayer?
    var underlayTextLayer: TextLayer? // guess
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
        nonisolated(unsafe) var textColor: UIColor
        nonisolated(unsafe) var fillsByProgress: Bool
        nonisolated(unsafe) var lastSizedWidth: CGFloat = 0
        var textContainer: NSTextContainer?
        var textKitManager: NSLayoutManager?
        var textStorage: NSTextStorage?

        init(specs: MusicNPLyricsSpecs, text: String, words: [MusicNPSyncedLyricsLineLayer.Word], textColor: UIColor, fillsByProgress: Bool) {
            self.specs = specs
            self.text = text
            self.words = words
            self.textColor = textColor
            self.fillsByProgress = fillsByProgress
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
            textColor = other?.textColor ?? .white
            fillsByProgress = other?.fillsByProgress ?? false
            lastSizedWidth = other?.lastSizedWidth ?? 0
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
            for word in words {
                for segment in word.segments {
                    segment.layer.removeFromSuperlayer()
                }
                word.segments = []
                let glyphRange = manager.glyphRange(forCharacterRange: word.range, actualCharacterRange: nil)
                var lineSegments: [(NSRange, CGRect)] = []
                manager.enumerateLineFragments(forGlyphRange: glyphRange) { _, usedRect, _, lineGlyphRange, _ in
                    let part = NSIntersectionRange(lineGlyphRange, glyphRange)
                    if part.length == 0 {
                        return
                    }
                    let rect = manager.boundingRect(forGlyphRange: part, in: container)
                    let characters = manager.characterRange(forGlyphRange: part, actualGlyphRange: nil)
                    lineSegments.append((characters, CGRect(x: rect.minX, y: usedRect.minY, width: rect.width, height: usedRect.height)))
                }
                word.frame = lineSegments.first?.1 ?? .zero
                let nsText = text as NSString
                for (characters, rect) in lineSegments {
                    let piece = CATextLayer()
                    piece.contentsScale = UIScreen.main.scale
                    piece.string = NSAttributedString(
                        string: nsText.substring(with: characters),
                        attributes: [.font: specs.lineFont, .foregroundColor: textColor]
                    )
                    piece.frame = rect
                    piece.actions = ["contents": NSNull(), "bounds": NSNull(), "position": NSNull()]
                    let mask = CAGradientLayer()
                    mask.startPoint = CGPoint(x: 0, y: 0.5)
                    mask.endPoint = CGPoint(x: 1, y: 0.5)
                    mask.colors = [UIColor.white.cgColor, UIColor.clear.cgColor]
                    mask.frame = piece.bounds
                    if fillsByProgress {
                        piece.mask = mask
                    }
                    addSublayer(piece)
                    word.segments.append((piece, mask))
                }
            }
            applyProgress(progress)
        }

        // 0x100e6e6c4
        func applyProgress(_ time: Double) {
            guard fillsByProgress else {
                return
            }
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            for word in words {
                let span = max(word.endTime - word.startTime, 0.001)
                let fraction = min(max((time - word.startTime) / span, 0), 1)
                let feather = Double(MusicNPSBSTextContentLayer.featherWidth)
                let edge = fraction * (1 + feather)
                let lower = NSNumber(value: min(max(edge - feather, 0), 1))
                let upper = NSNumber(value: min(max(edge, 0), 1))
                for segment in word.segments {
                    segment.mask.locations = [lower, upper]
                }
            }
            CATransaction.commit()
        }

        func setSelected(_ selected: Bool, animated: Bool) { // guess
            if selected == isSelected {
                return
            }
            isSelected = selected
        }

        // 0x100e6e6c4
        func setProgress(_ value: Double, animated: Bool) {
            progress = value
            applyProgress(value)
        }
    }

    init(specs: MusicNPLyricsSpecs, text: String, words: [MusicNPSyncedLyricsLineLayer.Word]) {
        self.specs = specs
        super.init()
        let underlay = TextLayer(specs: specs, text: text, words: words.map { Self.copy(of: $0) }, textColor: UIColor(white: 1, alpha: 0.3), fillsByProgress: false) // guess
        let fill = TextLayer(specs: specs, text: text, words: words, textColor: .white, fillsByProgress: true) // guess
        underlayTextLayer = underlay
        textLayer = fill
        addSublayer(underlay)
        addSublayer(fill)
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
        underlayTextLayer?.specs = specs // guess
    }

    // 0x100e8ee9c
    func isScrollingDidChange(_ changed: Bool) {
        if !changed {
            return
        }
        textLayer?.isScrolling = isScrolling
        backgroundTextLayer?.isScrolling = isScrolling
        underlayTextLayer?.isScrolling = isScrolling // guess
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

    static func copy(of word: MusicNPSyncedLyricsLineLayer.Word) -> MusicNPSyncedLyricsLineLayer.Word {
        MusicNPSyncedLyricsLineLayer.Word(text: word.text, range: word.range, index: word.index, startTime: word.startTime, endTime: word.endTime)
    }

    // 0x100e914ec
    override func layoutSublayers() {
        super.layoutSublayers()
        backgroundTextLayer?.frame = bounds
        textLayer?.frame = bounds
        underlayTextLayer?.frame = bounds // guess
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
