import SwiftUI

#if MCUI_NEEDS_MCUI
    // 0x1cdee8944
    // 0x1ce13d210
    extension MCUI.MiniPlayerAccessoryView {
        // 0x1cdee2dac
        func fn_1cdee2dac(_ id: MCUI.NowPlayingMiniPlayerAccessoryID) -> CGFloat? {
            if case .standard(let name) = id.value, name == "MCUI.LiveBadge" {
                return nil
            }
            return defaultItemSize
        }

        // 0x1ce13bf00
        @ViewBuilder
        func fn_1ce13bf00(_ id: MCUI.NowPlayingMiniPlayerAccessoryID) -> some View {
                if id == MCUI.NowPlayingMiniPlayerAccessoryID(value: .standard("Backwards")) { // 0x1ce13c878
                    MCUI.BackwardsTransportButton<A>() // 0x1ce13d0d0
                } else if id == MCUI.NowPlayingMiniPlayerAccessoryID(value: .standard("Center")) { // 0x1ce13c998
                    MCUI.MiniPlayerCenterButton<A>() // 0x1ce035878
                } else if id == MCUI.NowPlayingMiniPlayerAccessoryID(value: .standard("Forwards")) { // 0x1ce13ca64
                    MCUI.ForwardsTransportButton<A>() // 0x1ce13d0d0
                } else if id == MCUI.NowPlayingMiniPlayerAccessoryID(value: .standard("ContextMenu")) { // 0x1ce13cbb8
                    MCUI.ContextMenuView<A>() // 0x1cdfecea8
                        .buttonStyle(PlainButtonStyle()) // 0x1d014af40
                } else if id == MCUI.NowPlayingMiniPlayerAccessoryID(value: .standard("MCUI.LiveBadge")) { // 0x1ce13cd54
                    MCUI.LiveBadge<A>() // 0x1ce13d170
                        .padding(.trailing, nil) // 0x1d014ba00
                } else if case .lookup(let lookupID, _) = id.value { // 0x1ce13ce74
                    fn_1cdeea158(lookupID) // 0x1cdeea158
                } else {
                    EmptyView() // 0x1ce13ce94
                }
        }

        // 0x1cdeea158
        @ViewBuilder
        func fn_1cdeea158(_ lookupID: MCUI.NowPlayingLookupID) -> some View {
            let provider = controller.viewProvider // 0x1cded78c8
            if let index = provider.ids.firstIndex(of: lookupID) { // 0x1cdeea1c4
                provider.lookup.view(atIndex: index) // 0x1cdeea230
            }
        }

        // 0x1ce13b0d4
        func fn_1ce13b0d4(_ id: MCUI.NowPlayingMiniPlayerAccessoryID) -> some View {
            // 0x1cdeee930
            let size = fn_1cdee2dac(id) // 0x1cdee2dac
            let isWide: Bool // 0x1ce13bb84
            if case .lookup(_, sizingBehavior: .idealWidth) = id.value {
                isWide = true
            } else {
                isWide = false
            }
            return Group { fn_1ce13bf00(id) } // 0x1cdee2d84, 0x1ce13d2cc
                .modifier(accessoryModifier) // 0x1d014ba30
                .fixedSize(horizontal: isWide, vertical: false) // 0x1d014baf0
                .frame(width: isWide ? nil : size, height: size, alignment: .center) // 0x1d014b8f0, 0x1d014c730
                .dynamicTypeSize(.large) // 0x1d014b250
                // 0x1cdeeea4c
                .contentShape(Rectangle(), eoFill: false) // 0x1d014b090
                // 0x1cdebcc50, 0x1cdeef930
                .contentShape(.hoverEffect, Circle(), eoFill: false) // 0x1d014b0a0, 0x1d016c6f0
                // 0x1cdebcc50, 0x1cdeee7e4
                .hoverEffect(.automatic, isEnabled: true) // 0x1d014afa0, 0x1cdeefac4
        }
    }

extension MCUI {

    // 0x1ce13d170, 0x1ce2486a4
    struct LiveBadge<A: NowPlayingController>: View {
        @Environment(\.colorSchemeContrast) var contrast
        @Environment(\.accessibilityReduceTransparency) var reduceTransparency

        // 0x1ce13ded8, 0x1ce13d6fc
        var body: some View {
            Text(MCUI.global_1e63782f0)   // 0x1cdfe825c, 0x1cdeef1c8, 0x1d014ace0
                .foregroundStyle(Color.black.blendMode(.destinationOut))   // 0x1d014bdf0, 0x1e010b508, 0x1d014ab70
                .font(.caption2)   // 0x1d014a9e0, 0x1d014ac10
                .dynamicTypeSize(.large)   // 0x1e01074b8, 0x1d014b250
                .fixedSize()   // 0x1ce20fd58
                .padding(.horizontal, 6)   // 0x1d014a760, 0x1d0147f80, 0x1ce20fd60
                .padding(.vertical, 2)   // 0x1d014a7d0, 0x1d0147f80, 0x1ce20fd68
                .background(alignment: .center) { fn_1ce13dc4c() }   // 0x1d014c730, 0x1ce20fd70, 0x1ce20fd78
                .compositingGroup()   // 0x1ce20fd50
                .fn_1cdee9428("liveBadge", attributes: [])   // 0x1ce20fd80, 0x1cdf179b4, 0x1ce20fda8, 0x1e0169448
        }

        // 0x1ce13dc4c
        func fn_1ce13dc4c() -> some View {
            let capsule = Capsule(style: .continuous)   // 0x1e01083b0, 0x1d014c410
            let color: Color
            if contrast == .standard && !reduceTransparency {   // 0x1cded828c, 0x1e0108590, 0x1d0177d20, 0x1cdedae08
                color = Color.secondary   // 0x1d014beb0
            } else {
                color = MCUI.global_1e63782e8   // 0x1e6361f48, 0x1cdfe7fc8
            }
            return capsule.fill(color)   // 0x1ce13e120, 0x1ce20fdb0
        }
    }

