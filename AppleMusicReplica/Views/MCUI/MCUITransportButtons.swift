import SwiftUI

#if MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce240970
    struct SymbolTransportButton: View {
        let symbol: String
        let action: () -> Void
        // 0x1cdec32fc
        var body: some View {
            Button(action: action) {   // 0x1ce03c670
                unread_1cdedfb10(Image(systemName: symbol))   // 0x1cdec7234, 0x1cdee8938, 0x1cdedfb10
            }
            .contentShape(Rectangle())                                            // 0x1cdee8fe4
        }
    }

    // 0x1ce240940
    struct AnimatedTransportButton: View {
        let packageName: String
        let isAnimating: Bool
        let action: () -> Void
        @Environment(\.font) var font
        // 0x1ce039978
        var body: some View {
            Button(action: { unread_1ce03c7b0() }) {   // 0x1ce03c81c, 0x1cded8714
                unread_1ce039978_label(self)
            }
        }
    }
}
#endif

#if MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension MCUI {
    // UNREAD 0x1cdedfb10
    static func unread_1cdedfb10(_ image: Image) -> some View {
        fatalError("UNREAD 0x1cdedfb10")
    }
    // UNREAD 0x1ce03c7b0
    static func unread_1ce03c7b0() {
        fatalError("UNREAD 0x1ce03c7b0")
    }
    // UNREAD 0x1ce039978
    static func unread_1ce039978_label(_ view: AnimatedTransportButton) -> some View {
        fatalError("UNREAD 0x1ce039978")
    }
}
#endif
