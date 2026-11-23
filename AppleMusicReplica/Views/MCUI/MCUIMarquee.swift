import SwiftUI

extension MCUI {
    // 0x1ce2492ac
    struct MarqueeingContent<Content: View>: View {
        let content: Content
        let configuration: MarqueeConfiguration

        // 0x1ce143ec8
        var body: some View {
            HStack(alignment: .center, spacing: 0) {
                unread_1ce143ec8Content(self)   // UNREAD 0x1ce143ec8
            }
            .accessibilityElement(children: .combine)
            .padding(.leading, fn_1ce143ec8Leading(self))   // 0x1ce143ec8
            .padding(.trailing, fn_1ce143ec8Trailing(self))   // 0x1ce143ec8
        }
    }

    // 0x1ce249314
    struct ContentWithBadge<Content: View, Badge: View>: View {
        let content: Content

        // 0x1ce143670
        var body: some View {
            fn_1ce143670(self)
        }
    }

    // 0x1ce24d6f4
    struct ShownWhenAppeared<Content: View, Placeholder: View>: View {
        let content: Content
        let placeholder: Placeholder

        var body: some View {
            fn_1ce1de0a4(self)   // 0x1ce1de0a4
        }
    }
}

extension MCUI.Marquee: View where Content: View {
    // 0x1ce141d4c
    var body: some View {
        ViewThatFits(in: .horizontal) {
            unread_1ce1420c0Regular(self)   // UNREAD 0x1ce1420c0
                .padding(.trailing, fn_1ce1420c0TrailingLength(self))   // 0x1ce1420c0
                .onAppear { unread_1ce1420c0LogRegular(self) }   // UNREAD 0x1ce1420c0
            if fn_1ce1420c0ShowsAppear(self) {   // 0x1ce1420c0
                unread_1ce1420c0Marquee(self)   // UNREAD 0x1ce1420c0
            }
        }
    }
}

