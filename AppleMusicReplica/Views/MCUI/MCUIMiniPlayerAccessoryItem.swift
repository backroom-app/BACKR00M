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
        @ViewBuilder
        func fn_1ce13bf00() -> some View {
            Group {
                if id == NowPlayingMiniPlayerAccessoryID(value: .standard("Backwards")) { // 0x1ce13c878
                    BackwardsTransportButton<A>() // 0x1ce13d0d0
                } else if id == NowPlayingMiniPlayerAccessoryID(value: .standard("Center")) { // 0x1ce13c998
                    MiniPlayerCenterButton<A>() // 0x1ce035878
                } else if id == NowPlayingMiniPlayerAccessoryID(value: .standard("Forwards")) { // 0x1ce13ca64
                    ForwardsTransportButton<A>() // 0x1ce13d0d0
                } else if id == NowPlayingMiniPlayerAccessoryID(value: .standard("ContextMenu")) { // 0x1ce13cbb8
                    ContextMenuView<A>() // 0x1cdfecea8
                        .buttonStyle(PlainButtonStyle()) // 0x1d014af40
                } else if id == NowPlayingMiniPlayerAccessoryID(value: .standard("LiveBadge")) { // 0x1ce13cd54
                    LiveBadge() // 0x1ce13d170
                        .padding(.trailing, nil) // 0x1d014ba00
                } else if case .lookup(let lookupID) = id.value { // 0x1ce13ce74
                    fn_1cdeea158(lookupID) // 0x1cdeea158
                } else {
                    EmptyView() // 0x1ce13ce94
                }
            }
        }

        // 0x1cdeea158
        @ViewBuilder
        func fn_1cdeea158(_ lookupID: NowPlayingLookupID) -> some View {
            let provider = accessory.controller.viewProvider // 0x1cded78c8
            if let index = provider.ids.firstIndex(of: lookupID) { // 0x1cdeea1c4
                provider.lookup.view(atIndex: index) // 0x1cdeea230
            }
        }

        // 0x1ce13bb84
        func unread_1ce13bb84() -> Bool { fatalError("UNREAD 0x1ce13bb84") }

        // 0x1ce13b0d4
        var body: some View {
            let size = fn_1cdee2dac() // 0x1cdee2dac
            let isWide = unread_1ce13bb84()
            fn_1cdee2d84 { fn_1ce13bf00() } // 0x1cdee2d84
                .modifier(accessory.accessoryModifier) // 0x1d014ba30
                .fixedSize(horizontal: isWide, vertical: false) // 0x1d014baf0
                .frame(width: isWide ? nil : size, height: size, alignment: .center) // 0x1d014b8f0
                .dynamicTypeSize(unread_1ce13b0d4_dynamicTypeSize()) // 0x1d014b250
                // 0x1cdeeea4c
                .contentShape(Rectangle(), eoFill: false) // 0x1d014b090
                // 0x1cdeef930
                .contentShape(.hoverEffect, Circle(), eoFill: false) // 0x1d014b0a0
                // 0x1cdeefac4
                .hoverEffect(.automatic, isEnabled: true) // 0x1d014afa0
        }

        // UNREAD 0x1ce13b0d4
        func unread_1ce13b0d4_dynamicTypeSize() -> DynamicTypeSize { fatalError("UNREAD 0x1ce13b0d4") }
    }

    // 0x1ce13d170
    struct LiveBadge: View {
        @Environment(\.colorSchemeContrast) var contrast
        @Environment(\.accessibilityReduceTransparency) var reduceTransparency

        // UNREAD 0x1ce13d170
        var body: some View { unread_1ce13d170() }

        // UNREAD 0x1ce13d170
        func unread_1ce13d170() -> some View { fatalError("UNREAD 0x1ce13d170") }
    }

    // 0x1ce13d0d0
    struct BackwardsTransportButton<A: NowPlayingController>: View {
        @Environment(MCUI.NPVM.TransportControls.self) var transportControls
        @RootController<A> var controller

        init() {
            _transportControls = Environment(MCUI.NPVM.TransportControls.self)
            _controller = RootController<A>()
        }

        var body: some View {
            MCUI.unread_1ce13d0d0()
        }
    }

    // 0x1ce13d0d0
    struct ForwardsTransportButton<A: NowPlayingController>: View {
        @Environment(MCUI.NPVM.TransportControls.self) var transportControls
        @RootController<A> var controller

        init() {
            _transportControls = Environment(MCUI.NPVM.TransportControls.self)
            _controller = RootController<A>()
        }

        var body: some View {
            MCUI.unread_1ce13d0d0()
        }
    }

    // UNREAD 0x1ce13d0d0
    static func unread_1ce13d0d0() -> EmptyView { fatalError("UNREAD 0x1ce13d0d0") }

    // 0x1cdfecea8
    struct ContextMenuView<A: NowPlayingController>: View {
        @RootController<A> var controller
        @Environment(NPVM.ContextMenu.self) var viewModel

        init() {
            _controller = RootController<A>()
            _viewModel = Environment(NPVM.ContextMenu.self)
        }

        var body: some View {
            fatalError("UNREAD ContextMenuView body")
        }
    }
}
#endif
