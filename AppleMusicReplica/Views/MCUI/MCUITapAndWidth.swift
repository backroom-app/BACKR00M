import SwiftUI
import Observation
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate
#endif

extension MCUI {
    // 0x1ce24aad4
    @Observable final class TapExcludedGeometries {
        var leadingAccessories: CGRect?
        var trailingAccessories: CGRect?
    }
}

#if MCUI_NEEDS_NPVM
extension MCUI.TapExcludedGeometries: MCUI.PointContainable {}
#endif

#if MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce249810
    struct ApplyingWidthConstraints: ViewModifier {
        @Environment(\.layout) var layout: DeviceMetricsLayout?   // 0x1ce1f9a40
        @Environment(NPVM.WindowProperties.self) var windowProperties
        var __regularConstraint: LazyState<NowPlayingMiniPlayerAccessoryLayoutWidthConstraint.Value> = LazyState(wrappedValue: NowPlayingMiniPlayerWidthConstraintKey.defaultValue.value)   // 0x1cdeef348

        // 0x1cdecf388
        func body(content: Content) -> some View {
            fn_1cdebf4ec(content)
        }

        // 0x1cdebf4ec
        func fn_1cdebf4ec(_ content: Content) -> some View {
            let widthConstraint: NowPlayingMiniPlayerAccessoryLayoutWidthConstraint.Value   // 0x1cdeb2e54
            switch layout {
            case .compact?, .compactLandscape?:
                widthConstraint = windowProperties.miniPlayerPosition == .inline ? .medium : .unconstrained   // 0x1cdebf658, 0x1cdebf664
            default:
                widthConstraint = __regularConstraint.wrappedValue   // 0x1cdebf694
            }
            return content
                .environment(\.nowPlayingMiniPlayerWidthConstraint, NowPlayingMiniPlayerAccessoryLayoutWidthConstraint(value: widthConstraint))   // 0x1cdebf6a4, 0x1cdebf708
                .onGeometryChange(for: NowPlayingMiniPlayerAccessoryLayoutWidthConstraint.Value.self, of: { proxy in
                    // 0x1cdeef3ec
                    MCUI.widthConstraint(width: proxy.size.width)
                }, action: { newValue in
                    // 0x1ce1530d4
                    fn_1ce1522b8(newValue)
                })   // 0x1cdebf74c..0x1cdebf778
                .onChange(of: widthConstraint, initial: true) {
                    // 0x1ce153144
                    fn_1ce152320(widthConstraint)
                }   // 0x1cdebf804
        }

        // 0x1ce1522b8
        func fn_1ce1522b8(_ newValue: NowPlayingMiniPlayerAccessoryLayoutWidthConstraint.Value) {
            __regularConstraint.wrappedValue = newValue
        }

        // 0x1ce152320
        func fn_1ce152320(_ widthConstraint: NowPlayingMiniPlayerAccessoryLayoutWidthConstraint.Value) {
            MCUI.nowPlayingLogger.log("Mini player width constraint changed to \(String(describing: widthConstraint), privacy: .public) (layout=\(String(describing: layout), privacy: .public), regularConstraint=\(String(describing: __regularConstraint.wrappedValue), privacy: .public), miniPlayerPosition=\(String(describing: windowProperties.miniPlayerPosition), privacy: .public))")   // 0x1ce152800
        }
    }
}
#endif

extension MCUI {
    // 0x1ce24c11c
    fileprivate struct NowPlayingMiniPlayerRegionHoverStateKey: EnvironmentKey {
        static let defaultValue = false   // 0x1cdeef2a8
    }
}

extension EnvironmentValues {
    // 0x1ce1f9d18
    var nowPlayingMiniPlayerRegionHoverState: Bool {
        get { self[MCUI.NowPlayingMiniPlayerRegionHoverStateKey.self] }   // 0x1cdf01300, 0x1cdec48ac, 0x1d0149500
        set { self[MCUI.NowPlayingMiniPlayerRegionHoverStateKey.self] = newValue }   // 0x1cdf01304, 0x1cdee8c84
    }
}
