import SwiftUI
import os
import SwiftUIPrivate

extension MCUI {
    #if MCUI_APPLE_INTERNAL
    // 0x1ce2492ac
    struct MarqueeingContent<Content: View>: View {
        let content: Content
        let configuration: MarqueeConfiguration
        @Binding var animationDuration: Double   // 0x1ce143b74, 0x1ce143bd4
        @Environment(\.badge) var badge: MCUI.BadgeConfiguration?
        @Environment(\.marqueeBoundsRestrictedEdges) var boundsRestrictedEdges: Set<HorizontalEdge>
        @Environment(\.marqueeFeathering) var feathering: [HorizontalEdge: CGFloat]

        // 0x1ce143ec8
        var body: some View {
            HStack(alignment: .center, spacing: 0) {
                fn_1ce1447e0(self)   // 0x1ce150540
            }
            .accessibilityElement(children: .combine)
            .padding(.leading, fn_1ce143ec8Leading(self))   // 0x1ce143ec8
            .padding(.trailing, fn_1ce143ec8Trailing(self))   // 0x1ce143ec8
        }
    }
    #endif

    // 0x1ce249314
    struct ContentWithBadge<A: View, B: View>: View {
        let content: B
        @Environment(\.badge) var badge: MCUI.BadgeConfiguration?

        // 0x1cdec7280
        init(content: B) {
            self.content = content
        }

        // 0x1ce143c38
        var body: some View {
            fn_1ce143558(self)
        }
    }

    #if MCUI_APPLE_INTERNAL
    // 0x1ce24d6f4
    struct ShownWhenAppeared<Content: View, Placeholder: View>: View {
        let content: Content
        let placeholder: Placeholder
        #if MCUI_APPLE_INTERNAL
        var _isPresented: LazyState<Bool>
        var isPresented: Bool { get { _isPresented.wrappedValue } nonmutating set { _isPresented.wrappedValue = newValue } }
        #endif

        // 0x1ce1ddda4
        init(content: () -> Content, placeholder: () -> Placeholder) {
            self.content = content()
            self.placeholder = placeholder()
            #if MCUI_APPLE_INTERNAL
            self._isPresented = MCUI.fn_1ce1dde48(nil)   // 0x1ce1dde48
            #endif
        }

        var body: some View {
            fn_1ce1de0a4(self)   // 0x1ce1de0a4
        }
    }
    #endif
}

extension MCUI.Marquee: View where Content: View {
    // 0x1ce141d4c
    var body: some View {
        ViewThatFits(in: .horizontal) {
            fn_1ce1420c0(self, configuration.loggingContext)   // 0x1ce1420c0
        }
    }
}

