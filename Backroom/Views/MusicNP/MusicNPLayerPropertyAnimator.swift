import UIKit

@MainActor
protocol MusicNPLayerPropertyAnimatorSource: AnyObject {
    var animatableKeyPaths: [String] { get }
    var additiveKeyPaths: Set<String> { get }
    func add(_ value: NSObject, to base: NSObject, multipliedBy factor: Int32) -> NSObject?
    func setHighFrameRateReason(_ reason: UInt32, on animation: CAAnimation)
    func filter(ofType type: String) -> NSObject
}

enum MusicNPLyricsAnimationStatus {
    case animating(MusicNPLayerPropertyAnimator?)
    case reverseAnimating(MusicNPLayerPropertyAnimator?)
    case initialState
    case finalState
}

@MainActor
final class MusicNPLayerPropertyAnimator {
    enum State: UInt8 {
        case inactive = 0
        case active = 1
    }

    enum AnimationCurve {
        case spring(MusicNPSyncedLyricsSpring)
        case easeInOut(duration: Double)
        case easeIn(duration: Double)
        case easeOut(duration: Double)
        case linear(duration: Double)
        case timingFunction(c1x: Double, c1y: Double, c2x: Double, c2y: Double, duration: Double)
    }

    static weak var source: MusicNPLayerPropertyAnimatorSource?
    static var isPerformingAnimations = false

    var delay: Double
    var state: State
    var animationCurve: AnimationCurve
    var layers: [CALayer]
    var animations: [() -> Void]
    var extraKeyPaths: Set<String>
    var completionHandlers: [() -> Void]
    var layerAnimationMap: [CALayer: [String]]
    var totalAnimations: Int
    var completionCount: Int

    // 0x100e64234
    init(delay: Double, layers: [CALayer], animationCurve: AnimationCurve) {
        self.delay = 0
        self.state = .inactive
        self.layers = []
        self.animations = []
        self.extraKeyPaths = []
        self.completionHandlers = []
        self.layerAnimationMap = [:]
        self.totalAnimations = 0
        self.completionCount = 0
        var unique: [CALayer] = []
        for layer in layers where !unique.contains(where: { $0 === layer }) {
            unique.append(layer)
        }
        self.layers = unique
        self.animationCurve = animationCurve
        self.delay = delay
    }

    func addAnimations(_ animation: @escaping () -> Void) {
        animations.append(animation)
    }

    // 0x100e643b0
    func addAnimations(to layers: [CALayer], _ animation: @escaping () -> Void) {
        // 0x100e6364c
        var unique: [CALayer] = []
        for layer in layers where !unique.contains(where: { $0 === layer }) {
            unique.append(layer)
        }
        for layer in unique where !self.layers.contains(where: { $0 === layer }) {
            self.layers.append(layer)
        }
        animations.append(animation)
    }

    func addAnimations(to layer: CALayer, keyPath: String, _ animation: @escaping () -> Void) {
        if !layers.contains(where: { $0 === layer }) {
            layers.append(layer)
        }
        extraKeyPaths.insert(keyPath)
        animations.append(animation)
    }

    func addCompletion(_ completion: @escaping () -> Void) {
        completionHandlers.append(completion)
    }

    var keyPaths: [String] {
        let base = Self.source?.animatableKeyPaths ?? []
        return base + extraKeyPaths.filter { !base.contains($0) }
    }

    func finish() {
        state = .inactive
        completionHandlers = []
        layerAnimationMap = [:]
        totalAnimations = 0
        completionCount = 0
    }

    func animationDidFinish(_ finished: Bool) {
        completionCount += 1
        if completionCount < totalAnimations {
            return
        }
        for completion in completionHandlers {
            completion()
        }
        finish()
    }

