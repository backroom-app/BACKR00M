import UIKit
import CoreText
import ObjectiveC

enum MusicNPPrivateUIKit {
    static let roundToScale: @convention(c) (CGFloat, CGFloat) -> CGFloat = {
        PrivateSymbol.uiRoundToScale.resolved({ unsafeBitCast($0, to: (@convention(c) (CGFloat, CGFloat) -> CGFloat).self) }, absent: nil)!
    }()

    static let rectCenteredYInRectScale: @convention(c) (CGRect, CGRect, CGFloat) -> CGRect = {
        PrivateSymbol.uiRectCenteredYInRectScale.resolved({ unsafeBitCast($0, to: (@convention(c) (CGRect, CGRect, CGFloat) -> CGRect).self) }, absent: nil)!
    }()

    static let fontGetLanguageAwareOutsets: @convention(c) (CTFont, UnsafeMutablePointer<CGFloat>, UnsafeMutablePointer<CGFloat>, UnsafeMutablePointer<CGFloat>, UnsafeMutablePointer<CGFloat>) -> Bool = {
        PrivateSymbol.ctFontGetLanguageAwareOutsets.resolved({ unsafeBitCast($0, to: (@convention(c) (CTFont, UnsafeMutablePointer<CGFloat>, UnsafeMutablePointer<CGFloat>, UnsafeMutablePointer<CGFloat>, UnsafeMutablePointer<CGFloat>) -> Bool).self) }, absent: nil)!
    }()

    static let fontCopySystemUIFontExcessiveLineHeightCharacterSet: @convention(c) () -> Unmanaged<CFCharacterSet> = {
        PrivateSymbol.ctFontCopySystemUIFontExcessiveLineHeightCharacterSet.resolved({ unsafeBitCast($0, to: (@convention(c) () -> Unmanaged<CFCharacterSet>).self) }, absent: nil)!
    }()

    static func isNaturallyRTL(_ string: String) -> Bool {
        let selector = NSSelectorFromString("_isNaturallyRTL")
        let object = string as NSString
        guard let method = class_getInstanceMethod(object_getClass(object), selector) else { return false }
        let function = unsafeBitCast(method_getImplementation(method), to: (@convention(c) (AnyObject, Selector) -> Bool).self)
        return function(object, selector)
    }
}

@MainActor
protocol MusicNPMarqueeViewDelegate: AnyObject {
    func marqueeViewDidEndMarqueeIteration(_ marqueeView: MusicNPMarqueeView, finished: Bool)
}

final class MusicNPMarqueeContentView: UIView {
    // 0x100a61b4c
    override class var layerClass: AnyClass { CAReplicatorLayer.self }

    // 0x100a61b58
    @objc(_intrinsicContentSizeInvalidatedForChildView:)
    func _intrinsicContentSizeInvalidated(forChildView child: UIView) {
        guard let marquee = superview as? MusicNPMarqueeView else { return }
        if marquee.viewForContentSize === child {
            marquee.invalidateIntrinsicContentSize()
        }
    }
}

final class MusicNPMarqueeView: UIView, @MainActor CAAnimationDelegate, MusicNPTitleGlissSource {
    static let layerAnimationKey = "_MPUMarqueeViewLayerAnimationKey"
    static let animationIdentifierKey = "_MPUMarqueeViewAnimationIdentifierKey"

    private(set) var marqueeDelay: Double = 0
    private(set) var marqueeScrollRate: Double = 0
    private(set) var fadeEdgeInsets: UIEdgeInsets = .zero
    let coordinatedMarqueeViews: NSPointerArray
    let contentView: MusicNPMarqueeContentView
    weak var primaryMarqueeView: MusicNPMarqueeView?
    private(set) var options: Int = 0
    private(set) var isMarqueeEnabled = false
    private(set) var contentSize: CGSize = .zero
    private(set) var contentGap: CGFloat = 0
    private(set) var animationDirection: Int = 0
    private(set) weak var animationReferenceView: UIView?
    private(set) var viewForContentSize: UIView?
    var currentAnimationID: UUID?
    weak var delegate: MusicNPMarqueeViewDelegate?
    var disabledMarqueeForSceneBackground = false