// 0x1ce1420c0
@MainActor @ViewBuilder
func fn_1ce1420c0<C: View>(_ marquee: MCUI.Marquee<C>, _ loggingContext: String) -> some View {
    MCUI.ContentWithBadge<C, C>(content: marquee.content)   // 0x1cdec7280
        .padding(.trailing, fn_1ce1420c0TrailingLength(marquee))   // 0x1d014ba00
        .onAppear { MCUI.fn_1ce150ed0(loggingContext) }   // 0x1d014ba40
    #if MCUI_APPLE_INTERNAL
    if marquee.isActive {   // 0x1ce1428c4
        MCUI.ShownWhenAppeared(
            content: { fn_1ce142b10(marquee, loggingContext) },   // 0x1ce150ef4
            placeholder: { MCUI.fn_1ce150f24(marquee) }   // 0x1ce150f24
        )   // 0x1ce142954
    }
    #endif
}   // 0x1cdec023c
// 0x1ce1420c0
func fn_1ce1420c0TrailingLength<C: View>(_ marquee: MCUI.Marquee<C>) -> CGFloat {
    guard marquee.canExtendContentPastFrame else { return 0 }
    if MCUI.fn_1ce140f20(.trailing, marquee.boundsRestrictedEdges) { return 0 }
    if let badge = marquee.badge, badge.placement == .appended { return 0 }   // 0x1ce142744
    return -(fn_1ce1420c0TrailingLookup(marquee) ?? 8)
}
func fn_1ce1420c0TrailingLookup<C: View>(_ marquee: MCUI.Marquee<C>) -> CGFloat? {
    let lengths = marquee.feathering
    if lengths.isEmpty { return nil }
    // 0x1ce095de4
    return lengths[.trailing]
}
#if MCUI_APPLE_INTERNAL
// 0x1ce142b10
@MainActor func fn_1ce142b10<C: View>(_ marquee: MCUI.Marquee<C>, _ loggingContext: String) -> some View {
    let content = MCUI.MarqueeingContent(content: marquee.content, configuration: marquee.configuration, animationDuration: marquee._animationDuration.projectedValue)   // 0x1ce15054c, 0x1ce141b58, 0x1ce142f4c
    let feathering: [HorizontalEdge: CGFloat]
    if let legacyFeathering = marquee.legacyFeathering {   // 0x1ce142d6c
        feathering = [.leading: legacyFeathering, .trailing: legacyFeathering]   // 0x1ce14defc
    } else {
        feathering = marquee.feathering   // 0x1ce001fa8
    }
    return content
        .environment(\.marqueeFeathering, feathering)   // 0x1d014af80
        .onAppear { MCUI.fn_1ce150f30(loggingContext) }   // 0x1d014ba40
}
// 0x1ce1447e0
@ViewBuilder
@MainActor func fn_1ce1447e0<C: View>(_ view: MCUI.MarqueeingContent<C>) -> some View {
    let sized = view.content.textSizing(.adjustsForOversizedCharacters)   // 0x1d0177fd0, 0x1d0178060
    let label = fn_1ce143c3c(view, sized)
    MCUI.AnimatingContent(content: label, configuration: view.configuration, animationDuration: view.$animationDuration)   // 0x1ce14f4e8
        .preference(key: MCUI.MarqueeAnimationDurationKey.self, value: view.animationDuration)
        .opacity(view.configuration.isAnimating ? 1 : 0)
        .accessibilityHidden(!view.configuration.isAnimating)
        .overlay(alignment: .leading) { fn_1ce145a10(view, label) }   // 0x1ce1505d8
        .modifier(MCUI.MarqueeMaskModifier())
    if let badge = view.badge, badge.placement == .appended {
        Spacer()
            .frame(width: view.feathering[.trailing] ?? 8)
        Text(verbatim: " ")
            .accessibilityHidden(true)
        MCUI.BadgeView(badge: badge.display)
    }
    Text(verbatim: " ")
        .frame(width: 0, height: 0)
        .accessibilityHidden(true)
}
// 0x1ce143c3c
@ViewBuilder
@MainActor func fn_1ce143c3c<C: View, T: View>(_ view: MCUI.MarqueeingContent<C>, _ sized: T) -> some View {
    if let badge = view.badge, badge.placement == .embedded {
        MCUI.ContentWithBadge<C, T>(content: sized)
    } else {
        sized
    }
}
// 0x1ce145a10
@ViewBuilder
@MainActor func fn_1ce145a10<C: View, L: View>(_ view: MCUI.MarqueeingContent<C>, _ label: L) -> some View {
    if !view.configuration.isAnimating {
        label.fixedSize(horizontal: true, vertical: true)
    }
}
// 0x1ce143ec8
func fn_1ce143ec8Leading<C: View>(_ view: MCUI.MarqueeingContent<C>) -> CGFloat {
    guard MCUI.fn_1ce140f20(.leading, view.boundsRestrictedEdges) else { return 0 }
    return view.feathering[.leading] ?? 8
}
// 0x1ce143ec8
func fn_1ce143ec8Trailing<C: View>(_ view: MCUI.MarqueeingContent<C>) -> CGFloat {
    guard MCUI.fn_1ce140f20(.trailing, view.boundsRestrictedEdges) else { return 0 }
    if let badge = view.badge, badge.placement == .appended { return 0 }
    return view.feathering[.trailing] ?? 8
}
#endif
// 0x1ce143558
@MainActor func fn_1ce143558<C: View, B: View>(_ view: MCUI.ContentWithBadge<C, B>) -> some View {
    HStack(alignment: .center, spacing: nil) {
        fn_1ce143670(view)   // 0x1ce150674
    }
}
// 0x1ce143670
@ViewBuilder
@MainActor func fn_1ce143670<C: View, B: View>(_ view: MCUI.ContentWithBadge<C, B>) -> some View {
    view.content
    if let badge = view.badge {   // 0x1ce001db4
        Text(verbatim: " ")
            .accessibilityHidden(true)
        MCUI.BadgeView(badge: badge.display)
    }
}   // 0x1cdec023c
#if MCUI_APPLE_INTERNAL
// 0x1ce1de0a4
@MainActor func fn_1ce1de0a4<C: View, P: View>(_ view: MCUI.ShownWhenAppeared<C, P>) -> some View {
    ZStack(alignment: .center) {
        fn_1ce1de508(view)   // 0x1ce1de6ec
    }
    .onAppear { fn_1ce1de6fc(view) }   // 0x1ce1de6fc
    .onDisappear { fn_1ce1de704(view) }   // 0x1ce1de704
}
// 0x1ce1de508
@ViewBuilder
@MainActor func fn_1ce1de508<C: View, P: View>(_ view: MCUI.ShownWhenAppeared<C, P>) -> some View {
    if view.isPresented {   // 0x1d014c880
        view.content
    } else {
        view.placeholder
    }
}   // 0x1cdecc424
// 0x1ce1de6fc
func fn_1ce1de6fc<C: View, P: View>(_ view: MCUI.ShownWhenAppeared<C, P>) { fn_1ce1de674(view, true) }   // 0x1ce1de70c
// 0x1ce1de674
func fn_1ce1de674<C: View, P: View>(_ view: MCUI.ShownWhenAppeared<C, P>, _ appeared: Bool) {
    view.isPresented = appeared   // 0x1d014c890
}
// 0x1ce1de704
func fn_1ce1de704<C: View, P: View>(_ view: MCUI.ShownWhenAppeared<C, P>) { fn_1ce1de674(view, false) }   // 0x1ce1de70c
#endif

