import UIKit

@MainActor
final class MusicNPSyncedLyricsInstrumentalContentLayer: MusicNPNoAnimationLayer {
    // 0x100e91d4c
    static let breathInTransform = CGAffineTransform(scaleX: 1.2, y: 1.2)
    // 0x100e91d30
    static let breathOutTransform = CGAffineTransform(scaleX: 0.9, y: 0.9)
    // 0x100e91d6c
    static let fadeOutGrowTransform = CGAffineTransform(scaleX: 1.2, y: 1.2)
    // 0x100e91d8c
    static let fadeOutShrinkTransform = CGAffineTransform(scaleX: 0.2, y: 0.2)

    nonisolated(unsafe) var isScrolling: Bool = false
    // 0x100e91e00
    nonisolated(unsafe) var specs: MusicNPLyricsSpecs {
        didSet {
            nonisolated(unsafe) let layer = self
            let previous = oldValue
            MainActor.assumeIsolated { layer.specsDidChange(from: previous) }
        }
    }
    nonisolated(unsafe) var line: any MusicNPSyncedLyricsInstrumentalLine
    // 0x100e92120
    nonisolated(unsafe) var alignment: NSTextAlignment = .left {
        didSet {
            guard alignment != oldValue else {
                return
            }
            nonisolated(unsafe) let layer = self
            MainActor.assumeIsolated { layer.layoutDots() }
        }
    }
    nonisolated(unsafe) var lastSeenBounds: CGRect = .zero
    nonisolated(unsafe) var isSelected: Bool = false
    nonisolated(unsafe) var dots: [MusicNPNoAnimationLayer] = []
    nonisolated(unsafe) var fadeOutCued: Bool = false
    nonisolated(unsafe) var dotFadeInDuration: Double = 0
    nonisolated(unsafe) var totalDotsFadedIn: Int?
    nonisolated(unsafe) var totalDotsCompleted: Int = 0
    nonisolated(unsafe) var breathDuration: Double = 0
    nonisolated(unsafe) var totalBreathsCompleted: Int = 0
    nonisolated(unsafe) var currentElapsedTime: Double?

    // 0x100e92324
    init(line: any MusicNPSyncedLyricsInstrumentalLine, specs: MusicNPLyricsSpecs) {
        self.line = line
        self.specs = specs
        super.init()
    }

    // 0x100e9243c
    override init(layer: Any) {
        guard let other = layer as? MusicNPSyncedLyricsInstrumentalContentLayer else {
            fatalError("Can't initialize with different type of layer \(layer)")
        }
        line = other.line
        specs = other.specs
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x100e9274c
    override func layoutSublayers() {
        super.layoutSublayers()
        nonisolated(unsafe) let layer = self
        MainActor.assumeIsolated {
            if layer.bounds.equalTo(layer.lastSeenBounds) {
                return
            }
            layer.lastSeenBounds = layer.bounds
            layer.layoutDots()
        }
    }

    func specsDidChange(from previous: MusicNPLyricsSpecs) {
        if specs.affectsLayout(comparedTo: previous) {
            cancelAnimations()
            layoutDots()
            if let currentElapsedTime {
                start(at: currentElapsedTime)
            }
        } else {
            for dot in dots {
                dot.backgroundColor = specs.color160
            }
        }
    }

    func layoutDots() {
        if dots.isEmpty {
            createDots()
        }
        let count = Double(specs.metric2B0)
        let width = specs.metric2C0 * count + (count + -1) * specs.metric2C8
        var x = CGFloat(0)
        if alignment == .center {
            x = (bounds.width - width) * 0.5
        } else if alignment == .right {
            x = bounds.width - width
        }
        let side = specs.metric2C0
        for dot in dots {
            dot.musicNPSetUntransformedFrame(CGRect(x: x, y: bounds.height * 0.5 - side * 0.5, width: side, height: side))
            x += side + specs.metric2C8
        }
    }

    // 0x100e94c20
    func createDots() {
        let count = specs.metric2B0
        for index in 0..<count {
            let dot = MusicNPNoAnimationLayer()
            if index == 0 {
                dot.anchorPoint = CGPoint(x: dot.anchorPoint.x + 1.3, y: dot.anchorPoint.y)
            } else if index == specs.metric2B0 - 1 {
                dot.anchorPoint = CGPoint(x: dot.anchorPoint.x + -1.3, y: dot.anchorPoint.y)
            }
            dot.backgroundColor = specs.color160
            dot.opacity = 0
            dot.cornerRadius = specs.metric2C0 * 0.5
            dots.append(dot)
            addSublayer(dot)
        }
    }

    // 0x100e929f4
    func cancelAnimations() {
        let end = line.endTime + -1.8
        let start = line.startTime
        breathDuration = (end - start) / ((end - start) * 0.25).rounded(.down) * 0.5
        dotFadeInDuration = (end - (start + 1)) / Double(specs.metric2B0)
        totalDotsCompleted = 0
        totalBreathsCompleted = 0
        totalDotsFadedIn = nil
        fadeOutCued = false
        for dot in dots {
            dot.removeAllAnimations()
            dot.opacity = 0
            dot.setAffineTransform(.identity)
        }
    }

    // 0x100e92bcc
    func setSelected(_ selected: Bool, animated: Bool) {
        isSelected = selected
        if selected {
            return
        }
        currentElapsedTime = nil
        guard animated else {
            cancelAnimations()
            return
        }
        let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [], animationCurve: .timingFunction(c1x: 0.33, c1y: 0, c2x: 0.2, c2y: 0.1, duration: 0.12))
        // 0x100e95174
        animator.addAnimations(for: dots) { [self] in
            cancelAnimations()
        }
        animator.startAnimation(afterDelay: nil)
    }

