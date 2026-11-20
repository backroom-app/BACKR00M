import SwiftUI

#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1cdee8944
    // 0x1ce13d210
    struct MiniPlayerAccessoryItem<A: NowPlayingController, AccessoryModifier: ViewModifier>: View {
        let id: NowPlayingMiniPlayerAccessoryID
        let accessory: MiniPlayerAccessoryView<A, AccessoryModifier>

        // 0x1cdee2dac
        func fn_1cdee2dac() -> CGFloat? {
            if case .standard(let name) = id.value, name == "LiveBadge" {
                return nil
            }
            return accessory.defaultItemSize
        }

        // 0x1cdee2d84
        func fn_1cdee2d84<Content>(_ content: () -> Content) -> Content {
            content()
        }

        // 0x1ce13bf00
        func fn_1ce13bf00() -> some View {
            // UNREAD 0x1ce13bf00
            Group {
                EmptyView()
            }
        }

        // 0x1ce13bb84
        var fn_1ce13bb84: Bool {
            // UNREAD 0x1ce13bb84
            let tag = withUnsafeBytes(of: id) { $0.loadUnaligned(fromByteOffset: 0x10, as: UInt16.self) }
            return (tag & 0xff00) == 0x8100
        }

        // 0x1ce13b0d4
        var body: some View {
            let size = fn_1cdee2dac() // 0x1cdee2dac
            let isWide = fn_1ce13bb84 // 0x1ce13bb84
            fn_1cdee2d84 { fn_1ce13bf00() } // 0x1cdee2d84
                .modifier(accessory.accessoryModifier) // 0x1d014ba30
                .fixedSize(horizontal: isWide, vertical: false) // 0x1d014baf0
                .frame(width: isWide ? nil : size, height: size, alignment: .center) // 0x1d014b8f0
                .dynamicTypeSize(.large) // 0x1d014b250
                .contentShape(Rectangle(), eoFill: false) // 0x1d014b090
                .contentShape(.hoverEffect, Circle(), eoFill: false) // 0x1d014b0a0
                .hoverEffect(.automatic, isEnabled: true) // 0x1d014afa0
        }
    }
}
#endif
