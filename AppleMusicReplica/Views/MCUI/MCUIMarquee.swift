import SwiftUI

extension MCUI {
    // 0x1ce2492ac
    struct MarqueeingContent<Content: View>: View {
        let content: Content
        let configuration: MarqueeConfiguration

        var body: some View {
            unreadMarqueeingContentBody(self)
        }
    }

    // 0x1ce249314
    struct ContentWithBadge<Content: View, Badge: View>: View {
        let content: Content

        var body: some View {
            unreadContentWithBadgeBody(self)
        }
    }

    // 0x1ce24d6f4
    struct ShownWhenAppeared<Content: View, Placeholder: View>: View {
        let content: Content
        let placeholder: Placeholder

        var body: some View {
            unreadShownWhenAppearedBody(self)
        }
    }
}

extension MCUI.Marquee: View where Content: View {
    // 0x1ce141d4c
    var body: some View {
        ViewThatFits(in: .horizontal) {
            unread_1ce14e750(self)   // UNREAD 0x1ce14e750
        }
    }
}

func unread_1ce14e750<C: View>(_ marquee: MCUI.Marquee<C>) -> some View { fatalError("UNREAD 0x1ce14e750") }
func unreadMarqueeingContentBody<C: View>(_ view: MCUI.MarqueeingContent<C>) -> some View { fatalError("UNREAD MarqueeingContent.body") }
func unreadContentWithBadgeBody<C: View, B: View>(_ view: MCUI.ContentWithBadge<C, B>) -> some View { fatalError("UNREAD ContentWithBadge.body") }
func unreadShownWhenAppearedBody<C: View, P: View>(_ view: MCUI.ShownWhenAppeared<C, P>) -> some View { fatalError("UNREAD ShownWhenAppeared.body") }
