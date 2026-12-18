import SwiftUI
import UIKit

/// The rim over every picture: Apple's clear Liquid Glass made to look like
/// the macOS Dock's (owner, Dec 16: the rim comes from real glass lighting;
/// drawn strokes and tints look fake). The recipe is docs/design/DOCK-GLASS.md.
/// - No fog: stock clear glass adds a ~7 pt blur and a faint white face fill;
///   the Dock shows its backdrop unblurred. Edge refraction stays stock.
/// - Top and bottom edge light, built the way the Dock builds its rims
///   (RimLayerController): a CASDFLayer whose shape is a rounded-rect element,
///   lit by a CASDFKeyFillHighlightEffect (key light on top, fill on bottom).
/// All private (CA filter keys and CASDF* classes, checked on iOS 27.0.1's
/// device cache, Dec 16); every name is looked up at run time and a missing
/// one leaves plain clear glass, never a crash.
struct DockGlass: TouchlessRepresentable {
    let corner: CGFloat

    func makeUIView(context: Context) -> DockGlassHost { DockGlassHost() }

    func updateUIView(_ host: DockGlassHost, context: Context) {
        host.glass.corner = corner
    }
}

final class DockGlassHost: TouchlessView {
    let glass = DockGlassView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        glass.frame = bounds
        glass.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(glass)
    }

    required init?(coder: NSCoder) { nil }
}

final class DockGlassView: UIVisualEffectView {
    /// UIKit rebuilds the backdrop filter on layout and when the app comes
    /// back, so these are applied again after both.
    private static let backdropOverrides: [String: Any] = [
        "inputBlurRadius": 0,
        "inputFaceColorMatrixFillColor": UIColor.white.withAlphaComponent(0).cgColor,
    ]

    private let rim = DockRim()
    private var filtersWatch: NSKeyValueObservation?
    private var isApplying = false
    private weak var watched: CALayer?

    var corner: CGFloat = 0 {
        didSet {
            guard corner != oldValue else { return }
            cornerConfiguration = .uniformCorners(radius: .fixed(corner))
            setNeedsLayout()
        }
    }

    init() {
        super.init(effect: UIGlassEffect(style: .clear))
        NotificationCenter.default.addObserver(self, selector: #selector(becameActive),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    required init?(coder: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        applyOverrides()
        DispatchQueue.main.async { [weak self] in self?.applyOverrides() }
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil { setNeedsLayout() }
    }

    /// UIKit's own rebuild lands in a layout pass, which applies them again.
    @objc private func becameActive() {
        applyOverrides()
        setNeedsLayout()
    }

    private func applyOverrides() {
        guard !isApplying else { return }
        isApplying = true
        defer { isApplying = false }
        if let backdrop = Self.find(outermostLayer, Self.glassBackground), let filter = Self.glassBackground(backdrop) {
            if watched !== backdrop {
                watched = backdrop
                filtersWatch = backdrop.observe(\.filters, options: []) { [weak self] _, _ in
                    self?.applyOverrides()
                }
            }
            for (key, value) in Self.backdropOverrides where filter.value(forKey: key) != nil {
                backdrop.setValue(value, forKeyPath: "filters.glassBackground.\(key)")
            }
        }
        rim.install(on: contentView.layer, corner: corner)
    }

    /// UIKit draws the glass in layers beside the view's own, under one
    /// outer layer (_UIMultiLayer) that holds both.
    private var outermostLayer: CALayer {
        guard let outer = layer.superlayer, NSStringFromClass(type(of: outer)).contains("MultiLayer") else { return layer }
        return outer
    }

    private static func glassBackground(_ layer: CALayer) -> NSObject? {
        (layer.filters ?? []).lazy.compactMap { $0 as? NSObject }.first {
            $0.responds(to: NSSelectorFromString("name")) && ($0.value(forKey: "name") as? String) == "glassBackground"
        }
    }

    private static func find(_ layer: CALayer, _ match: (CALayer) -> NSObject?) -> CALayer? {
        if match(layer) != nil { return layer }
        for sub in layer.sublayers ?? [] {
            if let hit = find(sub, match) { return hit }
        }
        return nil
    }
}

/// The Dock's rim: SDF layer + rounded-rect element + key/fill highlight,
/// added with plusL so it adds light instead of painting white.
/// Values from docs/design/DOCK-GLASS.md.
private final class DockRim {
    private let layer = (NSClassFromString("CASDFLayer") as? CALayer.Type)?.init()
    private let shape = (NSClassFromString("CASDFElementLayer") as? CALayer.Type)?.init()

    init() {
        guard let layer, let shape,
              let effect = (NSClassFromString("CASDFKeyFillHighlightEffect") as? NSObject.Type)?.init() else { return }
        let white = UIColor.white.cgColor
        let spread = 50 * Double.pi / 180
        let light: [String: Any] = [
            "keyColor": white, "fillColor": white,
            "keyAmount": 0.07, "fillAmount": 0.07,
            "keyAngle": 0.0, "fillAngle": Double.pi,
            "keyHeight": 0.75, "fillHeight": 0.75,
            "keySpread": spread, "fillSpread": spread,
            "curvature": 0.7,
            "diffuseAmountScale": 0.15, "diffuseHeightScale": 8.0, "diffuseSpreadScale": 0.65,
        ]
        for (key, value) in light { Self.set(effect, key, value) }
        Self.set(layer, "effect", effect)
        Self.set(layer, "smoothness", 8.0)
        layer.compositingFilter = "plusL"
        layer.addSublayer(shape)
    }

    func install(on root: CALayer, corner: CGFloat) {
        guard let layer, let shape else { return }
        if layer.superlayer !== root || root.sublayers?.last !== layer { root.addSublayer(layer) }
        if layer.frame != root.bounds {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            layer.frame = root.bounds
            shape.frame = root.bounds
            CATransaction.commit()
        }
        shape.cornerRadius = corner
        shape.cornerCurve = .continuous
    }

    /// KVC only on a property the object has: a key Apple renamed is skipped.
    private static func set(_ object: NSObject, _ key: String, _ value: Any) {
        guard object.responds(to: NSSelectorFromString(key)) else { return }
        object.setValue(value, forKey: key)
    }
}
