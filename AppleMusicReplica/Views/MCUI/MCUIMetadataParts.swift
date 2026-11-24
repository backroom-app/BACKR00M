import SwiftUI
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate
#endif

extension MCUI {
    // 0x1ce23db5c
    struct MCUINamespace<A> {
        var namespaced: A
    }

    // 0x1ce248d78
    enum MarqueeAnimationDirection {
        case left
        case right
        case automatic
    }

    // 0x1ce249474
    struct __Key_marqueeAnimationDirection: EnvironmentKey {
        static let defaultValue: MarqueeAnimationDirection = .automatic   // 0x1cdeef348
    }

    // 0x1ce249400
    struct MarqueeFeatheringModifier: ViewModifier {
        @Environment(\.marqueeFeathering) var currentFeathering   // 0x1ce210210
        let isInstalled: Bool
        let edge: HorizontalEdge
        let value: CGFloat?

        // 0x1ce14c004
        func body(content: Content) -> some View {
            fn_1ce14be68(content, \.marqueeFeathering, isInstalled, edge, value)
        }
    }
}

#if MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce2493d0
    struct CoordinatedMarquees: ViewModifier {
        var __maxDuration: LazyState<Double>

        // 0x1ce14bc54
        func body(content: Content) -> some View {
            let maxDuration: Double = __maxDuration.wrappedValue   // 0x1ce14be00
            // 0x1ce150c90
            // 0x1ce14bd78
            _ = unread_1ce14bc54_box()
            let out = unread_1ce14bc54_out()                       // 0x1ce14be1c
            // 0x1cdee8fe4
            return out
        }
    }
}
#endif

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

extension MCUI {
    // 0x1ce246cbc
    struct NowPlayingHorizontalPaddingKey: EnvironmentKey {
        static var defaultValue: CGFloat { 0 }   // 0x1cdee21d4
    }
}

extension EnvironmentValues {
    // 0x1cdee8c24, 0x1cdee1758
    var mcui: MCUI.MCUINamespace<EnvironmentValues> {
        get { MCUI.MCUINamespace(namespaced: self) }
        set { self = newValue.namespaced }
    }
}

extension MCUI.MCUINamespace where A == EnvironmentValues {
    // 0x1ce114488, 0x1ce114558
    var nowPlayingHorizontalPadding: CGFloat {
        get { namespaced[MCUI.NowPlayingHorizontalPaddingKey.self] }
        set { namespaced[MCUI.NowPlayingHorizontalPaddingKey.self] = newValue }
    }
}

extension MCUI.MCUINamespace where A: View {
#if MCUI_APPLE_INTERNAL
    // 0x1ce1412d4
    func coordinatedMarquees() -> some View {
        namespaced.modifier(MCUI.CoordinatedMarquees(__maxDuration: LazyState(wrappedValue: 0)))   // 0x1cdee21d0
    }
#endif

    // 0x1ce141264
    func marqueeAnimationDirection(_ direction: MCUI.MarqueeAnimationDirection) -> some View {
        namespaced.environment(\.marqueeAnimationDirection, direction)
    }

    // 0x1cdee71c4
    func marqueeFeathering(_ edge: HorizontalEdge, _ width: CGFloat?) -> some View {
        namespaced.modifier(MCUI.MarqueeFeatheringModifier(isInstalled: false, edge: edge, value: width))
    }
}

extension String {
    // 0x1cdf78560
    var isNaturallyRTL: Bool {
        ((self as NSString).value(forKey: "isNaturallyRTL") as? Bool) ?? false
    }
}

#if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce23939c
    struct ButtonModifier<A: NowPlayingController>: ViewModifier {
        // 0x1ce23926c
        final class FrameContainer {
            var frame: CGRect? = nil   // 0x1cdf56c0c
        }

        let source: NPVM.MetadataButtonAction.Source?
        var _frameContainer: LazyState2<FrameContainer>
        @RootController<A> var controller

        // 0x1cdf554e4
        init(source: NPVM.MetadataButtonAction.Source?) {
            self.source = source
            self._frameContainer = LazyState2(wrappedValue: FrameContainer())   // 0x1cdf5559c
            self._controller = RootController<A>()                              // 0x1cdebdf88
        }

        // 0x1cdf55fec
        func body(content: Content) -> some View {
            // 0x1cdf55674
            Button(action: { fn_1cdf56ae0(self) }) {
                // 0x1cdf56b64
                content
            }
            .buttonStyle(PlainButtonStyle())
            // 0x1ce0ede38, 0x1cdf55e3c
            .onGeometryChange(for: CGRect.self, of: { proxy in proxy.frame(in: .global) }, action: { value in
                // 0x1cdf56b70, 0x1cdf55f48
                _frameContainer.wrappedValue.frame = value
            })
        }

        // 0x1cdf56ae0
        func fn_1cdf56ae0(_ modifier: Self) {
            modifier.fn_1cdf55c64()
        }

        // 0x1cdf55c64
        func fn_1cdf55c64() {
            controller.performMetadataButtonAction(NPVM.MetadataButtonAction(source: source, sourceFrameInWindow: _frameContainer.wrappedValue.frame)) // 0x1cdf55cbc, 0x1cdf55cf4, 0x1cdf55d3c
            controller.metadataButtonAction() // 0x1cdf55d58, 0x1cdf55d78
        }
    }
}

// 0x1cdf5563c
extension MCUI.MetadataInteractionModifier: ViewModifier where A: MCUI.NowPlayingController {
    @ViewBuilder
    func body(content: Content) -> some View {
        switch transform {
        case .none:
            content   // 0x1cdf553bc
        case .button(let source):
            content.modifier(MCUI.ButtonModifier<A>(source: source))   // 0x1cdf554e4
        }
    }
}
#endif

// 0x1ce14be68
@MainActor func fn_1ce14be68<V: View>(_ content: V, _ keyPath: KeyPath<EnvironmentValues, [HorizontalEdge: CGFloat]>, _ isInstalled: Bool, _ edge: HorizontalEdge, _ value: CGFloat?) -> some View {
    var feathering = MCUI.fn_1ce001fa8(keyPath, isInstalled)
    if let value {
        // 0x1ce14defc
        // 0x1ce14cf00
        feathering.merge(Dictionary(uniqueKeysWithValues: [(edge, value)])) { $1 }
    } else {
        feathering = fn_1ce14c530(feathering, keyPath, isInstalled, edge, value)
    }
    return content.environment(\.marqueeFeathering, feathering)
}

// 0x1ce14c530
func fn_1ce14c530(_ feathering: [HorizontalEdge: CGFloat], _ keyPath: KeyPath<EnvironmentValues, [HorizontalEdge: CGFloat]>, _ isInstalled: Bool, _ edge: HorizontalEdge, _ value: CGFloat?) -> [HorizontalEdge: CGFloat] {
    feathering.filter { $0.key != edge }
}

// UNREAD 0x1ce14bc54
func unread_1ce14bc54_box() -> Any { fatalError("UNREAD 0x1ce14bc54") }

// UNREAD 0x1ce14bc54
@MainActor func unread_1ce14bc54_out() -> some View { fatalError("UNREAD 0x1ce14bc54") }

