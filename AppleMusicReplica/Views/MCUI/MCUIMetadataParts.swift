import SwiftUI

extension MCUI {
    // 0x1ce23db5c
    struct MCUINamespace<A: View> {
        let namespaced: A
    }

    // 0x1ce248d78
    enum MarqueeAnimationDirection {
        case left
        case right
        case automatic
    }

    // 0x1ce210238
    struct __Key_marqueeAnimationDirection: EnvironmentKey {
        static var defaultValue: MarqueeAnimationDirection { unread_1ce210238() }   // UNREAD 0x1ce210238
    }
}

extension EnvironmentValues {
    var marqueeAnimationDirection: MCUI.MarqueeAnimationDirection {
        get { self[MCUI.__Key_marqueeAnimationDirection.self] }
        set { self[MCUI.__Key_marqueeAnimationDirection.self] = newValue }
    }
}

extension View {
    // 0x1cdead5d8
    var mcui: MCUI.MCUINamespace<Self> { MCUI.MCUINamespace(namespaced: self) }
}

extension MCUI.MCUINamespace where A: View {
    // 0x1ce1412d4
    func coordinatedMarquees() -> some View {
        unread_1ce1412d4(namespaced)   // UNREAD 0x1ce1412d4
    }

    // 0x1ce141264
    func marqueeAnimationDirection(_ direction: MCUI.MarqueeAnimationDirection) -> some View {
        namespaced.environment(\.marqueeAnimationDirection, direction)
    }

    // 0x1cdee71c4
    func marqueeFeathering(_ edge: HorizontalEdge, _ width: CGFloat?) -> some View {
        unread_1cdee71c4(namespaced, edge, width)   // UNREAD 0x1cdee71c4
    }
}

extension String {
    // 0x1cdf78560
    var isNaturallyRTL: Bool {
        ((self as NSString).value(forKey: "isNaturallyRTL") as? Bool) ?? false
    }
}

#if MCUI_NEEDS_MCUI
// 0x1ce141d4c
extension MCUI.Marquee: View where Content: View {
    var body: some View {
        unread_1ce141d4c(content)   // UNREAD 0x1ce141d4c
    }
}

// 0x1cdf5563c
extension MCUI.MetadataInteractionModifier: ViewModifier where A: MCUI.NowPlayingController {
    func body(content: Content) -> some View {
        switch transform {
        case .none:
            return content   // 0x1cdf553bc
        case .button:
            return unread_1cdf554e4(content)   // UNREAD 0x1cdf554e4
        }
    }
}
#endif

func unread_1ce210238() -> MCUI.MarqueeAnimationDirection { fatalError("UNREAD 0x1ce210238") }

func unread_1ce1412d4<V: View>(_ view: V) -> V { fatalError("UNREAD 0x1ce1412d4") }

func unread_1cdee71c4<V: View>(_ view: V, _ edge: HorizontalEdge, _ width: CGFloat?) -> V { fatalError("UNREAD 0x1cdee71c4") }

func unread_1ce141d4c<V: View>(_ content: V) -> V { fatalError("UNREAD 0x1ce141d4c") }

func unread_1cdf554e4<V: View>(_ content: V) -> V { fatalError("UNREAD 0x1cdf554e4") }
