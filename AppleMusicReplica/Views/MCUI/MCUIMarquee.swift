import SwiftUI
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate
#endif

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

        // 0x1ce143670
        var body: some View {
            fn_1ce143670(self)
        }
    }

    #if MCUI_APPLE_INTERNAL
    // 0x1ce24d6f4
    struct ShownWhenAppeared<Content: View, Placeholder: View>: View {
        let content: Content
        let placeholder: Placeholder
        #if MCUI_APPLE_INTERNAL
        @LazyState var isPresented: Bool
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
    let content = MCUI.MarqueeingContent(content: marquee.content, configuration: marquee.configuration, animationDuration: marquee.$animationDuration)   // 0x1ce15054c, 0x1ce141b58, 0x1ce142f4c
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
// 0x1ce143670
@MainActor func fn_1ce143670<C: View, B: View>(_ view: MCUI.ContentWithBadge<C, B>) -> some View {
    HStack(alignment: .center, spacing: nil) {
        switch view.badge {   // 0x1ce001db4
        case let badge?:
            unread_1ce143670Badged(view, badge)   // UNREAD 0x1ce143670
        case nil:
            unread_1ce143670Unbadged(view)   // UNREAD 0x1ce143670
        }
    }
}
@MainActor func unread_1ce143670Badged<C: View, B: View>(_ view: MCUI.ContentWithBadge<C, B>, _ badge: MCUI.BadgeConfiguration) -> some View { fatalError("UNREAD 0x1ce143670") }
func unread_1ce143670Unbadged<C: View, B: View>(_ view: MCUI.ContentWithBadge<C, B>) -> some View { fatalError("UNREAD 0x1ce143670") }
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
    struct AnimatingContent<Content: View>: View {
        let content: Content
        let configuration: MarqueeConfiguration
        @Binding var animationDuration: Double

        // 0x1ce149c28
        var body: some View {
            unread_1ce149c28(self)   // UNREAD 0x1ce149c28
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
            unread_1ce14b5d8(self)   // UNREAD 0x1ce14b5d8
        }
    }

    protocol MarqueeMaskStyle {}

    // 0x1ce2496ac, 0x1ee6b5e30
    // UNREAD 0x1ee6b5e68
    struct DefaultMarqueeMaskStyle: MarqueeMaskStyle {}

    // 0x1ce2496c8, 0x1ee6b5e50
    // UNREAD 0x1ee6b5e60
    struct BackdropMarqueeMaskStyle: MarqueeMaskStyle {}

    // 0x1ce2494bc
    struct MarqueeMaskStyleKey: EnvironmentKey {
        static var defaultValue: any MarqueeMaskStyle { unread_1ce14b568() }   // UNREAD 0x1ce14b568
    }

    // 0x1ce2494e0
    struct MarqueeMaskModifier: ViewModifier {
        @Environment(\.marqueeMaskStyle) var style: any MarqueeMaskStyle   // 0x1ce210b38

        // 0x1ce149e1c
        func body(content: Content) -> some View {
            unread_1ce149e1c(self, content)   // UNREAD 0x1ce149e1c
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

@MainActor func unread_1ce149c28<C: View>(_ view: MCUI.AnimatingContent<C>) -> some View { fatalError("UNREAD 0x1ce149c28") }
func unread_1ce14b5d8(_ view: MCUI.BadgeView) -> some View { fatalError("UNREAD 0x1ce14b5d8") }
func unread_1ce14b568() -> any MCUI.MarqueeMaskStyle { fatalError("UNREAD 0x1ce14b568") }
@MainActor func unread_1ce149e1c<V>(_ modifier: MCUI.MarqueeMaskModifier, _ content: V) -> some View { fatalError("UNREAD 0x1ce149e1c") }
