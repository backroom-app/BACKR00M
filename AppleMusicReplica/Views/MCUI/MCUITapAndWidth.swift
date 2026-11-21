import SwiftUI
import Observation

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

extension MCUI {
    // 0x1ce249810
    struct ApplyingWidthConstraints: ViewModifier {
        func body(content: Content) -> some View {
            fn_1cdecf388(content)
        }
    }
}

// 0x1cdecf388
func fn_1cdecf388<V: View>(_ content: V) -> AnyView {
    return unread_0x1cdebf4ec(content) // 0x1cdecf388
}

// UNREAD 0x1cdebf4ec
func unread_0x1cdebf4ec<V: View>(_ content: V) -> AnyView {
    fatalError("UNREAD 0x1cdebf4ec")
}

extension EnvironmentValues {
    // UNREAD 0x1ce1f9d18
    var UNREAD_0x1ce1f9d18: Bool {
        get { fatalError("UNREAD 0x1ce1f9d18") }
        set { fatalError("UNREAD 0x1ce1f9d18") }
    }
}

// UNREAD 0x1cdebf304
func unread_0x1cdebf304() -> Bool {
    fatalError("UNREAD 0x1cdebf304")
}