    // 0x1cdfe7fc8
    static let global_1e63782e8 = Color(uiColor: UIColor.secondaryLabel)

    // 0x1ce13d0d0, 0x1ce24875c
    struct BackwardsTransportButton<A: NowPlayingController>: View {
        @Environment(MCUI.NPVM.TransportControls.self) var transportControls
        @RootController<A> var controller

        init() {
            _transportControls = Environment(MCUI.NPVM.TransportControls.self)
            _controller = RootController<A>()
        }

        // 0x1ce13d6e4, 0x1cdec0c6c, 0x1ce13d2e4
        @ViewBuilder
        var body: some View {
            #if MCUI_APPLE_INTERNAL
            if let leading = transportControls.leading {   // 0x1cdfff154, 0x1ce20fcf0, 0x1d0143930, 0x1cdec77fc
                let controller = self.controller   // 0x1cded78c8
                MCUI.MiniPlayerEdgeButton<A>(configuration: leading, action: { controller.performLeadingTransportAction($0) }, _isPressed: LazyState(wrappedValue: false))   // 0x1ce03a448, 0x1cdee2c74, 0x1ce03a49c
                    .fn_1cdee9428("leadingTransportControl", attributes: [])   // 0x1cdee9428, 0x1e0169448
                    .disabled(!(transportControls.availabilityOverride ?? MCUI.NPVM.TransportControls.Availability(leading: transportControls.hasCurrentItem, center: true, trailing: transportControls.hasCurrentItem)).leading)   // 0x1cdfff154, 0x1ce034130, 0x1cdecf898, 0x1d016d030
            }
            #endif
        }
    }

    // 0x1ce13d0d0, 0x1ce248700
    struct ForwardsTransportButton<A: NowPlayingController>: View {
        @Environment(MCUI.NPVM.TransportControls.self) var transportControls
        @RootController<A> var controller

        init() {
            _transportControls = Environment(MCUI.NPVM.TransportControls.self)
            _controller = RootController<A>()
        }

        // 0x1cdec0c90, 0x1cdec0c6c, 0x1cdec73f8
        @ViewBuilder
        var body: some View {
            #if MCUI_APPLE_INTERNAL
            if let trailing = transportControls.trailing {   // 0x1cdfff154, 0x1ce20fd20, 0x1d0143930, 0x1cdec77fc
                let controller = self.controller   // 0x1cded78c8
                MCUI.MiniPlayerEdgeButton<A>(configuration: trailing, action: { controller.performTrailingTransportAction($0) }, _isPressed: LazyState(wrappedValue: false))   // 0x1cdeee5f8, 0x1cdee2c74, 0x1ce03a410
                    .fn_1cdee9428("trailingTransportControl", attributes: [])   // 0x1cdee9428, 0x1e0169448
                    .disabled(!(transportControls.availabilityOverride ?? MCUI.NPVM.TransportControls.Availability(leading: transportControls.hasCurrentItem, center: true, trailing: transportControls.hasCurrentItem)).trailing)   // 0x1cdfff154, 0x1ce034130, 0x1cdecf898, 0x1d016d030
            }
            #endif
        }
    }

    // 0x1cdfecea8
    struct ContextMenuView<A: NowPlayingController>: View {
        @RootController<A> var controller
        @Environment(NPVM.ContextMenu.self) var viewModel

        init() {
            _controller = RootController<A>()
            _viewModel = Environment(NPVM.ContextMenu.self)
        }

        // 0x1cdfed6a0, 0x1cdfed058
        @ViewBuilder
        var body: some View {
            #if MCUI_APPLE_INTERNAL
            if viewModel.isVisible {   // 0x1ce0006d4, 0x1ce1f91f0
                controller.viewProvider.view(for: NowPlayingLookupID(id: .internal("ContextMenuButton")))   // 0x1cded78c8, 0x1cdeebf70
                    .modifier(ContextMenuStyle<A>(useIdealSizeForWidth: false))   // 0x1cdfecf38
                    .fn_1cdee9428("contextMenu", attributes: [])   // 0x1e0169448, 0x1cdee9428
            }
            #endif
        }
    }
}

extension MCUI.TransportButtonImage {
    // 0x1ce15f18c, 0x1e6367bd8
    static let global_1e6367bd8 = MCUI.TransportButtonImage.package(
        "NowPlaying.ForwardBackward",   // 0x1ce15f258
        axLabel: String(localized: String.LocalizationValue("Previous"), table: nil, bundle: .mediaCoreUI, locale: .current,
                        comment: "Indicates the media player should change to the previous track."))   // 0x1ce15f240, 0x1ce15f29c
    // 0x1ce15f7b8, 0x1e6367c08
    static let global_1e6367c08 = MCUI.TransportButtonImage.package(
        "NowPlaying.ForwardBackward",   // 0x1ce15f87c
        axLabel: String(localized: String.LocalizationValue("Next"), table: nil, bundle: .mediaCoreUI, locale: .current,
                        comment: "Indicates the media player should change to the next track."))   // 0x1ce15f8c0
}

// 0x1ce03a448, 0x1e790fff0
extension MCUI.NPVM.LeadingTransportButtonConfiguration: MCUI.TransportButtonConfiguration {}
// 0x1cdeee5f8, 0x1e79094c0
extension MCUI.NPVM.TrailingTransportButtonConfiguration: MCUI.TransportButtonConfiguration {}
#endif
