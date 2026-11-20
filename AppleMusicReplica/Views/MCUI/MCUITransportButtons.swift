import SwiftUI

#if MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce240970
    struct SymbolTransportButton: View {
        let symbol: String
        let action: () -> Void
        // UNREAD 0x1cdec32fc
        var body: some View {
            fatalError("UNREAD 0x1cdec32fc")
        }
    }

    // 0x1ce240940
    struct AnimatedTransportButton: View {
        let packageName: String
        let isAnimating: Bool
        let action: () -> Void
        @Environment(\.font) var font
        // UNREAD 0x1ce039978
        var body: some View {
            fatalError("UNREAD 0x1ce039978")
        }
    }
}
#endif