    // 0x100a60ec8
    override init(frame: CGRect) {
        coordinatedMarqueeViews = NSPointerArray.weakObjects()
        contentView = MusicNPMarqueeContentView(frame: .zero)
        super.init(frame: frame)
        marqueeDelay = 3.0
        marqueeScrollRate = 30.0
        fadeEdgeInsets = .zero
        clipsToBounds = true
        contentView.frame = bounds
        addSubview(contentView)
        NotificationCenter.default.addObserver(self, selector: #selector(sceneDidEnterBackgroundNotification(_:)), name: UIScene.didEnterBackgroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(sceneWillEnterForegroundNotification(_:)), name: UIScene.willEnterForegroundNotification, object: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    private var replicatorLayer: CAReplicatorLayer { contentView.layer as! CAReplicatorLayer }

    private var isRightToLeft: Bool { animationDirection == 1 }

    // 0x100040a64
    override func layoutSubviews() {
        super.layoutSubviews()
        contentView.semanticContentAttribute = animationDirection == 0 ? .forceLeftToRight : .forceRightToLeft
        let bounds = self.bounds
        let layoutIsRightToLeft = effectiveUserInterfaceLayoutDirection == .rightToLeft
        let distance = max(contentSize.width + contentGap, bounds.width)
        replicatorLayer.instanceTransform = CATransform3DMakeTranslation((isRightToLeft ? -1 : 1) * distance, 0, 0)
        replicatorLayer.instanceCount = 2
        let leading = layoutIsRightToLeft ? fadeEdgeInsets.right : fadeEdgeInsets.left
        var frame = MusicNPPrivateUIKit.rectCenteredYInRectScale(CGRect(x: leading, y: 0, width: contentSize.width, height: contentSize.height), bounds, 0.0)
        if frame.width < bounds.width - fadeEdgeInsets.left {
            frame.size.width += bounds.width - (contentSize.width + fadeEdgeInsets.left)
        }
        if layoutIsRightToLeft {
            frame.origin.x = bounds.maxX - frame.minX - frame.width
        }
        contentView.frame = frame
        if fadeEdgeInsets != .zero {
            _applyMarqueeFade()
        } else {
            gradientLayer?.removeFromSuperlayer()
        }
    }

    // 0x100040e5c
    func _applyMarqueeFade() {
        if !_contentFits() {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            let gradient: CAGradientLayer
            if let existing = gradientLayer {
                gradient = existing
            } else {
                gradient = CAGradientLayer()
                gradient.colors = [UIColor.white.cgColor, UIColor.clear.cgColor, UIColor.clear.cgColor, UIColor.white.cgColor]
                gradient.compositingFilter = "destOut"
                layer.addSublayer(gradient)
            }
            let bounds = self.bounds
            let width = bounds.width
            gradient.locations = [
                0,
                NSNumber(value: Double(fadeEdgeInsets.left / width)),
                NSNumber(value: Double((width - fadeEdgeInsets.right) / width)),
                1
            ]
            gradient.bounds = bounds
            gradient.position = CGPoint(x: bounds.midX, y: bounds.midY)
            gradient.startPoint = CGPoint(x: 0, y: bounds.midY)
            gradient.endPoint = CGPoint(x: 1, y: bounds.midY)
            CATransaction.commit()
        } else {
            gradientLayer?.removeFromSuperlayer()
        }
    }

    // 0x1000411c4
    func _contentFits() -> Bool {
        let leading = isRightToLeft ? fadeEdgeInsets.right : fadeEdgeInsets.left
        let scale = traitCollection.displayScale
        return MusicNPPrivateUIKit.roundToScale(contentSize.width, scale) <= MusicNPPrivateUIKit.roundToScale(bounds.width - leading, scale)
    }

    // 0x100041824
    var gradientLayer: CAGradientLayer? {
        layer.sublayers?.last as? CAGradientLayer
    }

    // 0x10004a9c4
    func _duration() -> Double {
        (options & 2 != 0 ? 0 : marqueeDelay) + Double(contentSize.width + contentGap) * (1 / marqueeScrollRate)
    }

    private var coordinatedViews: [MusicNPMarqueeView] {
        coordinatedMarqueeViews.allObjects.compactMap { $0 as? MusicNPMarqueeView }
    }

    // 0x10004a694
    func _createMarqueeAnimationIfNeeded() {
        if let primary = primaryMarqueeView {
            primary._createMarqueeAnimationIfNeeded()
            return
        }
        guard superview != nil, isMarqueeEnabled else { return }
        var maximumDuration = _duration()
        for view in coordinatedViews {
            maximumDuration = max(maximumDuration, view._duration())
        }
        let beginTime = contentView.layer.animation(forKey: Self.layerAnimationKey)?.beginTime ?? CACurrentMediaTime()
        _createMarqueeAnimationIfNeeded(withMaximumDuration: maximumDuration, beginTime: beginTime)
        for view in coordinatedViews {
            view._createMarqueeAnimationIfNeeded(withMaximumDuration: maximumDuration, beginTime: beginTime)
        }
    }

    // 0x10004ab58
    func _createMarqueeAnimationIfNeeded(withMaximumDuration maximumDuration: Double, beginTime: Double) {
        guard contentView.layer.animation(forKey: Self.layerAnimationKey) == nil, !_contentFits() else { return }
        let identifier = UUID()
        currentAnimationID = identifier
        let referenceWidth = animationReferenceView?.bounds.width ?? 0
        let extra = max(0, referenceWidth - fadeEdgeInsets.left - fadeEdgeInsets.right - contentSize.width)
        var offset = -contentSize.width - contentGap - extra
        if animationDirection == 1 {
            offset = -offset
        }
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.values = [0.0, 0.0, offset, offset]
        animation.keyTimes = [0.0, NSNumber(value: marqueeDelay / maximumDuration), NSNumber(value: _duration() / maximumDuration), 1.0]
        animation.duration = maximumDuration
        animation.beginTime = beginTime
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        animation.delegate = self
        animation.setValue(identifier as NSUUID, forKey: Self.animationIdentifierKey)
        animation.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 60)
        contentView.layer.add(animation, forKey: Self.layerAnimationKey)
    }

    // 0x10004a538
    func _tearDownMarqueeAnimation() {
        contentView.layer.removeAnimation(forKey: Self.layerAnimationKey)
    }

    // 0x100040584
    override var bounds: CGRect {
        get { super.bounds }
        set {
            let old = super.bounds.size
            super.bounds = newValue
            if old != newValue.size {
                _tearDownMarqueeAnimation()
                _createMarqueeAnimationIfNeeded()
                setNeedsLayout()
            }
        }
    }

    // 0x100a61044
    override var frame: CGRect {
        get { super.frame }
        set {
            let old = super.frame.size
            super.frame = newValue
            if old != newValue.size {
                _tearDownMarqueeAnimation()
                _createMarqueeAnimationIfNeeded()
            }
        }
    }

    // 0x10005fe18
    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil {
            _tearDownMarqueeAnimation()
        } else {
            _createMarqueeAnimationIfNeeded()
        }
    }