extension MCUI {
    // 0x1ce249190
    struct AnimatingContent<Content: View>: UIViewRepresentable {
        let content: Content
        let configuration: MarqueeConfiguration
        @Binding var animationDuration: Double

        // 0x1ce248cbc
        final class AnimatingContentView: UIView {
            // 0x1ce2491d8
            struct Configuration: Equatable {   // 0x1ce147124, 0x1ce146e38
                var base: MarqueeConfiguration
                var animationDurationMax: Double
                var layoutDirection: LayoutDirection
                var animationDirection: MarqueeAnimationDirection
            }

            // 0x1ce249220
            struct AnimationInput: Equatable {   // 0x1ce147134, 0x1ce146fe0
                var configuration: Configuration
                var availableWidth: CGFloat

                // 0x1ce14706c
                init(configuration: Configuration, availableWidth: CGFloat) {
                    self.configuration = configuration
                    self.availableWidth = availableWidth
                }
            }

            var previousAnimationInput: AnimationInput?
            @Binding var animationDuration: Double
            var configuration: Configuration
            var hostingController: UIHostingController<Content>? {
                didSet { fn_1ce149538(oldValue) }   // 0x1ce150a6c
            }

            // 0x1ce150788
            init(configuration: Configuration, animationDuration: Binding<Double>) {
                self.previousAnimationInput = nil
                self.hostingController = nil
                self.configuration = configuration
                self._animationDuration = animationDuration
                super.init(frame: .zero)
                backgroundColor = UIColor.clear
                registerForTraitChanges([UITraitLegibilityWeight.self]) { (view: AnimatingContentView, _: UITraitCollection) in   // 0x1ce150c8c
                    view.setNeedsLayout()   // 0x1ce150b20
                }
            }

            // 0x1ce150b24, 0x1ce147540
            required init?(coder: NSCoder) {
                fatalError("", file: "MediaCoreUI/Marquee.swift", line: 364)
            }

            // 0x1ce147574, 0x1ce1475ac
            override class var layerClass: AnyClass { CAReplicatorLayer.self }

            // 0x1ce149314
            var hostingView: UIView? { hostingController?.view }