    // 0x100e64968
    func startAnimation(afterDelay newDelay: Double?) {
        if let newDelay {
            delay = newDelay
        }
        if !Self.isPerformingAnimations && CATransaction.disableActions() {
            for animation in animations {
                animation()
            }
            for completion in completionHandlers {
                completion()
            }
            finish()
            return
        }
        if animations.isEmpty {
            return
        }
        let keyPaths = keyPaths
        totalAnimations = 0
        var fromValues: [CALayer: [String: NSObject]] = [:]
        for layer in layers {
            var values: [String: NSObject] = [:]
            for keyPath in keyPaths {
                if let value = layer.value(forKeyPath: keyPath) as? NSObject {
                    values[keyPath] = value
                } else {
                    values.removeValue(forKey: keyPath)
                }
            }
            fromValues[layer] = values
        }
        let wasPerforming = Self.isPerformingAnimations
        Self.isPerformingAnimations = true
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for animation in animations {
            animation()
        }
        Self.isPerformingAnimations = wasPerforming
        animations = []
        let additive = Self.source?.additiveKeyPaths ?? []
        for layer in layers {
            guard let values = fromValues[layer] else {
                continue
            }
            var keys: [String] = []
            for keyPath in keyPaths {
                guard let toValue = layer.value(forKeyPath: keyPath) as? NSObject else {
                    continue
                }
                guard !values.isEmpty, let fromValue = values[keyPath] else {
                    continue
                }
                if fromValue.isEqual(toValue) {
                    continue
                }
                let key = UUID().uuidString + "-" + keyPath
                let animation: CABasicAnimation
                switch animationCurve {
                case .spring(let spring):
                    let springAnimation = CASpringAnimation(keyPath: keyPath)
                    springAnimation.damping = spring.damping
                    springAnimation.mass = spring.mass
                    springAnimation.stiffness = spring.stiffness
                    springAnimation.duration = springAnimation.settlingDuration
                    animation = springAnimation
                case .easeInOut(let duration):
                    animation = CABasicAnimation(keyPath: keyPath)
                    animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                    animation.duration = duration
                case .easeIn(let duration):
                    animation = CABasicAnimation(keyPath: keyPath)
                    animation.timingFunction = CAMediaTimingFunction(name: .easeIn)
                    animation.duration = duration
                case .easeOut(let duration):
                    animation = CABasicAnimation(keyPath: keyPath)
                    animation.timingFunction = CAMediaTimingFunction(name: .easeOut)
                    animation.duration = duration
                case .linear(let duration):
                    animation = CABasicAnimation(keyPath: keyPath)
                    animation.timingFunction = CAMediaTimingFunction(name: .linear)
                    animation.duration = duration
                case .timingFunction(let c1x, let c1y, let c2x, let c2y, let duration):
                    animation = CABasicAnimation(keyPath: keyPath)
                    animation.timingFunction = CAMediaTimingFunction(controlPoints: Float(c1x), Float(c1y), Float(c2x), Float(c2y))
                    animation.duration = duration
                }
                animation.preferredFrameRateRange = CAFrameRateRange(minimum: 80, maximum: 120, preferred: 120)
                Self.source?.setHighFrameRateReason(0x120002, on: animation)
                if !additive.contains(keyPath) {
                    var start: NSObject = fromValue
                    if let presented = layer.presentation()?.value(forKeyPath: keyPath) as? NSObject {
                        start = presented
                    }
                    animation.fromValue = start
                    animation.toValue = toValue
                    for existing in layer.animationKeys() ?? [] where existing.contains("-" + keyPath) {
                        layer.removeAnimation(forKey: existing)
                        break
                    }
                } else {
                    animation.isAdditive = true
                    animation.fromValue = Self.source?.add(toValue, to: fromValue, multipliedBy: -1)
                    animation.toValue = Self.source?.add(toValue, to: toValue, multipliedBy: -1)
                }
                animation.beginTime = CACurrentMediaTime() + delay
                animation.fillMode = .both
                animation.isRemovedOnCompletion = true
                animation.delegate = MusicNPLayerPropertyAnimatorCompletion { [weak self] finished in
                    self?.animationDidFinish(finished)
                }
                layer.add(animation, forKey: key)
                keys.append(key)
            }
            layerAnimationMap[layer] = keys
            totalAnimations += keys.count
        }
        if totalAnimations == 0 {
            for completion in completionHandlers {
                completion()
            }
            finish()
        } else {
            state = .active
        }
        CATransaction.commit()
    }

    // 0x100e662a8
    func stopAnimation(keepingPresentation: Bool) {
        for layer in layers {
            guard let keys = layerAnimationMap[layer] else {
                continue
            }
            for key in keys {
                guard let animation = layer.animation(forKey: key) as? CABasicAnimation else {
                    continue
                }
                if keepingPresentation, let keyPath = animation.keyPath, let value = layer.presentation()?.value(forKeyPath: keyPath) {
                    // 0x100e03d80
                    CATransaction.begin()
                    CATransaction.setDisableActions(true)
                    // 0x100e66654
                    layer.setValue(value, forKeyPath: keyPath)
                    CATransaction.commit()
                }
                layer.removeAnimation(forKey: key)
            }
        }
        for completion in completionHandlers {
            completion()
        }
        // 0x100e666e4
        reset()
    }
}

final class MusicNPLayerPropertyAnimatorCompletion: NSObject, CAAnimationDelegate {
    let completion: @MainActor (Bool) -> Void

    init(_ completion: @escaping @MainActor (Bool) -> Void) {
        self.completion = completion
    }

    nonisolated func animationDidStop(_ anim: CAAnimation, finished flag: Bool) {
        let completion = completion
        MainActor.assumeIsolated {
            completion(flag)
        }
    }
}
