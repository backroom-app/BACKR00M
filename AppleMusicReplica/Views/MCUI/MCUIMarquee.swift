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
            .padding(.leading, unread_1ce143ec8Leading(self))   // UNREAD 0x1ce143ec8
            .padding(.trailing, unread_1ce143ec8Trailing(self))   // UNREAD 0x1ce143ec8
        }
    }

    // 0x1ce249314
    struct ContentWithBadge<Content: View, Badge: View>: View {
        let content: Content

        var body: some View {
            HStack(alignment: .center, spacing: nil) {
                switch unread_1ce143670Badge(self) {   // UNREAD 0x1ce143670
                case let badge?:
                    unread_1ce143670Badged(self, badge)   // UNREAD 0x1ce143670
                case nil:
                    unread_1ce143670Unbadged(self)   // UNREAD 0x1ce143670
                }
            }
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
                .padding(.trailing, unread_1ce1420c0TrailingLength(self))   // UNREAD 0x1ce1420c0
                .onAppear { unread_1ce1420c0LogRegular(self) }   // UNREAD 0x1ce1420c0
            if unread_1ce1420c0ShowsAppear(self) {   // UNREAD 0x1ce1420c0
                unread_1ce1420c0Marquee(self)   // UNREAD 0x1ce1420c0
            }
        }
    }
}

func unread_1ce1420c0Regular<C: View>(_ marquee: MCUI.Marquee<C>) -> some View { fatalError("UNREAD 0x1ce1420c0") }
func unread_1ce1420c0TrailingLength<C: View>(_ marquee: MCUI.Marquee<C>) -> CGFloat { fatalError("UNREAD 0x1ce1420c0") }
func unread_1ce1420c0LogRegular<C: View>(_ marquee: MCUI.Marquee<C>) { fatalError("UNREAD 0x1ce1420c0") }
func unread_1ce1420c0ShowsAppear<C: View>(_ marquee: MCUI.Marquee<C>) -> Bool { fatalError("UNREAD 0x1ce1420c0") }
func unread_1ce1420c0Marquee<C: View>(_ marquee: MCUI.Marquee<C>) -> some View { fatalError("UNREAD 0x1ce1420c0") }
func unread_1ce143ec8Content<C: View>(_ view: MCUI.MarqueeingContent<C>) -> some View { fatalError("UNREAD 0x1ce143ec8") }
func unread_1ce143ec8Leading<C: View>(_ view: MCUI.MarqueeingContent<C>) -> CGFloat? { fatalError("UNREAD 0x1ce143ec8") }
func unread_1ce143ec8Trailing<C: View>(_ view: MCUI.MarqueeingContent<C>) -> CGFloat? { fatalError("UNREAD 0x1ce143ec8") }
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