    // 0x100e94fd0
    func size(selected: Bool, fitting size: CGSize) -> CGSize {
        let count = Double(specs.metric2B0)
        return CGSize(width: specs.metric2C0 * count + (count + -1) * specs.metric2C8, height: specs.metric2C0)
    }

    // 0x100e92da0
    func start(at elapsedTime: Double) {
        guard totalDotsFadedIn == nil else {
            return
        }
        if dots.isEmpty {
            layoutDots()
        }
        var fadedInCount = 0
        totalDotsFadedIn = 0
        let fadeStart = line.startTime + 1
        if elapsedTime >= fadeStart {
            fadedInCount = min(Int((elapsedTime - fadeStart) / dotFadeInDuration) + 1, 3)
        }
        for index in 0..<specs.metric2B0 {
            let dot = dots[index]
            let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [dot], animationCurve: .linear(duration: 0.8))
            // 0x100e950e4
            animator.addAnimations { [self] in
                fadeIn(dotAt: index, fadedInCount: fadedInCount)
            }
            // 0x100e950f0
            animator.addCompletion { [self] in
                if let totalDotsFadedIn, index >= totalDotsFadedIn {
                    self.totalDotsFadedIn = index + 1
                }
            }
            animator.startAnimation(afterDelay: Double(index) * 0.06)
        }
        let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: dots, animationCurve: .easeOut(duration: breathDuration + -0.4))
        // 0x100e95134
        animator.addAnimations { [self] in
            breatheIn()
        }
        animator.startAnimation(afterDelay: 0.2)
        totalBreathsCompleted += 1
        currentElapsedTime = elapsedTime
    }

    // 0x100e93644
    func fadeIn(dotAt index: Int, fadedInCount: Int) {
        if index < fadedInCount {
            dots[index].opacity = 1
        } else {
            dots[index].opacity = 0.1
        }
    }

    // 0x100e93784
    func breatheIn() {
        for dot in dots {
            dot.setAffineTransform(Self.breathInTransform)
        }
    }

    // 0x100e938d0
    func update(elapsedTime: Double) {
        let fadeStart = line.startTime + 1
        let completed = min(Int((elapsedTime - fadeStart) / dotFadeInDuration) + 1, specs.metric2B0)
        if completed < totalDotsCompleted {
            cancelAnimations()
            start(at: elapsedTime)
            return
        }
        currentElapsedTime = elapsedTime
        if let totalDotsFadedIn, totalDotsFadedIn == specs.metric2B0, fadeStart < elapsedTime, elapsedTime < line.endTime + -1.8 {
            if completed != totalDotsCompleted, isSelected {
                let last = completed - 1
                for index in totalDotsCompleted..<last {
                    dots[index].opacity = 1
                }
                totalDotsCompleted = completed
                let dot = dots[last]
                let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [dot], animationCurve: .linear(duration: dotFadeInDuration + -0.1))
                // 0x100e897ac
                animator.addAnimations {
                    dot.opacity = 1
                }
                animator.startAnimation(afterDelay: 0)
            }
            let breaths = Int((elapsedTime - line.startTime) / breathDuration) + 1
            if totalBreathsCompleted < breaths {
                let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: dots, animationCurve: .easeOut(duration: breathDuration + -0.4))
                // 0x100e950a4
                animator.addAnimations { [self] in
                    breathe(breaths)
                }
                animator.startAnimation(afterDelay: 0.2)
                totalBreathsCompleted += 1
            }
        }
        if elapsedTime < line.endTime, line.endTime + -1.8 < elapsedTime, !fadeOutCued {
            cueFadeOut()
        }
    }

    // 0x100e940c0
    func breathe(_ breaths: Int) {
        for dot in dots {
            if breaths % 2 == 1 {
                dot.setAffineTransform(Self.breathInTransform)
            } else {
                dot.setAffineTransform(Self.breathOutTransform)
            }
        }
    }

    // 0x100e94260
    func cueFadeOut() {
        if fadeOutCued {
            return
        }
        fadeOutCued = true
        currentElapsedTime = nil
        let grow = MusicNPLayerPropertyAnimator(delay: 0, layers: dots, animationCurve: .timingFunction(c1x: 0.25, c1y: 0.1, c2x: 0.25, c2y: 1.0, duration: 1.0))
        // 0x100e95054
        grow.addAnimations { [self] in
            growDots()
        }
        grow.startAnimation(afterDelay: nil)
        let fade = MusicNPLayerPropertyAnimator(delay: 0, layers: dots, animationCurve: .easeIn(duration: 0.3))
        // 0x100e9505c
        fade.addAnimations { [self] in
            hideDots()
        }
        fade.startAnimation(afterDelay: 1.0)
        let shrink = MusicNPLayerPropertyAnimator(delay: 0, layers: dots, animationCurve: .easeIn(duration: 0.5))
        // 0x100e95064
        shrink.addAnimations { [self] in
            shrinkDots()
        }
        shrink.startAnimation(afterDelay: 1.0)
    }

    // 0x100e9489c
    func growDots() {
        for dot in dots {
            dot.setAffineTransform(Self.fadeOutGrowTransform)
        }
    }

    // 0x100e949e8
    func hideDots() {
        for dot in dots {
            dot.opacity = 0
        }
    }

    // 0x100e94ad4
    func shrinkDots() {
        for dot in dots {
            dot.setAffineTransform(Self.fadeOutShrinkTransform)
        }
    }
}