    // 0x100061248
    func setMarqueeEnabled(_ enabled: Bool, withOptions options: Int) {
        if options == self.options && enabled == isMarqueeEnabled { return }
        self.options = options
        if enabled != isMarqueeEnabled {
            isMarqueeEnabled = enabled
            if options & 1 != 0,
               contentView.layer.animation(forKey: Self.layerAnimationKey) != nil,
               let presentation = contentView.layer.presentation(),
               abs(presentation.affineTransform().tx) >= .ulpOfOne {
                _createMarqueeAnimationIfNeeded()
                return
            }
            _tearDownMarqueeAnimation()
        }
        _createMarqueeAnimationIfNeeded()
    }

    // 0x100a614b4
    func setMarqueeEnabled(_ enabled: Bool) {
        setMarqueeEnabled(enabled, withOptions: 0)
    }

    // 0x100a61240
    func animationDidStop(_ animation: CAAnimation, finished: Bool) {
        guard let identifier = animation.value(forKey: Self.animationIdentifierKey) as? NSUUID,
              identifier as UUID == currentAnimationID else { return }
        _tearDownMarqueeAnimation()
        delegate?.marqueeViewDidEndMarqueeIteration(self, finished: finished)
        if finished {
            options &= ~2
            _createMarqueeAnimationIfNeeded()
        }
    }

