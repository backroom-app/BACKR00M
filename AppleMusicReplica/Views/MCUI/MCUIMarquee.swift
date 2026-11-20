import SwiftUI

extension MCUI {
    // 0x1ce2492ac
    struct MarqueeingContent<Content: View>: View {
        let content: Content
        let configuration: MarqueeConfiguration

        var body: some View {
            unread_1ce143ec8(self)   // UNREAD 0x1ce143ec8
        }
    }

    // 0x1ce249314
    struct ContentWithBadge<Content: View, Badge: View>: View {
        let content: Content

        var body: some View {
            HStack(alignment: .center, spacing: nil) {
                unread_1ce143670(self)   // UNREAD 0x1ce143670
            }
        }
    }

    // 0x1ce24d6f4
    struct ShownWhenAppeared<Content: View, Placeholder: View>: View {
        let content: Content
        let placeholder: Placeholder

        var body: some View {
            unread_1ce1de0a4(self)   // UNREAD 0x1ce1de0a4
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
func unread_1ce143ec8<C: View>(_ view: MCUI.MarqueeingContent<C>) -> some View { fatalError("UNREAD 0x1ce143ec8") }
func unread_1ce143670<C: View, B: View>(_ view: MCUI.ContentWithBadge<C, B>) -> some View { fatalError("UNREAD 0x1ce143670") }
func unread_1ce1de0a4<C: View, P: View>(_ view: MCUI.ShownWhenAppeared<C, P>) -> some View { fatalError("UNREAD 0x1ce1de0a4") }