            // 0x1ce149538
            func fn_1ce149538(_ oldValue: UIHostingController<Content>?) {
                oldValue?.view.removeFromSuperview()
                if let view = hostingController?.view {
                    addSubview(view)
                }
            }

            // 0x1ce146d68
            var fn_1ce146d68: CGSize { hostingView!.frame.size }

            // 0x1ce1473cc
            var loggingContext: String { configuration.base.loggingContext }   // 0x1ce210ba0

            // 0x1ce1471c8
            var fn_1ce1471c8: Bool {
                switch configuration.animationDirection {
                case .left:
                    return false
                case .right:
                    return true
                case .automatic:
                    return configuration.layoutDirection == .rightToLeft
                }
            }

            // 0x1ce1469a4
            func fn_1ce1469a4(_ content: Content, _ configuration: Configuration) {
                self.configuration = configuration
                previousAnimationInput = nil
                if let hostingController {
                    hostingController.rootView = content
                } else {
                    hostingController = UIHostingController(rootView: content)
                    hostingView?.backgroundColor = UIColor.clear
                    hostingController!.safeAreaRegions = []
                }
                fn_1ce147b48()
                setNeedsLayout()
            }

            // 0x1ce149270, 0x1ce1492b4
            override var intrinsicContentSize: CGSize {
                CGSize(width: UIView.noIntrinsicMetric, height: hostingView!.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)).height)
            }

            // 0x1ce147b00, 0x1ce1475d8
            override func layoutSubviews() {
                super.layoutSubviews()
                fn_1ce147614()
            }

            // 0x1ce147614
            func fn_1ce147614() {
                BadgeConfiguration.marqueeLogger.info("[Context: \(self.loggingContext, privacy: .public)] AnimatingContentView layoutSubviews with frame: \(String(describing: self.frame), privacy: .public)")
                fn_1ce147b48()
                let replicatorLayer = layer as! CAReplicatorLayer
                let width = fn_1ce146d68.width
                let offset = width + configuration.base.spacing   // 0x1ce210c28
                let translation = fn_1ce1471c8 ? -offset : offset
                CATransaction.begin()
                CATransaction.setDisableActions(true)
                replicatorLayer.instanceCount = 2
                replicatorLayer.instanceTransform = CATransform3DMakeTranslation(translation, 0, 0)
                CATransaction.commit()
                fn_1ce147e84()
            }

