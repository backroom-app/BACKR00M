import SwiftUI

#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce248d78
    enum MarqueeAnimationDirection {
        case left
        case right
        case automatic
    }

    // 0x1ce23db5c
    struct MCUINamespace<Base: View> {
        let namespaced: Base
    }
}

extension View {
    var mcui: MCUI.MCUINamespace<Self> { fatalError("UNREAD") }
}

extension MCUI.MCUINamespace where Base: View {
    // 0x1ce141264
    func marqueeAnimationDirection(_ direction: MCUI.MarqueeAnimationDirection) -> some View {
        fatalError("UNREAD 0x1ce141264")
    }
}

extension String {
    // 0x1d005a1b0
    var isNaturallyRTL: Bool { fatalError("UNREAD 0x1d005a1b0") }
}

extension MCUI.MetadataInteractionModifier: ViewModifier {
    func body(content: Content) -> some View {
        switch transform {
        case .none:
            return content
        case .button:
            fatalError("UNREAD 0x1cdf554e4")
        }
    }
}

// 0x1cdf79e04
func unread_1cdf79e04(_ id: MCUI.NowPlayingLookupID) -> some View {
    fatalError("UNREAD 0x1cdf79e04")
}
#endif