    // 0x100a61348
    func setContentGap(_ contentGap: CGFloat) {
        guard self.contentGap != contentGap else { return }
        self.contentGap = contentGap
        _tearDownMarqueeAnimation()
        _createMarqueeAnimationIfNeeded()
        setNeedsLayout()
    }

    // 0x100a613a8
    func setContentSize(_ contentSize: CGSize) {
        guard self.contentSize != contentSize else { return }
        self.contentSize = contentSize
        _tearDownMarqueeAnimation()
        _createMarqueeAnimationIfNeeded()
        setNeedsLayout()
    }

    // 0x100a6140c
    func setMarqueeDelay(_ marqueeDelay: Double) {
        self.marqueeDelay = marqueeDelay
    }

    // 0x100a614bc
    func setMarqueeScrollRate(_ marqueeScrollRate: Double) {
        self.marqueeScrollRate = marqueeScrollRate
        _tearDownMarqueeAnimation()
        _createMarqueeAnimationIfNeeded()
    }

    // 0x100a615fc
    func setFadeEdgeInsets(_ fadeEdgeInsets: UIEdgeInsets) {
        guard self.fadeEdgeInsets != fadeEdgeInsets else { return }
        self.fadeEdgeInsets = fadeEdgeInsets
        setNeedsLayout()
    }

    // 0x100a615d8
    func setAnimationDirection(_ animationDirection: Int) {
        self.animationDirection = animationDirection
    }

    // 0x100a61430
    func setAnimationReferenceView(_ view: UIView?) {
        guard animationReferenceView !== view else { return }
        animationReferenceView = view
        _createMarqueeAnimationIfNeeded()
    }

    // 0x100a61648
    func addCoordinatedMarqueeView(_ view: MusicNPMarqueeView) {
        if let primary = primaryMarqueeView {
            primary.addCoordinatedMarqueeView(view)
            return
        }
        view.primaryMarqueeView = self
        coordinatedMarqueeViews.addPointer(Unmanaged.passUnretained(view).toOpaque())
    }

    // 0x100a61740
    func resetMarqueePosition() {
        _tearDownMarqueeAnimation()
        _createMarqueeAnimationIfNeeded()
    }

    // 0x100a61778
    @objc func sceneDidEnterBackgroundNotification(_ notification: Notification) {
        guard let scene = notification.object as? UIScene, scene === window?.windowScene else { return }
        if isMarqueeEnabled {
            disabledMarqueeForSceneBackground = true
            setMarqueeEnabled(false)
        }
    }

    // 0x100a61868
    @objc func sceneWillEnterForegroundNotification(_ notification: Notification) {
        guard let scene = notification.object as? UIScene, scene === window?.windowScene else { return }
        if disabledMarqueeForSceneBackground {
            disabledMarqueeForSceneBackground = false
            setMarqueeEnabled(true)
        }
    }

    // 0x10003da00
    override var intrinsicContentSize: CGSize {
        var size = viewForContentSize?.sizeThatFits(UIView.layoutFittingExpandedSize) ?? contentSize
        size.width += fadeEdgeInsets.left + fadeEdgeInsets.right
        return size
    }

    // 0x10003fda0
    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let intrinsic = intrinsicContentSize
        return CGSize(
            width: size.width <= 0 ? intrinsic.width : min(size.width, intrinsic.width),
            height: size.height <= 0 ? intrinsic.height : min(size.height, intrinsic.height)
        )
    }

    // 0x100a610e8
    override func invalidateIntrinsicContentSize() {
        super.invalidateIntrinsicContentSize()
        if let view = viewForContentSize {
            setContentSize(view.sizeThatFits(UIView.layoutFittingExpandedSize))
        }
    }

    // 0x100a61514
    func setViewForContentSize(_ view: UIView?) {
        if let view {
            assert(view.isDescendant(of: contentView))
        }
        viewForContentSize = view
        invalidateIntrinsicContentSize()
    }

    // 0x100a61158
    override var forFirstBaselineLayout: UIView {
        contentView.subviews.first?.forFirstBaselineLayout ?? super.forFirstBaselineLayout
    }

    // 0x100a611cc
    override var forLastBaselineLayout: UIView {
        contentView.subviews.first?.forLastBaselineLayout ?? super.forLastBaselineLayout
    }
}