            // 0x1ce147b48
            func fn_1ce147b48() {
                let size = hostingView!.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude))
                var x: CGFloat = 0
                if fn_1ce1471c8 {
                    x = frame.width - size.width
                }
                hostingView!.frame = CGRect(x: x, y: 0, width: size.width, height: size.height)
                BadgeConfiguration.marqueeLogger.info("[Context: \(self.loggingContext, privacy: .public)] AnimatingContentView set hosting view frame to \(String(describing: self.hostingView!.frame), privacy: .public)")
            }

            // 0x1ce147e84
            func fn_1ce147e84() {
                let input = AnimationInput(configuration: configuration, availableWidth: fn_1ce146d68.width)
                if Optional(input) == previousAnimationInput {
                    fn_1ce149370(input)
                    return
                }
                let configuration = self.configuration
                guard configuration.base.isAnimating else {   // 0x1ce210c48
                    hostingView!.layer.removeAnimation(forKey: "marquee")
                    fn_1ce149370(input)
                    return
                }
                let distance = fn_1ce146d68.width + configuration.base.spacing   // 0x1ce210c28
                let layer = hostingView!.layer
                var beginTime: CFTimeInterval
                if let previous = previousAnimationInput, previous.configuration == configuration, let existing = layer.animation(forKey: "marquee") {
                    let now = CACurrentMediaTime()
                    let elapsed = now - existing.beginTime
                    beginTime = now - fmod(elapsed, distance / configuration.base.rate)   // 0x1ce210c88
                } else {
                    beginTime = CACurrentMediaTime() + configuration.base.delay   // 0x1ce210c68
                }
                var easeDuration: Double = configuration.base.delay > 0 ? 0.5 : 0
                let easeTotal = easeDuration + easeDuration
                let duration = distance / configuration.base.rate
                var linearDuration: Double = 0
                if duration < easeTotal {
                    easeDuration = easeDuration * (duration / easeTotal)
                } else {
                    linearDuration = duration - easeTotal
                }
                let easeEnd = easeDuration + linearDuration
                let travel = fn_1ce1471c8 ? distance : -distance
                let easeTravel = easeDuration * (travel / easeEnd) * 0.5
                let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
                if let frameRateRange = configuration.base.preferredFrameRateRange {   // 0x1ce210ca8
                    animation.preferredFrameRateRange = frameRateRange
                }
                animation.duration = duration
                var values: [NSNumber] = []   // 0x1ce073878
                values.reserveCapacity(4)
                values.append(NSNumber(value: 0.0))
                values.append(NSNumber(value: easeTravel))
                values.append(NSNumber(value: travel - easeTravel))
                values.append(NSNumber(value: travel))
                animation.values = values
                animation.keyTimes = [0, NSNumber(value: easeDuration / duration), NSNumber(value: easeEnd / duration), 1]
                animation.timingFunctions = [
                    CAMediaTimingFunction(controlPoints: 0.33333334, 0, 0.6666667, 0.33333334),
                    CAMediaTimingFunction(name: .linear),
                    CAMediaTimingFunction(controlPoints: 0.33333334, 0.6666667, 0.6666667, 1),
                ]
                animation.isRemovedOnCompletion = false
                let total = duration + configuration.base.delay   // 0x1ce210c68
                animationDuration = total   // 0x1ce147144
                let group = CAAnimationGroup()
                if let frameRateRange = configuration.base.preferredFrameRateRange {   // 0x1ce210ca8
                    group.preferredFrameRateRange = frameRateRange
                }
                group.beginTime = beginTime
                group.animations = [animation]
                group.duration = Double.maximum(configuration.animationDurationMax, total)
                group.repeatCount = .infinity
                layer.add(group, forKey: "marquee")
                fn_1ce149370(input)
            }

            // 0x1ce149370
            func fn_1ce149370(_ input: AnimationInput) {
                previousAnimationInput = input
            }
        }

        // 0x1ce149b20, 0x1ce145c68
        func makeUIView(context: Context) -> AnimatingContentView {
            BadgeConfiguration.marqueeLogger.info("[Context: \(configuration.loggingContext, privacy: .public)] Creating AnimatingContentView")
            let viewConfiguration = Self.fn_1ce1462f4(configuration, context.environment)
            let view = AnimatingContentView(configuration: viewConfiguration, animationDuration: $animationDuration)   // 0x1ce145c00, 0x1ce150788
            view.setContentHuggingPriority(UILayoutPriority(750), for: .vertical)
            view.setContentHuggingPriority(UILayoutPriority(750), for: .horizontal)
            return view
        }

        // 0x1ce149b24, 0x1ce1463b0
        func updateUIView(_ uiView: AnimatingContentView, context: Context) {
            BadgeConfiguration.marqueeLogger.info("[Context: \(configuration.loggingContext, privacy: .public)] Updating AnimatingContentView")
            let viewConfiguration = Self.fn_1ce1462f4(configuration, context.environment)
            uiView.fn_1ce1469a4(content, viewConfiguration)
        }

        // 0x1ce149b28, 0x1ce150c88, 0x1ce150ad8
        func sizeThatFits(_ proposal: ProposedViewSize, uiView: AnimatingContentView, context: Context) -> CGSize? {
            var width = proposal.width ?? 0
            if proposal.width == nil {
                width = uiView.fn_1ce146d68.width
            }
            return CGSize(width: width, height: uiView.fn_1ce146d68.height)
        }

        // 0x1ce1462f4
        static func fn_1ce1462f4(_ base: MarqueeConfiguration, _ environment: EnvironmentValues) -> AnimatingContentView.Configuration {
            AnimatingContentView.Configuration(
                base: base,
                animationDurationMax: environment.marqueeAnimationDurationMax,   // 0x1ce146db4
                layoutDirection: environment.layoutDirection,
                animationDirection: environment.marqueeAnimationDirection   // 0x1ce146df0
            )
        }
    }

    // 0x1ce249528
    struct MarqueeAnimationDurationKey: PreferenceKey {
        static let defaultValue: Double = 0   // 0x1cdee21d0

        // 0x1ce14bad0
        static func reduce(value: inout Double, nextValue: () -> Double) {
            value = Double.maximum(value, nextValue())
        }
    }

    // 0x1ce249504
    struct BadgeView: View {
        let badge: BadgeConfiguration.Display

        // 0x1ce14b5d8
        var body: some View {
            MCUI.TrailingBadgesView(badges: badge.badges, text: MCUI.TrailingBadgesView.fn_1cdfd00c0(badge.badges), accessibilityDescription: MCUI.TrailingBadgesView.fn_1cdfd18e0(badge.badges))
                .environment(\.foregroundColor, badge.foregroundColor)   // 0x1ce211348
        }
    }

    // 0x1ce23cff8
    struct TrailingBadgesView: View {
        let badges: [MCUI.NPVM.TrailingBadge]
        let text: Text
        let accessibilityDescription: String

        // 0x1cdfd00c0
        static func fn_1cdfd00c0(_ badges: [MCUI.NPVM.TrailingBadge]) -> Text {
            guard let first = badges.first else { return Text(verbatim: "") }
            var text = first.textView
            for badge in badges.dropFirst() {
                text = text + Text(verbatim: "\u{00A0}") + badge.textView   // 0x1d0177fb0
            }
            return text
        }

        // 0x1cdfd18e0
        static func fn_1cdfd18e0(_ badges: [MCUI.NPVM.TrailingBadge]) -> String {
            guard let first = badges.first else { return "" }
            var description = first.accessibilityDescription
            for badge in badges.dropFirst() {
                description.append(", ")
                description.append(badge.accessibilityDescription)
            }
            return description
        }

        // 0x1cdfd1c58
        var body: some View {
            text
                .environment(\.imageScale, .small)   // 0x1ce1f7418
                .accessibilityLabel("")
                .accessibilityValue(accessibilityDescription)
        }
    }

    protocol MarqueeMaskStyle {}

    // 0x1ce2496ac, 0x1ee6b5e30
    // 0x1ee6b5e68
    struct DefaultMarqueeMaskStyle: MarqueeMaskStyle {}

    // 0x1ce2496c8, 0x1ee6b5e50
    // 0x1ee6b5e60
    struct BackdropMarqueeMaskStyle: MarqueeMaskStyle {}

    // 0x1ce2494bc
    struct MarqueeMaskStyleKey: EnvironmentKey {
        // 0x1e790c988, 0x1ce14b548
        nonisolated(unsafe) static let global_1e790c988: any MarqueeMaskStyle = DefaultMarqueeMaskStyle()
        // 0x1ce14b568
        static var defaultValue: any MarqueeMaskStyle { global_1e790c988 }
    }

    #if MCUI_APPLE_INTERNAL
    // 0x1ce2494e0
    struct MarqueeMaskModifier: ViewModifier {
        @Environment(\.marqueeMaskStyle) var style: any MarqueeMaskStyle   // 0x1ce210b38

        // 0x1ce149e1c
        @ViewBuilder
        func body(content: Content) -> some View {
            if style is BackdropMarqueeMaskStyle {   // 0x1ce149c68
                content.modifier(MCUI.BackdropMaskModifier())   // 0x1ce151104
            } else {
                content.mask(MCUI.MaskView())   // 0x1ce1516e4
            }
        }
    }

    // 0x1ce249560
    struct BackdropMaskModifier: ViewModifier {
        // 0x1ce248d3c
        final class BackdropGroup: ObservableObject {
            let name: String

            // 0x1ce149e98
            init() {
                name = UUID().uuidString
            }
        }

        // 0x1ce249544
        struct ClipShape: Shape {
            var leadingFeathering: CGFloat
            var trailingFeathering: CGFloat

            // 0x1ce14c4b8, 0x1cdfdbab0, 0x1ce14c4e4
            var animatableData: AnimatablePair<CGFloat, CGFloat> {
                get { AnimatablePair(leadingFeathering, trailingFeathering) }   // 0x1ce141454
                set {
                    leadingFeathering = newValue.first
                    trailingFeathering = newValue.second
                }
            }

            // 0x1ce14ab2c
            func path(in rect: CGRect) -> Path {
                Path { path in fn_1ce14aa54(&path, rect) }   // 0x1ce151788
            }

            // 0x1ce14aa54
            func fn_1ce14aa54(_ path: inout Path, _ rect: CGRect) {
                path.addRect(CGRect(x: rect.minX - leadingFeathering, y: rect.minY, width: trailingFeathering + (leadingFeathering + rect.width), height: rect.height), transform: .identity)
            }
        }

        @StateObject var backdropGroup = BackdropGroup()   // 0x1ce149e98
        @Environment(\.marqueeFeathering) var feathering: [HorizontalEdge: CGFloat]   // 0x1ce210210
        @Environment(\.layoutDirection) var layoutDirection: LayoutDirection   // 0x1ce2112f8

        // 0x1ce14acac
        func body(content: Content) -> some View {
            let leading = feathering[.leading] ?? 8   // 0x1ce095de4
            let trailing = feathering[.trailing] ?? 8   // 0x1ce095de4
            return content
                .clipShape(ClipShape(leadingFeathering: leading, trailingFeathering: trailing))
                .background(alignment: .center) {
                    MCUI.BackdropLayerView(groupName: backdropGroup.name, captureOnly: true)   // 0x1d0148170
                        .padding(.leading, -leading)
                        .padding(.trailing, -trailing)
                }
                .overlay(alignment: .leading) { fn_1ce14a4bc(leading, { .black }, { .clear }, { .leading }) }
                .overlay(alignment: .trailing) { fn_1ce14a4bc(trailing, { .clear }, { .black }, { .trailing }) }
        }

        // 0x1ce14a4bc
        func fn_1ce14a4bc(_ width: CGFloat, _ startColor: () -> Color, _ endColor: () -> Color, _ edge: () -> Edge.Set) -> some View {
            let name = backdropGroup.name   // 0x1d0148170
            let colors: [Color] = layoutDirection == .leftToRight ? [startColor(), endColor()] : [endColor(), startColor()]   // 0x1d0148ab0
            return MCUI.BackdropLayerView(groupName: name, captureOnly: false)
                .frame(width: width)
                .mask(LinearGradient(gradient: Gradient(colors: colors), startPoint: .leading, endPoint: .trailing))
                .environment(\.layoutDirection, .leftToRight)   // 0x1ce2112f8
                .padding(edge(), -width)
                .accessibilityHidden(true)
        }
    }
    #endif

    // 0x1ce2496ec
    struct MaskView: View {
        @Environment(\.marqueeFeathering) var feathering: [HorizontalEdge: CGFloat]   // 0x1ce210210
        @Environment(\.layoutDirection) var layoutDirection: LayoutDirection   // 0x1ce2112f8

        // 0x1ce14b544
        var body: some View {
            let leading = feathering[.leading] ?? 8   // 0x1ce095de4
            let trailing = feathering[.trailing] ?? 8   // 0x1ce095de4
            return HStack(alignment: .center, spacing: 0) {
                fn_1ce14b024(leading, trailing)
            }
            .environment(\.layoutDirection, .leftToRight)   // 0x1ce2112f8
            .padding(.leading, -leading)
            .padding(.trailing, -trailing)
        }

        // 0x1ce14b024
        @ViewBuilder
        func fn_1ce14b024(_ leading: CGFloat, _ trailing: CGFloat) -> some View {
            let isLeftToRight = layoutDirection == .leftToRight   // 0x1d0148ab0
            LinearGradient(gradient: Gradient(colors: [.clear, .black]), startPoint: .leading, endPoint: .trailing)
                .frame(width: isLeftToRight ? leading : trailing)
            Color.black
            LinearGradient(gradient: Gradient(colors: [.black, .clear]), startPoint: .leading, endPoint: .trailing)
                .frame(width: isLeftToRight ? trailing : leading)
        }
    }
}

extension EnvironmentValues {
    // 0x1cdf18790
    var marqueeMaskStyle: any MCUI.MarqueeMaskStyle {
        get { self[MCUI.MarqueeMaskStyleKey.self] }
        set { self[MCUI.MarqueeMaskStyleKey.self] = newValue }   // 0x1ce1f0638
    }
}