extension MusicNPSyncedLyricsInstrumentalContentLayer: MusicNPSyncedLyricsLineContentLayer {}

extension MusicNPLayerPropertyAnimator {
    // 0x100e643b0
    func addAnimations(for layers: [CALayer], _ animation: @escaping () -> Void) {
        for layer in layers where !self.layers.contains(where: { $0 === layer }) {
            self.layers.append(layer)
        }
        animations.append(animation)
    }
}

extension CALayer {
    // 0x100e037b4
    var untransformedFrame: CGRect {
        CGRect(
            x: position.x - bounds.width * anchorPoint.x,
            y: position.y - bounds.height * anchorPoint.y,
            width: bounds.width,
            height: bounds.height
        )
    }

    // 0x100e03ba0
    func musicNPSetAnchorPoint(_ point: CGPoint, preservingFrame: Bool) {
        guard preservingFrame else {
            anchorPoint = point
            return
        }
        let frame = untransformedFrame
        anchorPoint = point
        musicNPSetUntransformedFrame(frame)
    }

    // 0x100e0389c
    func musicNPSetUntransformedFrame(_ frame: CGRect) {
        position = CGPoint(x: frame.minX + frame.width * anchorPoint.x, y: frame.minY + frame.height * anchorPoint.y)
        bounds = CGRect(origin: bounds.origin, size: frame.size)
    }
}