func unread_1ce1420c0Regular<C: View>(_ marquee: MCUI.Marquee<C>) -> some View { fatalError("UNREAD 0x1ce1420c0") }
// 0x1ce1420c0
func fn_1ce1420c0TrailingLength<C: View>(_ marquee: MCUI.Marquee<C>) -> CGFloat {
    guard unread_1ce1420c0Gate1(marquee) else { return 0 }
    if unread_1ce1420c0Gate2(marquee) { return 0 }
    if unread_1ce1420c0Gate3(marquee) { return 0 }
    return -(unread_1ce1420c0TrailingLookup(marquee) ?? 8)
}
// UNREAD 0x1ce1420c0
func unread_1ce1420c0Gate1<C: View>(_ marquee: MCUI.Marquee<C>) -> Bool { fatalError("UNREAD 0x1ce1420c0") }
// UNREAD 0x1ce1420c0
func unread_1ce1420c0Gate2<C: View>(_ marquee: MCUI.Marquee<C>) -> Bool { fatalError("UNREAD 0x1ce1420c0") }
// UNREAD 0x1ce1420c0
func unread_1ce1420c0Gate3<C: View>(_ marquee: MCUI.Marquee<C>) -> Bool { fatalError("UNREAD 0x1ce1420c0") }
// UNREAD 0x1ce1420c0
func unread_1ce1420c0TrailingLookup<C: View>(_ marquee: MCUI.Marquee<C>) -> CGFloat? { fatalError("UNREAD 0x1ce1420c0") }
func unread_1ce1420c0LogRegular<C: View>(_ marquee: MCUI.Marquee<C>) { fatalError("UNREAD 0x1ce1420c0") }
// 0x1ce1420c0
func fn_1ce1420c0ShowsAppear<C: View>(_ marquee: MCUI.Marquee<C>) -> Bool { marquee.isActive }
func unread_1ce1420c0Marquee<C: View>(_ marquee: MCUI.Marquee<C>) -> some View { fatalError("UNREAD 0x1ce1420c0") }
func unread_1ce143ec8Content<C: View>(_ view: MCUI.MarqueeingContent<C>) -> some View { fatalError("UNREAD 0x1ce143ec8") }
// 0x1ce143ec8
func fn_1ce143ec8Leading<C: View>(_ view: MCUI.MarqueeingContent<C>) -> CGFloat {
    guard MCUI.fn_1ce140f20(.leading, fn_1ce143ec8Edges(view)) else { return 0 }
    return fn_1ce143ec8Length(view, .leading)
}
// 0x1ce143ec8
func fn_1ce143ec8Trailing<C: View>(_ view: MCUI.MarqueeingContent<C>) -> CGFloat {
    guard MCUI.fn_1ce140f20(.trailing, fn_1ce143ec8Edges(view)) else { return 0 }
    if let flag = unread_1ce143ec8TrailingFlag(view), !flag { return 0 }
    return fn_1ce143ec8Length(view, .trailing)
}
// 0x1ce143ec8
func fn_1ce143ec8Edges<C: View>(_ view: MCUI.MarqueeingContent<C>) -> Set<HorizontalEdge> {
    let field = unread_1ce143ec8EdgeField(view)
    return MCUI.fn_1ce001be8(field.0, field.1)
}
// 0x1ce143ec8
func fn_1ce143ec8Length<C: View>(_ view: MCUI.MarqueeingContent<C>, _ edge: HorizontalEdge) -> CGFloat {
    let field = unread_1ce143ec8LengthField(view)
    let lengths = MCUI.fn_1ce001fa8(field.0, field.1)
    return lengths[edge] ?? 8
}
func unread_1ce143ec8EdgeField<C: View>(_ view: MCUI.MarqueeingContent<C>) -> (KeyPath<EnvironmentValues, Set<HorizontalEdge>>, Bool) { fatalError("UNREAD 0x1ce143ec8") }
func unread_1ce143ec8LengthField<C: View>(_ view: MCUI.MarqueeingContent<C>) -> (KeyPath<EnvironmentValues, [HorizontalEdge: CGFloat]>, Bool) { fatalError("UNREAD 0x1ce143ec8") }
func unread_1ce143ec8TrailingFlag<C: View>(_ view: MCUI.MarqueeingContent<C>) -> Bool? { fatalError("UNREAD 0x1ce143ec8") }
// 0x1ce143670
func fn_1ce143670<C: View, B: View>(_ view: MCUI.ContentWithBadge<C, B>) -> some View {
    HStack(alignment: .center, spacing: nil) {
        switch unread_1ce143670Badge(view) {   // UNREAD 0x1ce143670
        case let badge?:
            unread_1ce143670Badged(view, badge)   // UNREAD 0x1ce143670
        case nil:
            unread_1ce143670Unbadged(view)   // UNREAD 0x1ce143670
        }
    }
}
func unread_1ce143670Badge<C: View, B: View>(_ view: MCUI.ContentWithBadge<C, B>) -> MCUI.BadgeConfiguration? { fatalError("UNREAD 0x1ce143670") }
func unread_1ce143670Badged<C: View, B: View>(_ view: MCUI.ContentWithBadge<C, B>, _ badge: MCUI.BadgeConfiguration) -> some View { fatalError("UNREAD 0x1ce143670") }
func unread_1ce143670Unbadged<C: View, B: View>(_ view: MCUI.ContentWithBadge<C, B>) -> some View { fatalError("UNREAD 0x1ce143670") }
// 0x1ce1de0a4
func fn_1ce1de0a4<C: View, P: View>(_ view: MCUI.ShownWhenAppeared<C, P>) -> some View {
    ZStack(alignment: .center) {
        unread_1ce1de6ec(view)   // UNREAD 0x1ce1de6ec
    }
    .onAppear { fn_1ce1de6fc(view) }   // 0x1ce1de6fc
    .onDisappear { fn_1ce1de704(view) }   // 0x1ce1de704
}
func unread_1ce1de6ec<C: View, P: View>(_ view: MCUI.ShownWhenAppeared<C, P>) -> some View { fatalError("UNREAD 0x1ce1de6ec") }
// 0x1ce1de6fc
func fn_1ce1de6fc<C: View, P: View>(_ view: MCUI.ShownWhenAppeared<C, P>) { unread_1ce1de70c(true, view) }
// UNREAD 0x1ce1de70c
func unread_1ce1de70c<C: View, P: View>(_ appeared: Bool, _ view: MCUI.ShownWhenAppeared<C, P>) { fatalError("UNREAD 0x1ce1de70c") }
// 0x1ce1de704
func fn_1ce1de704<C: View, P: View>(_ view: MCUI.ShownWhenAppeared<C, P>) { unread_1ce1de70c(false, view) }
