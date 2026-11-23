// 0x1ce23a550, 0x1ce23a5e4, 0x1ce23a620
// 0x1ce23a58c
// 0x1ce23e3a4, 0x1ce23e3e0, 0x1ce23e464
// 0x1ce2405d4, 0x1ce240618, 0x1ce240610
// 0x1ce24074c
// 0x1ce24863c
// 0x1ce24cc0c, 0x1ce24cc28, 0x1ce24cc44, 0x1ce24cc60
// 0x1ce24c138
import SwiftUI
import Combine
import Observation
import os
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate
#endif

extension MCUI {
    // 0x1ce23e3a4
    // 0x1ce23c554
    // 0x1ce238ba0
    // 0x1ce23e0cc
    // 0x1ce23854c
    // 0x1cdedd84c, 0x1cdebdff0, 0x1cdebf460, 0x1cdedd86c
    // 0x1cdebec60, 0x1cdebf460
    // 0x1cdebecc4
    // 0x1cdff6d20
    static func fn_1cdff6d20(_ context: Any) -> Any {
        let firstPair = unread_1cdff6d20_offset10(context)
        let secondPair = unread_1cdff6d20_offset20(context)
        return fn_1cdff321c(secondPair.0, secondPair.1, firstPair.0, firstPair.1)
    }
    // UNREAD 0x1cdff6d20
    static func unread_1cdff6d20_offset10(_ context: Any) -> (Any, Any) { fatalError("UNREAD 0x1cdff6d20") }
    // UNREAD 0x1cdff6d20
    static func unread_1cdff6d20_offset20(_ context: Any) -> (Any, Any) { fatalError("UNREAD 0x1cdff6d20") }
    // 0x1cdff321c
    static func fn_1cdff321c(_ a: Any, _ b: Any, _ c: Any, _ d: Any) -> Any {
        // 0x1cdeb2e54
        let layoutTag = unread_1cdeb2e54(a, b)
        // 0x1cdedd630
        let controlA = unread_1cdedd630(c, d)
        // 0x1cdec63ac
        let controlB = unread_1cdec63ac(c, d)
        // 0x1cdee0590
        let controlC = unread_1cdee0590(c, d)
        // 0x1cdedff2c
        let controlD = unread_1cdedff2c(c, d)
        // 0x1cdff382c
        let leading: Any? = unread_1cdff382c(layoutTag, controlA, controlB)
        // 0x1cdff3998
        let center = unread_1cdff3998(controlC, controlD)
        return unread_1cdff321c_tail(leading, center)
    }
    static func fn_1cdeb3038<Value>(_ value: Value, _ isInstalled: Bool, _ typeName: String) -> Value {
        print("TEMP STUB fn_1cdeb3038 added by the main chat so the app builds; the real port is not done")
        return value
    }
    // 0x1cdeb2e54
    static func fn_1cdeb2e54<Value>(_ value: Value, _ isInstalled: Bool) -> Value {
        fn_1cdeb3038(value, isInstalled, "Optional<Layout>")
    }
    // UNREAD 0x1cdeb2e54
    static func unread_1cdeb2e54(_ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdeb2e54") }
    // UNREAD 0x1cdedd630
    static func unread_1cdedd630(_ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdedd630") }
    // 0x1cdec63ac
    static func unread_1cdec63ac(_ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdec63ac") }
    // UNREAD 0x1cdee0590
    static func unread_1cdee0590(_ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdee0590") }
    // UNREAD 0x1cdedff2c
    static func unread_1cdedff2c(_ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdedff2c") }
    // UNREAD 0x1cdff382c
    static func unread_1cdff382c(_ layoutTag: Any, _ a: Any, _ b: Any) -> Any? { fatalError("UNREAD 0x1cdff382c") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998(_ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff321c
    static func unread_1cdff321c_tail(_ leading: Any?, _ center: Any) -> Any { fatalError("UNREAD 0x1cdff321c") }
    // 0x1cdff321c
    static func fn_1cdff321c_p1<A, B>(_ a: A.Type, _ b: B.Type) {
        // 0x1cdedd630, 0x1cdec63ac, 0x1d0148ba0, 0x1cdec6038, 0x1d013e280
        // 0x1cdee0590, 0x1cdeb0ba8, 0x1d014a620, 0x1cdedff2c, 0x1d013fe00
    }
    // 0x1cdff321c
    static func fn_1cdff321c_p2<Center: View>(_ center: Center, _ specs: NowPlayingMiniPlayerSpecs) -> some View {
        // 0x1cdff3a04, 0x1cdff3a54
        let leadingPadded = center.padding(.leading, specs.centerViewLeadingPadding)
        // 0x1cdff3a90, 0x1cdff3af0
        return leadingPadded.padding(.trailing, specs.centerViewTrailingPadding)
    }
    // 0x1cdebed10, 0x1cdebed2c
    // 0x1cdebed4c, 0x1cdebed6c
    //     .frame(width: wp[CGSize keypath 0x1ce1f9c98].width (+0x50), height: .height (+0x58), alignment: .center)   // 0x1cdebee68..0x1cdebee9c
    // 0x1ce1f9c98, 0x1cdebf4d4
    // UNREAD 0x1cdebeecc, 0x1cdebeef4
    // 0x1cdedce74
    func fn_1cdedce74(_ controller: Any, _ value: Any) -> Any {
        // 0x1cdedf15c
        let viewMetadata = unread_1cdee01b4(0, controller, value) // 0x1cdee01b4
        let rootController = unread_1cdebdf88(controller, value) // UNREAD 0x1cdebdf88
        let objectMetadata = unread_1cded8670(0, controller, value) // 0x1cded8670
        // 0x1d013fe10
        let environmentObject = unread_1d0148f80(objectMetadata) // 0x1d0148f80
        return unread_1cdedce74_fields(viewMetadata, rootController, environmentObject) // UNREAD 0x1cdedce74
    }
    // 0x1cdee01b4
    func unread_1cdee01b4(_ tag: Int, _ controller: Any, _ value: Any) -> Any { fatalError("UNREAD 0x1cdee01b4") }
#if MCUI_NEEDS_MCUI
    // 0x1cdebdf88
    func fn_1cdebdf88<A: NowPlayingController>(_: A.Type) -> Environment<NowPlayingControllerContainer<A>> {
        Environment(NowPlayingControllerContainer<A>.self)
    }
#endif
    // UNREAD 0x1cdebdf88
    func unread_1cdebdf88(_ controller: Any, _ value: Any) -> (Any, Bool) { fatalError("UNREAD 0x1cdebdf88") }
    // 0x1cded8670
    func unread_1cded8670(_ tag: Int, _ controller: Any, _ value: Any) -> Any { fatalError("UNREAD 0x1cded8670") }
    // 0x1d0148f80
    func unread_1d0148f80(_ metadata: Any) -> Any { fatalError("UNREAD 0x1d0148f80") }
    // UNREAD 0x1cdedce74
    func unread_1cdedce74_fields(_ metadata: Any, _ controller: (Any, Bool), _ environmentObject: Any) -> Any { fatalError("UNREAD 0x1cdedce74") }
    //     .modifier(ApplyingWidthConstraints(key: keypath 0x1ce1f9a40, environment: Environment(<Observable type from 0x1cdeb0e54>), lazyState via LazyState.init(wrappedValue: closure 0x1cdeef348))) // 0x1cdebef30..0x1cdebefe0
    // 0x1cdebefe0
    //     .accessibilityElement(children: .contain)                                       // 0x1cdebf024
    // 0x1cdebf07c, 0x1cdebf094
    //          bundle: <MediaCoreUI bundle global 0x1e7926bc8>, locale: .current, comment: "Accessibility label for Mini Player"))   // 0x1cdebf0a0..0x1cdebf150
    // 0x1ce1f9cc8, 0x1cdebf248
    //                                         "isPlaying=\(<byte at +0xc1 of the object returned by witness [+0x28] on 0x1cded78c8(...)>) ? "true" : "false")" ])   // 0x1cdebf178..0x1cdebf398
    // 0x1cdee9428, 0x1cdebf1b0, 0x1cdebf2f8, 0x1cdebf304
    //     .environment(\.UNREAD_nowPlayingPlacement_0x1ce1f9cf0 /* keypath 0x1ce1f9cf0, getter key '__Key_nowPlayingPlacement' */, PlayerStyle case 0 = .mini)   // 0x1cdebf3bc..0x1cdebf404
    // 0x1cdebf3cc
    // 0x1ce249810, 0x1ce1f9a40
    // 0x1cdeef348
    // 0x1ce24ab7c
    // 0x1ce24abc0, 0x1ce1f9d58
    // 0x1ce24c138, 0x1ce1f9d18, 0x1cdf027f0
    // 0x1ce23e4c0, 0x1ce23e428
    // 0x1cdff6d20, 0x1cdff321c, 0x1cdff37cc, 0x1cdff3a88
    // 0x1cdff37f8, 0x1cdff37fc
    //       LeadingView(_controller: <controller, built by 0x1cdebdf88>, _layout: Environment(keypath 0x1ce1f9a40 = layout key, flag 0))   // 0x1cdff3838..0x1cdff3854
    //         .modifier(TrackingHoverState(key: keypath 0x1ce1f9d18))   // 0x1cdff384c..0x1cdff38b0
    // 0x1ce1f9d58, 0x1cdff38f4, 0x1cdff3954, 0x1cdec6058
    // 0x1cdff39bc, 0x1cdff3a00, 0x1cded78c8, 0x1cdebfe34
    // 0x1cdff3a04, 0x1cdff3a54
    // 0x1cdff3a90, 0x1cdff3af0
    // 0x1cdff3c28, 0x1cdff3cb0
    //   child 3: TrailingView(_controller: <0x1cdebdf88 result>, _layout: Environment(keypath 0x1ce1f9a40))     // 0x1cdff3cf4..0x1cdff3d08
    //         .modifier(TrackingHoverState(key: keypath 0x1ce1f9d18))                                      // 0x1cdff3d1c..0x1cdff3d70
    //         .modifier(RegisterExcludedGeometryModifier(geometry: keypath 0x1ce1f9d78 /* trailing */))    // 0x1cdff3db0..0x1cdff3dec
    // 0x1ce1f9d18, 0x1cdff3b38
    #if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
    struct MiniPlayerContentView<A: NowPlayingController>: View {                                        // 0x1ce23e3a4
        @RootController<A> var controller   // 0x1ce23c554
        @Environment(\.layout) var layout: DeviceMetricsLayout?   // 0x1ce1f9a40
        @Environment(NPVM.WindowProperties.self) var windowProperties                   // 0x1ce23e0cc
        @Environment(Presentation.self) var presentation                           // 0x1ce23854c

        // 0x1cdeb9554
        init() {
            _controller = RootController<A>()
            _layout = Environment(\.layout)
            _windowProperties = Environment(NPVM.WindowProperties.self)
            _presentation = Environment(Presentation.self)
        }

        // 0x1cdebdff0, 0x1cdedd84c
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)   // 0x1cdebec40, 0x1cdebeca4
                ? NowPlayingMiniPlayerSpecs.compactSpecs : NowPlayingMiniPlayerSpecs.regularSpecs
            HStack(alignment: .center, spacing: nil) {   // 0x1cdebecc4, 0x1cdff6d20, 0x1cdff321c
                if layout == nil || layout == .regular || layout == .regularExtended {   // 0x1cdff37f8, 0x1cdff37fc
                    LeadingView(controller: RootController<A>())                   // 0x1cdff3838
                        .modifier(TrackingHoverState(key: \.UNREAD_0x1ce1f9d18))   // 0x1cdff384c
                        .modifier(RegisterExcludedGeometryModifier(geometry: \TapExcludedGeometries.leadingAccessories, __frame: LazyState(wrappedValue: nil)))   // 0x1cdff38f4
                }
                CenterView<A>(viewModel: controller.viewModel.miniPlayerMetadata)   // 0x1cdff39bc
                    .padding(.leading, specs.centerViewLeadingPadding)             // 0x1cdff3a04
                    .padding(.trailing, specs.centerViewTrailingPadding)           // 0x1cdff3a90
                    .modifier(TrackingHoverState(key: \.UNREAD_0x1ce1f9d18))    // 0x1cdff3b38
                    .layoutPriority(1.0)                                           // 0x1cdff3c28
                    .accessibilitySortPriority(2.0)                                // 0x1cdff3cb0
                TrailingView(controller: RootController<A>())                     // 0x1cdff3cf4
                    .modifier(TrackingHoverState(key: \.UNREAD_0x1ce1f9d18))    // 0x1cdff3d1c
                    .modifier(RegisterExcludedGeometryModifier(geometry: \TapExcludedGeometries.trailingAccessories, __frame: LazyState(wrappedValue: nil)))   // 0x1cdff3db0
            }
            .padding(.leading, specs.padding.leading)                              // 0x1cdebed10
            .padding(.trailing, specs.padding.trailing)                            // 0x1cdebed4c
            .frame(width: windowProperties.miniPlayerContainerSize.width,   // 0x1ce1f9c98
                   height: windowProperties.miniPlayerContainerSize.height, alignment: .center)   // 0x1cdebee68..0x1cdebee9c
            .modifier(ExpandsNowPlayingModifier<A>(_tapExcludedGeometries: LazyState2<TapExcludedGeometries>(wrappedValue: TapExcludedGeometries())))   // 0x1cdebeecc
            .modifier(ApplyingWidthConstraints())                                  // 0x1cdebef30..0x1cdebefe0
            .accessibilityElement(children: .contain)                              // 0x1cdebf024
            .accessibilityLabel(String(localized: "Mini Player", bundle: .mediaCoreUI /* global 0x1e7926bc8 */, locale: .current,
                                       comment: "Accessibility label for Mini Player"))   // 0x1cdebf0a0..0x1cdebf150
            .modifier(AutomationModifier(identifier: "contentView", attributes: [
                "viewState=\(presentation.playerStyle)",   // 0x1cdebf248
                "isPlaying=\(unread_0x1cdebf304() ? "true" : "false")"             // 0x1cdebf304
            ]))                                                                    // 0x1cdebf178..0x1cdebf398
            .environment(\.nowPlayingPlacement, .mini)                             // 0x1cdebf3cc
        }
    }
    #endif
}

// UNREAD 0x1ce034130
func unread_1ce034130(_ owner: Any) -> UInt32 { fatalError("UNREAD 0x1ce034130") }

extension MCUI {
    // 0x1ce23e3e0
    // 0x1e790e698, 0x1e6362280
    // 0x1cdebec40, 0x1cdebeca4
    struct NowPlayingMiniPlayerSpecs {
        var padding: EdgeInsets
        var centerViewLeadingPadding: CGFloat
        var centerViewTrailingPadding: CGFloat
        var artworkMaxHeight: CGFloat
        var artworkMetadataSpacing: CGFloat
        var leadingAccessorySize: CGFloat
        var leadingAccessoryFont: Font?
        var trailingAccessorySize: CGFloat
        var trailingAccessoryScale: Image.Scale
        var trailingAccessorySpacing: CGFloat
        var trailingAccessoryFont: Font

        // 0x1cdff6b94, 0x1e7926830
        static let compactSpecs = NowPlayingMiniPlayerSpecs(
            padding: EdgeInsets(top: 9, leading: 16, bottom: 8, trailing: 20),   // 0x1ce1f99f0, 0x1ce1f9a00
            centerViewLeadingPadding: 0,   // 0x1cdff6cac
            centerViewTrailingPadding: 0,
            artworkMaxHeight: 30,   // 0x1ce1f9a10
            artworkMetadataSpacing: 8,
            leadingAccessorySize: 0,   // 0x1cdff6cbc
            leadingAccessoryFont: nil,
            trailingAccessorySize: 32,   // 0x4040000000000000, 0x1cdff6cc0
            trailingAccessoryScale: .medium,   // 0x1e010ac20
            trailingAccessorySpacing: 12,                                         // 0x4028000000000000
            trailingAccessoryFont: Font.body.weight(.semibold))                   // 0x1cdff6c7c..0x1cdff6c8c

        // 0x1cdff6d2c, 0x1e6378328
        static let regularSpecs = NowPlayingMiniPlayerSpecs(
            padding: EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8),   // 0x1cdff6e48
            centerViewLeadingPadding: 10,   // 0x1ce1f9a20
            centerViewTrailingPadding: 0,
            artworkMaxHeight: 40,   // 0x1ce1f9a30
            artworkMetadataSpacing: 10,
            leadingAccessorySize: 48,   // 0x4048000000000000
            leadingAccessoryFont: Font.subheadline.bold(),   // 0x1cdff6dec, 0x1cdff6df4
            trailingAccessorySize: 48,   // 0x1cdff6e68
            trailingAccessoryScale: .large,   // 0x1e010ac08
            trailingAccessorySpacing: 6,                                          // 0x4018000000000000
            trailingAccessoryFont: Font.body.weight(.semibold))                   // 0x1cdff6e28..0x1cdff6e38
    }
}

extension MCUI {
    // 0x1ce23e464
    // 0x1ce23a260, 0x1ce247ef0
    // 0x1ce2497b4
    // 0x1cdff59ac, 0x1cdff40ec, 0x1cdff4ac8
    // 0x1cdff46f0, 0x1cdff490c
    // 0x1cdff4770, 0x1cdff47d4
    //   width = self._width.wrappedValue (0x1ce0006f4 on the Environment at self+0x30)               // 0x1cdff47d8..0x1cdff47e4
    // 0x1cdff47f4, 0x1cdff4820
    // 0x1cdff734c, 0x1cdff483c, 0x1cdff486c
    // 0x1cdff4870, 0x1cdff4888
    // 0x1cdff48a8, 0x1cdff48c8
    //     .accessibilityElement(children: .contain)  // 0x1cdff48f0..0x1cdff490c
    // 0x1cdff734c, 0x1cdff4b0c
    // 0x1cdff5220, 0x1cdff4fe4, 0x1cdff500c
    // UNREAD 0x1cdff50c4
    // 0x1cdff505c
    //     first branch: HStack(alignment: .center, spacing: nil) { <closure 0x1cdff7364 capturing w2 flag> }   // 0x1cdff5060..0x1cdff5090
    // 0x1cdff5344, 0x1cdff7364
    //         MiniPlayerMetadataView<A>(<viewModel = self+8, builder 0x1cdee1dfc>)     // 0x1cdff5634
    //           .accessibilitySortPriority(2.0)                                         // 0x1cdff5658..0x1cdff566c
    // 0x1cdff5734, 0x1cdf7210c
    // 0x1cdff57bc, 0x1cdff57e0
    // 0x1cdff58b8, 0x1cdff58c0
    // 0x1cdebdf88, 0x1ce1f9a40, 0x1cdff5818, 0x1cdff5830, 0x1cdff5844
    // 0x1cdff4b0c
    @ViewBuilder
    func unread_1cdff4b0c() -> some View {
        HStack(alignment: .center, spacing: nil) { // 0x1cdff5060..0x1cdff5090
            unread_1cdff4b0c_content() // UNREAD 0x1cdff4b0c
        }
    }

    // UNREAD 0x1cdff4b0c
    func unread_1cdff4b0c_content() -> some View { fatalError("UNREAD 0x1cdff4b0c") }
    // 0x1cdff4954, 0x1cdff4a6c, 0x1cdee9428
    // 0x1ce23a3d8
    //        0 -> "empty", 1 -> "loading", otherwise -> "populated"      // 0x1cdff49a0..0x1cdff49f0
}

#if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
extension MCUI.MiniPlayerContentView {
    // 0x1ce23e464
    struct CenterView<A: MCUI.NowPlayingController>: View {
        @ObservedObject var viewModel: MCUI.NPVM.MiniPlayerMetadata                // 0x1ce23a260
        @Environment(MCUI.NPVM.TimeControl.self) var timeControl                    // 0x1ce247ef0
        @Environment(\.layout) var layout: MCUI.DeviceMetricsLayout?                // 0x1ce1f9a40
        @Environment(\.nowPlayingMiniPlayerWidthConstraint) var width: MCUI.NowPlayingMiniPlayerAccessoryLayoutWidthConstraint   // 0x1ce2497b4

        // 0x1cdff40ec, 0x1cdff59ac
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)   // 0x1cdff4770..0x1cdff47d4
                ? MCUI.NowPlayingMiniPlayerSpecs.compactSpecs : MCUI.NowPlayingMiniPlayerSpecs.regularSpecs
            let showsAccessories = layout == nil || layout == .regular || layout == .regularExtended   // 0x1cdff47f4..0x1cdff4820
            HStack(alignment: .center, spacing: specs.artworkMetadataSpacing) {     // 0x1cdff483c
                MCUI.Artwork<A>(metadataModel: viewModel)   // 0x1cdff5220
                    .accessibilitySortPriority(3.0)         // 0x1cdff500c
                if unread_1cdff50c4_condition() {   // UNREAD 0x1cdff50c4
                    HStack(alignment: .center, spacing: nil) {                      // 0x1cdff5060
                        MCUI.MiniPlayerMetadataView<A>(viewModel: viewModel)        // 0x1cdff5634
                            .accessibilitySortPriority(2.0)                         // 0x1cdff5658
                            .modifier(_GeometryGroupEffect())                       // 0x1cdff5734
                            .frame(minWidth: nil, idealWidth: nil, maxWidth: nil, minHeight: nil, idealHeight: nil,
                                   maxHeight: specs.artworkMaxHeight, alignment: .center)   // 0x1cdff57bc..0x1cdff57e0
                        Spacer(minLength: nil)                                      // 0x1cdff58b8
                        if showsAccessories {                                       // 0x1cdff5818
                            MCUI.CenterAccessories<A>()                             // 0x1cdff5830
                        }
                    }
                } else {
                    Spacer(minLength: nil)
                }
            }
            .padding(.top, specs.padding.top)                                       // 0x1cdff4870
            .padding(.bottom, specs.padding.bottom)                                 // 0x1cdff48a8
            .accessibilityElement(children: .contain)                               // 0x1cdff48f0
            .modifier(MCUI.AutomationModifier(identifier: "metadataRegion", attributes: ["state=\(viewModel.contentState)"]))   // 0x1cdff4954..0x1cdff4a6c
        }

        // UNREAD 0x1cdff50c4
        private func unread_1cdff50c4_condition() -> Bool { fatalError("UNREAD 0x1cdff50c4") }
    }

    // 0x1ce24c138
    struct TrackingHoverState: ViewModifier {
        var key: WritableKeyPath<EnvironmentValues, Bool>
        @LazyState var isHovered = false   // 0x1cdee8cd0, 0x1ce1b1dbc
        // 0x1cdebff44, 0x1cdee337c
        func body(content: Content) -> some View {
            content
                .environment(key, isHovered)   // 0x1cdec00c8, 0x1cdec010c
                .onHover { isHovered = $0 }   // 0x1ce1b220c, 0x1cdec01f8
        }
    }
}
#endif

extension MCUI {
    // 0x1ce240618, 0x1ce240610
    // 0x1cdecc884, 0x1cdecc8e4, 0x1ce036364, 0x1e790eb48, 0x1ce036598, 0x1e79080d8
    fileprivate struct MiniPlayerTransportSpecs {
        var centerButtonFont: (CGFloat) -> Font
        var centerButtonImageScale: Image.Scale
        var edgeButtonFont: (TransportButtonImage, CGFloat) -> Font

        // 0x1ce036364, 0x1ce03a7ac
        nonisolated(unsafe) static let compactSpecs = MiniPlayerTransportSpecs(
            centerButtonFont: { [font = Font.body.weight(.bold)] _ in font },   // 0x1ce03647c, 0x1ce036490, 0x1ce036538
            centerButtonImageScale: .medium,   // 0x1e010ac20
            edgeButtonFont: { [font = Font.system(size: 18, weight: .bold, design: nil)] _, _ in font })   // 0x1ce0364c0, 0x1ce036510, 0x1ce036574

        // 0x1ce036598
        nonisolated(unsafe) static let regularSpecs = MiniPlayerTransportSpecs(
            centerButtonFont: { size in Font.system(size: size < 56 ? 19 : 26, weight: .bold, design: nil) },   // 0x1ce03665c
            centerButtonImageScale: .large,   // 0x1e010ac08
            edgeButtonFont: { image, size in   // 0x1ce036768
                var isPackage = false
                if case .package = image { isPackage = true }
                return Font.system(size: (size < 56 && isPackage) ? 14 : 19, weight: .bold, design: nil)
            })
    }

    // 0x1ce249d54
    enum TransportButtonImage {
        case symbol(String)
        case package(String, axLabel: String)
        case lookup(NowPlayingLookupID)
    }
    // 0x1ce24ccb4, 0x1ce24cd18
    struct NowPlayingLookupID: Hashable {   // 0x1cdeedc80
        enum ID: Hashable {
            case `internal`(String), external(String)
        }
        var id: ID
    }
    // 0x1ce2497b4, 0x1ce2497d0
    struct NowPlayingMiniPlayerAccessoryLayoutWidthConstraint {
        enum Value { case small, medium, unconstrained }
        var value: Value
    }
}


#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce23a550
    struct MiniPlayerMetadataView<A: NowPlayingController>: View {
        @ObservedObject var viewModel: NPVM.MiniPlayerMetadata
        @RootController<A> var controller
        @EnvironmentObject var routeObserver: NowPlayingRouteObserver   // 0x1ce246b58
        @Environment(NPVM.Presentation.self) var presentation
        @EnvironmentObject var lifecycle: NPVM.Lifecycle   // 0x1cdee8110
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        @Environment(NPVM.WindowProperties.self) var windowProperties
        // 0x1cdf778f4, 0x1cdee79b0, 0x1cdee7f94, 0x1cdee7fe8
        // 0x1cdf7e4b8, 0x1cdf76e80
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? NowPlayingMetadataViewSpecsMiniPlayer.compactSpecs : NowPlayingMetadataViewSpecsMiniPlayer.regularSpecs
            // 0x1cdee8194, 0x1cdee8088
            // 0x1ce1f0a40, 0x1cdee8110, 0x1cdee811c, 0x1cdee8168
            let marqueeFlag = viewModel.canMarquee && (lifecycle.transitionPhase == .collapsed || lifecycle.transitionPhase == .expanding)
            VStack(alignment: .leading, spacing: specs.titleSubtitleSpacing) {   // 0x1cdee81c4
                // 0x1cdf76e80
                if let route = routeObserver.route, !route.isDeviceRoute {          // 0x1ce1f0ab0, 0x1ce1f0ad8, 0x1cdf76f14
                    Text(route.routeName)   // 0x1cdf76f3c, 0x1cdf76f7c
                        .font(specs.eyebrow.font)   // 0x1cdf76fa8
                        .foregroundStyle(specs.eyebrow.style)   // 0x1cdf77010
                        .environment(\.lineLimit, 1)   // 0x1ce1f0b28, 0x1cdf770c4, 0x1cdf770cc
                        .modifier(AutomationModifier(identifier: "route", attributes: []))   // 0x1cdf770d0
                }
                MiniPlayerMetadataViewTitle(text: viewModel.title,   // 0x1cdf7710c
                                            canMarquee: marqueeFlag,   // 0x1cdf7711c
                                            interaction: NPVM.MetadataInteraction(value: .none),   // 0x1cdf77128
                                            controller: RootController<A>())   // 0x1cdf77134, 0x1cdebdf88
                if (routeObserver.route == nil || routeObserver.route!.isDeviceRoute),   // 0x1cdf771a8
                   let subtitle = viewModel.subtitle {   // 0x1cdf771d8
                    MiniPlayerMetadataViewSubtitle(subtitle: subtitle,              // 0x1cdf771fc
                                                   canMarquee: marqueeFlag,   // 0x1cdf77210
                                                   isInteractive: false,   // 0x1cdf773b0
                                                   controller: RootController<A>())          // 0x1cdf77228
                }
            }
            .mcui.coordinatedMarquees()                                             // 0x1cdee82d4
            .mcui.marqueeFeathering(.trailing, specs.marqueeTrailingFeathering)   // 0x1cdee835c
            .environment(\.marqueeBoundsRestrictedEdges, [.trailing])               // 0x1ce1f0550
            .onChange(of: presentation.playerStyle, initial: true) { _, _ in   // 0x1ce1f0598, 0x1cdee877c, 0x1cdee8514, 0x1cdf7e4c8, 0x1cdf775e0
                let isMini = presentation.playerStyle == .mini   // 0x1cdf77700
                viewModel.canMarquee = isMini   // 0x1ce12b064, 0x1ce1f0a68, 0x1ce1f0a90
                MCUI.nowPlayingLogger.log("Mini player marquee \(isMini ? "enabled" : "disabled", privacy: .public)")   // 0x1cdf77838, 0x1e79267a0, 0x1e790d268
            }
            .dynamicTypeSize(...DynamicTypeSize.large)   // 0x1e01074b8, 0x1cdee8678
        }
    }

    // 0x1ce23a620
    struct MiniPlayerMetadataViewTitle<A: NowPlayingController>: View {
        let text: String
        let canMarquee: Bool
        let interaction: NPVM.MetadataInteraction   // 0x1ce2391fc
        @RootController<A> var controller
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        @Environment(\.nowPlayingMiniPlayerWidthConstraint) var width: NowPlayingMiniPlayerAccessoryLayoutWidthConstraint
        // 0x1cdf78cb4, 0x1cdf778f8, 0x1e79267f0
        // 0x1e790e538, 0x1e6378180, 0x1e635ff68, 0x1cdf77954, 0x1cdf779a8
        // 0x1cdf7eb70, 0x1cdf77e30, 0x1cdf7eb7c, 0x1cdf7864c
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)   // 0x1cdf77954..0x1cdf7996c
                ? NowPlayingMetadataViewSpecsMiniPlayer.compactSpecs : NowPlayingMetadataViewSpecsMiniPlayer.regularSpecs
            HStack(alignment: .center, spacing: nil) {                              // 0x1cdf77dc0
                Marquee(content: Text(text)                                         // 0x1cdf7885c
                        .font(specs.title.font)   // 0x1cdf78884
                        .foregroundStyle(specs.title.style)   // 0x1cdf788e8
                        .environment(\.lineLimit, 1)   // 0x1ce1f0af8, 0x1cdf7894c
                        .modifier(AutomationModifier(identifier: "title", attributes: []))   // 0x1cdf78954, 0x1cdf78974, 0x1ce1f06b8
                        .dynamicTypeSize(...DynamicTypeSize.large)   // 0x1e01074b8, 0x1cdf78ad8
                        .modifier(MetadataInteractionModifier<A>(transform: {   // 0x1cdf55590, 0x1cdf78b38, 0x1cdf78b54
                            switch interaction.value {
                            case .button(let button): return button.value == .splitAction ? .button(source: .title) : .button(source: nil)
                            case .none: return .none
                            }
                        }()))
                        .contentShape(Rectangle()),                                 // 0x1cdf78c6c
                        isActive: true,                                             // 0x1cdf7837c
                        configuration: MarqueeConfiguration(spacing: 20, rate: 30, delay: 3,   // 0x1cdf78354
                                                            isAnimating: canMarquee,            // 0x1cdf78308
                                                            preferredFrameRateRange: nil,
                                                            loggingContext: "MiniPlayer-Title"),   // 0x1cdf782f8
                        legacyFeathering: nil)                                      // 0x1ce140ff0
                .font(specs.title.font)   // 0x1cdf783bc
                .accessibilityLabel(text)   // 0x1cdf78468
                .accessibilityRespondsToUserInteraction(true)                       // 0x1cdf784ac
                .mcui.marqueeAnimationDirection(text.isNaturallyRTL ? .right : .left)   // 0x1cdf78560, 0x1cdf78574, 0x1cdf78598
                .layoutPriority(1.0)                                                // 0x1cdf78608
            }
        }
    }

    // 0x1ce23a5e4
    struct MiniPlayerMetadataViewSubtitle<A: NowPlayingController>: View {
        let subtitle: NPVM.MiniPlayerSubtitleValueResolved   // 0x1ce23a34c
        let canMarquee: Bool
        let isInteractive: Bool
        @RootController<A> var controller
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        // 0x1cdf7a3c8, 0x1cdf78cb8, 0x1cdf79200, 0x1cdf7928c, 0x1e790e538, 0x1e635ff68
        // 0x1cdf7ebdc, 0x1cdf796f8, 0x1cdf7ec20, 0x1cdf79f44
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)   // 0x1cdf79200..0x1cdf79264
                ? NowPlayingMetadataViewSpecsMiniPlayer.compactSpecs : NowPlayingMetadataViewSpecsMiniPlayer.regularSpecs
            Group {   // 0x1cdf7932c
                switch subtitle {   // 0x1cdf79c5c
                case .text(let text):
                    Marquee(content: Text(text)                                     // 0x1cdf7a118
                                .dynamicTypeSize(...DynamicTypeSize.large)          // 0x1cdf7a240
                                .modifier(MetadataInteractionModifier<A>(transform: isInteractive ? .button(source: .subtitle) : .none))   // 0x1cdf7a274
                                .contentShape(Rectangle()),                         // 0x1cdf7a384
                            isActive: true,                                         // 0x1cdf79d10
                            configuration: MarqueeConfiguration(spacing: 20, rate: 30, delay: 3,   // 0x1cdf79ce0
                                                                isAnimating: canMarquee,           // 0x1cdf79c68
                                                                preferredFrameRateRange: nil,      // 0x1cdf79d00
                                                                loggingContext: "MiniPlayer-Subtitle"),   // 0x1cdf79c70
                            legacyFeathering: nil)
                    .mcui.marqueeAnimationDirection(text.isNaturallyRTL ? .right : .left)   // 0x1cdf79d6c
                case .customView(let id):
                    fn_1cdf79e04(id, controller: controller)                        // 0x1cdf79e04
                }
            }
            .font(specs.subtitle.font)   // 0x1cdf79480
            .foregroundStyle(specs.subtitle.style)   // 0x1cdf7951c
            .lineLimit(1)   // 0x1cdf795c0
            .modifier(AutomationModifier(identifier: "subtitle", attributes: []))   // 0x1cdf7965c, 0x1cdee9428
        }
    }

    // 0x1ce23a698
    struct TextSpec {
        var font: Font
        var style: AnyShapeStyle
    }

    // 0x1ce23a58c
    struct NowPlayingMetadataViewSpecsMiniPlayer {
        var titleSubtitleSpacing: CGFloat
        var eyebrow: TextSpec
        var title: TextSpec
        var subtitle: TextSpec
        var marqueeTrailingFeathering: CGFloat

        // 0x1cdf7a84c, 0x1e790e538, 0x1e79267f0
        static let compactSpecs = NowPlayingMetadataViewSpecsMiniPlayer(
            titleSubtitleSpacing: 1,                                                // 0x3ff0000000000000, 0x1cdf7aa84
            eyebrow: TextSpec(font: Font.caption.leading(.tight),   // 0x1cdf7a8e8, 0x1cdf7a924, 0x1e010a350
                              style: AnyShapeStyle(Color.primary)),                 // 0x1cdf7a948..0x1cdf7a970
            title: TextSpec(font: Font.footnote.weight(.semibold).leading(.tight),  // 0x1cdf7a97c..0x1cdf7a9b8
                            style: AnyShapeStyle(Color.primary)),                   // 0x1cdf7a9d8..0x1cdf7a9fc
            subtitle: TextSpec(font: Font.caption.leading(.tight),                  // 0x1cdf7aa08..0x1cdf7aa30
                               style: AnyShapeStyle(Color.primary)),                // 0x1cdf7aa50..0x1cdf7aa70
            marqueeTrailingFeathering: 20)                                          // 0x4034000000000000, 0x1cdf7aaa0

        // 0x1cdf7aac8, 0x1e635ff68, 0x1e6378180
        static let regularSpecs = NowPlayingMetadataViewSpecsMiniPlayer(
            titleSubtitleSpacing: 0,   // 0x1cdf7aba4
            eyebrow: TextSpec(font: Font.subheadline,                               // 0x1cdf7aae8
                              style: AnyShapeStyle(Color.primary)),                 // 0x1cdf7aaf0..0x1cdf7ab1c
            title: TextSpec(font: Font.subheadline.weight(.semibold),               // 0x1cdf7ab28..0x1cdf7ab38
                            style: AnyShapeStyle(Color.primary)),                   // 0x1cdf7ab44..0x1cdf7ab60
            subtitle: TextSpec(font: Font.subheadline,                              // 0x1cdf7ab6c
                               style: AnyShapeStyle(Color.primary)),                // 0x1cdf7ab74..0x1cdf7ab90
            marqueeTrailingFeathering: 20)                                          // 0x4034000000000000, 0x1cdf7abb0
    }

    // 0x1ce249ce0, 0x1cdec5048, 0x1cdec5078
    protocol TransportButtonConfiguration {
        var image: TransportButtonImage { get }
        // 0x1cdee1c4c
        // 0x181e88e18
    }

    // 0x1ce240724, 0x1ce240700, 0x1ce240810
    struct NowPlayingTransportButtonStyle: ButtonStyle {
        @Environment(\.colorScheme) var colorScheme
        @Environment(\.isEnabled) var isEnabled
        @Environment(\.nowPlayingPlacement) var placement: NPVM.PlayerStyle
        var scale: CGFloat
        @Binding var isPressed: Bool
        // 0x1cdec58d0, 0x1cdec5d98, 0x1cdedb3b8
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .foregroundStyle(.primary) // 0x1cdec5a54..0x1cdec5a80
                .opacity(isEnabled ? 1 : 0.5) // 0x1cdec5a84..0x1cdec5ab4
                .onChange(of: configuration.isPressed, initial: false) {   // 0x1cdec5ab8, 0x1cdec5bd0, 0x1ce039adc
                    isPressed = configuration.isPressed
                }
                .scaleEffect(configuration.isPressed ? scale * 0.8 : scale, anchor: .center) // 0x1cdec5bf4..0x1cdec5c4c
                .animation(.easeInOut(duration: configuration.isPressed ? 0.2 : 0.47), value: configuration.isPressed) // 0x1cdec5c50..0x1cdec5ca4
                .background(alignment: .center) { // 0x1cded7ee8..0x1cded8288
                    Circle().fill((colorScheme == .dark ? Color.white : Color.black).opacity(0.1)) // 0x1cded7fd8..0x1cded8084
                        .frame(width: (placement == .fullScreen ? 44 : 32) * (configuration.isPressed ? 1.2 : 1.4),
                               height: (placement == .fullScreen ? 44 : 32) * (configuration.isPressed ? 1.2 : 1.4), alignment: .center) // 0x1cded8054..0x1cded8114
                        .opacity(configuration.isPressed ? 1 : 0) // 0x1cded8134..0x1cded8208
                        .animation(.easeInOut(duration: 0.2), value: configuration.isPressed) // 0x1cded81dc..0x1cded8220
                }
        }
    }

    struct TransportButtonColor: ShapeStyle {
        // 0x1cdecd618, 0x1cdecd78c, 0x1e0106860
        func resolve(in environment: EnvironmentValues) -> AnyShapeStyle {
            AnyShapeStyle(environment.colorScheme == .dark ? Color.white : Color.black)
        }
        // 0x1cded2b24
    }

    #if MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
    // 0x1ce240448
    @Observable final class LongPressManager {
        let actionSubject = PassthroughSubject<NPVM.TransportButtonAction, Never>()     // 0x1ce0379e4
        var isAnimating = false                                                          // 0x1ce0379e4
        var isTouchingDown = false                                                       // 0x1ce0379e4
        var isLongPressing = false                                                       // 0x1ce0379e4
        var longPressTask: Task<Void, Never>? = nil                                      // 0x1ce0379e4

        // 0x1ce038d20
        func fn_1ce038d20() {
            MCUI.nowPlayingLogger.log("TransportControls.LongPressManager registered primary button action.")   // 0x1ce038f2c
            if isLongPressing { return }                                                 // 0x1ce038f70
            actionSubject.send(.tap)                                                     // 0x1ce038fac
            if !isAnimating { isAnimating = true }                                       // 0x1ce038fb0
            DispatchQueue.main.async { self.fn_1ce03a000() }                             // 0x1ce039060..0x1ce0391a4
        }

        // 0x1ce03a000
        func fn_1ce03a000() { fn_1ce039230() }

        // 0x1ce039230
        func fn_1ce039230() {
            if unread_1ce039230_flagIsOne() {
                unread_1ce039230_withMutation()
            } else {
                unread_1ce039230_clearFlag()
            }
        }

        // UNREAD 0x1ce039230
        func unread_1ce039230_flagIsOne() -> Bool { fatalError("UNREAD 0x1ce039230") }

        // UNREAD 0x1ce039230
        func unread_1ce039230_withMutation() { fatalError("UNREAD 0x1ce039230") }

        // UNREAD 0x1ce039230
        func unread_1ce039230_clearFlag() { fatalError("UNREAD 0x1ce039230") }

        func touchDown() {                                                  // 0x1ce037de8
            MCUI.nowPlayingLogger.log("TransportControls.LongPressManager registered press began.")   // 0x1ce037f18
            fn_1ce03930c()                                                    // 0x1ce037fe4
            isTouchingDown = true                                            // 0x1ce037fe8
            let newTask = Task { @MainActor in                                // 0x1ce038154
                try? await Task.sleep(for: .seconds(0.5), clock: .continuous)   // 0x1ce03820c, 0x1ce03835c, 0x1ce038438
                if Task.isCancelled { return }                                   // 0x1ce038560, 0x1ce0387d4
                MCUI.nowPlayingLogger.log("TransportControls.LongPressManager long-press threshold reached.")   // 0x1ce038560
                self.isLongPressing = true                                       // 0x1ce038698
                if !self.isAnimating { self.isAnimating = true }                 // 0x1ce0386a0, 0x1ce0386b4
                self.actionSubject.send(.holdBegin)                              // 0x1ce03874c
            }                                                                    // 0x1ce1ff9b0
            let previousTask = longPressTask                                  // 0x1ce038198
            longPressTask = newTask                                           // 0x1ce038198
            previousTask?.cancel()                                            // 0x1ce0381a4
        }

        func touchUp() {                                                      // 0x1ce038a64
            MCUI.nowPlayingLogger.log("TransportControls.LongPressManager registered press ended.")   // 0x1cdeb13fc, 0x1ce038b28, 0x1ce038b5c
            let task = longPressTask                                          // 0x1ce038be4
            longPressTask = nil                                               // 0x1ce038be4
            task?.cancel()                                                    // 0x1ce038bec
            if isLongPressing {                                               // 0x1ce038c18
                actionSubject.send(.holdEnd)                                  // 0x1ce038c24
            }
            isAnimating = false                                               // 0x1ce038c38
        }

        func fn_1ce03930c() {                                                 // 0x1ce03930c
            let task = longPressTask                                          // 0x1ce039324
            longPressTask = nil                                               // 0x1ce039328
            task?.cancel()                                                    // 0x1ce039350
            isTouchingDown = false                                            // 0x1ce039358
            isLongPressing = false                                            // 0x1ce039358
            isAnimating = false                                               // 0x1ce03935c
        }
    }

    struct TransportButton<A: NowPlayingController>: View {
        let configuration: any TransportButtonConfiguration
        var isPressed: Bool
        let action: (NPVM.TransportButtonAction) -> Void
        @LazyState2 var pressManager: LongPressManager = LongPressManager()           // 0x1cdedd3dc, 0x1ce0379e4
        // 0x1cdec2db0
        var body: some View {
            VStack(alignment: .center, spacing: nil) {                              // 0x1d014c2d0
                fn_1cdec4104(self)                                                  // 0x1cdee7014
            }
            .onChange(of: isPressed, initial: false) { _, isPressed in              // 0x1cdedd43c
                if isPressed {
                    pressManager.touchDown()                                        // 0x1ce037b1c, 0x1ce037de8
                } else {
                    pressManager.touchUp()                                          // 0x1ce037b38, 0x1ce038a64
                }
            }
            .onReceive(pressManager.actionSubject) { actionValue in                 // 0x1d014bb60, 0x1ce03c3d8
                action(actionValue)                                                 // 0x1ce03c438
            }
        }
    }

    // 0x1cdec4104
    @ViewBuilder
    static func fn_1cdec4104<A: NowPlayingController>(_ button: TransportButton<A>) -> some View {
        let image = button.configuration.image
        let isLookup: Bool = { switch image { case .lookup: return true; default: return false } }()
        if !isLookup {
            if case .symbol(let symbol) = image {
                SymbolTransportButton(symbol: symbol, action: { button.pressManager.fn_1ce038d20() })   // 0x1ce03c448
            } else {
                let package: (String, String) = { switch image { case .package(let name, let axLabel): return (name, axLabel); default: fatalError() } }()
                AnimatedTransportButton(
                    packageName: package.0,
                    isAnimating: button.pressManager.isAnimating,
                    action: { button.pressManager.fn_1ce038d20() })   // 0x1ce03c448
                    .scaleEffect(x: button.configuration is NPVM.LeadingTransportButtonConfiguration ? -1 : 1, y: 1, anchor: .center)
                    .accessibilityLabel(package.1)
            }
        } else {
            let id: NowPlayingLookupID = { switch image { case .lookup(let id): return id; default: fatalError() } }()
            LookupView<A>(id: id)
        }
    }
    #endif

    // 0x1ce2405d4
    struct MiniPlayerCenterButton<A: NowPlayingController>: View {
        @Environment(NPVM.TransportControls.self) var viewModel
        @RootController<A> var controller
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        @Environment(NPVM.WindowProperties.self) var windowProperties
        // 0x1cdecc56c, 0x1cdecc884, 0x1cdecc8e4, 0x1cdecca50, 0x1cdeccc10
        // 0x1cdeccd28, 0x1cdeccde4, 0x1cdeccfa0, 0x1cdeccfd0
        // 0x1ce03a528, 0x1ce035770, 0x1cded78c8, 0x1ce12a8ec
        // 0x1e79267a0
        // 0x1cdee1c00, 0x1cdee1b1c, 0x1cdedf9ec, 0x1cdee1b4c
        // 0x1ce270030
        // 0x1ce200770, 0x1ce200788
        // 0x1ce1ffa68, 0x1cdeef7b8
        // 0x1ce1ff690
        // 0x1ce03a7a4
        // 0x1cdecc990, 0x1cdecc9f4
        // 0x1cdee1c00, 0x1ce03a528, 0x1cdecca50
        // UNREAD 0x1ce1f9, 0x1cdecc980
        // UNREAD 0x1ce1ff, 0x1cdecca70, 0x1cdeccaa0
        // 0x1ce200020
        // 0x1ce200050
        // 0x1cdeccc10
        // 0x1cdeccb18, 0x1cdeccbb0
        // 0x1cdfff154
        // 0x1ce034130
        // 0x1ce200088, 0x1cdee48f8, 0x1ce034130, 0x1cdeccc94
        // 0x1cdeccd28, 0x1e0107
        //   .accessibilityLabel(Text(<from 0x1cdec7818>))                                                                    // 0x1cdeccde4
        // 0x1cdecce24
        // 0x1cdecce60
        // UNREAD 0x1cdee8fe4
        // 0x1cdeef728, 0x1cdeef848
        // 0x1ce03a7a4, 0x1ce0eb5ec
        // 0x1cdee48f8, 0x1cdee490c
        // 0x1cdecc56c, 0x1cdedd85c
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? MiniPlayerTransportSpecs.compactSpecs : MiniPlayerTransportSpecs.regularSpecs // 0x1cdecc884..0x1cdecc8e4
            let selectedState = switch viewModel.center { // 0x1cdeef7c0..0x1cdeef7dc
            case .play: "play"
            case .pause: "pause"
            case .stop: "stop"
            }
            let accessibilityText = switch viewModel.center { // 0x1cdec7928..0x1cdec7a54
            case .play: Text(String(localized: "Play", bundle: .mediaCoreUI, locale: .current, comment: "Accessibility label for play button"))
            case .pause: Text(String(localized: "Pause", bundle: .mediaCoreUI, locale: .current, comment: "Accessibility label for pause button"))
            case .stop: Text(String(localized: "Stop", bundle: .mediaCoreUI, locale: .current, comment: "Accessibility label for stop button"))
            }
            let centerIsEnabled = viewModel.availabilityOverride?.center ?? true   // 0x1ce034130, 0x1ce034268
            Button(action: { controller.togglePlayback() }) {   // 0x1ce03a528, 0x1ce035770
                Rectangle().mask(alignment: .center) { // 0x1cdee1b1c
                    Image(systemName: "play.fill").hidden() // 0x1cdedf9ec
                        .overlay(alignment: .center) {
                            // 0x1cdeef728
                            MCUI.CAPackageView(packageName: "NowPlaying.PlayPauseStop", selectedState: selectedState, loggingContext: "MiniPlayer")
                        }
                }
            }
            .environment(\.font, specs.centerButtonFont(windowProperties.miniPlayerContainerSize.height))   // 0x1cdecc980, 0x1cdecca54, 0x1cdeccaa0
            .environment(\.imageScale, specs.centerButtonImageScale) // 0x1cdeccaa4..0x1cdeccb10
            // 0x1ce240724, 0x1ce240700
            .buttonStyle(NowPlayingTransportButtonStyle(scale: 1, isPressed: .constant(false))) // 0x1cdeccb18..0x1cdeccc10
            .foregroundStyle(TransportButtonColor())   // 0x1ce240700
            .transformEnvironment(\.isEnabled) {   // 0x1cdeccc48, 0x1cdecccc0, 0x1cdee48f8
                $0 = $0 && centerIsEnabled   // 0x1ce034130
            }
            .dynamicTypeSize(.large) // 0x1cdeccd28
            .accessibilityLabel(accessibilityText) // 0x1cdeccde4
            .modifier(AutomationModifier(identifier: "playbackTransportControl", attributes: []))   // 0x1cdecce20, 0x1cdecce98, 0x1e0169448, 0x1e822c0a0
        }
        // 0x1cdec7818, 0x1cdec7a6c
        // 0x1e7926bc8
    }

    // 0x1ce24074c
    #if MCUI_APPLE_INTERNAL
    struct MiniPlayerEdgeButton<A: NowPlayingController>: View {
        let configuration: any TransportButtonConfiguration   // 0x1ce249ce0
        let action: (NPVM.TransportButtonAction) -> Void
        @LazyState var isPressed: Bool
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        @Environment(NPVM.WindowProperties.self) var windowProperties
        // 0x1cdec48ec, 0x1cdedd860
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? MiniPlayerTransportSpecs.compactSpecs : MiniPlayerTransportSpecs.regularSpecs // 0x1cdec4e60..0x1cdec4ed4
            TransportButton<A>(configuration: configuration, isPressed: isPressed, action: action) // 0x1cdec4f88..0x1cdec4fec
                .aspectRatio(1, contentMode: .fit) // 0x1cdec4ff8..0x1cdec5018
                .font(specs.edgeButtonFont(configuration.image, windowProperties.miniPlayerContainerSize.height))   // 0x1cdec4f80, 0x1cdec503c, 0x1cdec50c0
                .buttonStyle(NowPlayingTransportButtonStyle(scale: 1, isPressed: $isPressed)) // 0x1cdec50e4..0x1cdec51c8
                .dynamicTypeSize(.large) // 0x1cdec5204..0x1cdec5260
                .foregroundStyle(TransportButtonColor()) // 0x1cdec52c4..0x1cdec52ec
        }
    }
    #endif

    // 0x1ce24cc0c
    struct NowPlayingMiniPlayerAccessoryLayout {
        var standard: Standard
        var large: Large

        struct Standard { // 0x1ce24cc28
            var trailing: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>
        }
        struct Large { // 0x1ce24cc44
            var leading: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>
            var metadata: Metadata
            var trailing: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>

            struct Metadata { // 0x1ce24cc60
                var trailing: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>
                var titleSuffix: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>
            }
        }
    }

    // 0x1ce24863c
    struct MiniPlayerAccessoryView<A: NowPlayingController, AccessoryModifier: ViewModifier>: View {
        var layout: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>
        var accessoryModifier: AccessoryModifier
        var itemAlignment: VerticalAlignment
        var spacing: CGFloat
        var defaultItemSize: CGFloat?
        var frameAlignment: Alignment
        @RootController<A> var controller
        @Environment(\.self) var environment: EnvironmentValues
        @Environment(\.layout) var deviceLayout: DeviceMetricsLayout?
        @Environment(\.layoutDirection) var layoutDirection: LayoutDirection
        var body: some View {
            let values = layout(environment).values.flatMap { value in // 0x1cdee09d8
                switch value {
                case .single(let id):
                    return [id]
                case .group(let ids):
                    return layoutDirection == .rightToLeft ? Array(ids.reversed()) : ids // 0x1cdedfe28..0x1cdedff00
                }
            }
            HStack(alignment: itemAlignment, spacing: spacing) { // 0x1cdec3fec
                ForEach(values, id: \.self) { id in // 0x1ce13a7b8, 0x1cdee8944, 0x1ce13d200
                    fn_1ce13d210(id)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: frameAlignment) // 0x1cdec4070
            .layoutPriority(-1) // 0x1cdec40c4
        }

        // 0x1ce13d210
        @ViewBuilder
        func fn_1ce13d210(_ id: NowPlayingMiniPlayerAccessoryID) -> some View {
            MiniPlayerAccessoryItem(id: id, accessory: self) // 0x1ce13b0d4
        }
    }
}
#endif

#if MCUI_UNREAD
// 0x1ce176ca8, 0x1ce176b00, 0x1cded78c8, 0x1cded78b0

// 0x1ce176ca8
// 0x1ce176b00
// 0x1ce176b50
// 0x1cded78b0

// 0x1ce176b00
func fn_1ce176b00(_ x0: Any, _ x1: Any, _ x2: Any, _ x3: Any, _ x8: Any) {
    // 0x1ce176b58
    _ = fn_1cded78c8(x0, x1, x2, x3)                        // 0x1cded78c8
    _ = fn_1ce176c38(x2, x3)                                // 0x1ce176c38
    // 0x1cded7c40
}
// 0x1ce176c38, 0x1ce176c3c, 0x1ce176c40
// 0x1ce176c44, 0x1ce176c48, 0x1ce176c4c, 0x1ce176c50
func fn_1ce176c38<B: ViewLookup>(_ provider: MCUI.ViewProvider<NowPlayingLookupID, B>) -> B.Lookup? {
    let lookupID = unread_1ce213860()                       // 0x1ce213860
    // 0x1ce176c54, 0x1ce176c58, 0x1ce176c5c, 0x1ce176c60
    let view = provider.view(for: lookupID)                 // 0x1cdeebf70
    // 0x1ce176c64, 0x1ce176c68, 0x1ce176c6c, 0x1ce176c70, 0x1ce176c74, 0x1ce176c78
    unread_1ce176c7c(unread_1ce176c38_x26(), provider)      // UNREAD 0x1ce176c7c
    // 0x1ce176c80, 0x1ce176c84, 0x1ce176c88
    // 0x1cded7c40
    return view
}
// UNREAD 0x1ce176c38
func unread_1ce176c38_x26() -> Any { fatalError("UNREAD 0x1ce176c38") }
// UNREAD 0x1ce176c38
func unread_1ce176c38_x24() -> Any { fatalError("UNREAD 0x1ce176c38") }
// 0x1ce213860
func unread_1ce213860() -> NowPlayingLookupID { fatalError("UNREAD 0x1ce213860") }
// UNREAD 0x1ce176c7c
func unread_1ce176c7c(_ x0: Any, _ x1: Any) { fatalError("UNREAD 0x1ce176c7c") }
// 0x1cded78c8
func fn_1cded78c8(_ environment: Any, _ flag: Any, _ keyPathArgument: Any, _ typeArgument: Any) -> AnyObject {
    // 0x1cded78b0
    let wrappedValue = unread_1d0177980(environment, flag)
    return unread_1cded78c8_offset10(wrappedValue)
}
// 0x1cded78b0
// 0x1d0177980
func unread_1d0177980(_ environment: Any, _ flag: Any) -> Any { fatalError("UNREAD 0x1d0177980") }
// UNREAD 0x1cded78c8
func unread_1cded78c8_offset10(_ wrappedValue: Any) -> AnyObject { fatalError("UNREAD 0x1cded78c8") }
// 0x1cdeebf70
func fn_1cdeebf70(_ lookupID: NowPlayingLookupID) -> some View {
    fn_1cdeea158(lookupID) // 0x1cdeea158
}
// 0x1cded7c40

#endif

#if MCUI_UNREAD
// 0x1cdeebf70, 0x1ce213860
// 0x1ce176b00

typealias Word = UInt64

// 0x1ce176b00, 0x1ce176b2c
// 0x1ce176b1c

// 0x1ce176b34, 0x1ce176b50, 0x1ce247df0, 0x1ce247000

// 0x1ce176b54, 0x1ce176b58
// 0x1cdecf620

// 0x1ce176b5c, 0x1ce176b78, 0x1ce247e00, 0x1ce247000
// 0x1ce247e00
// 0x1d013fcc0

// 0x1ce176b7c, 0x1ce176b94
// 0x1ee6ba000

// 0x1ce176b98, 0x1ce176bcc

// 0x1ce176bcc, 0x1ce176be4

// 0x1ce176be8, 0x1ce176bf4

// 0x1ce176bf8, 0x1ce176c00

// 0x1ce176c04-0x1ce176c18
// 0x1ce176c40

// 0x1ce176c1c, 0x1ce176c30
// 0x1ce176c34, 0x1ce176c38

// 0x1ce176c3c, 0x1ce176c40

// 0x1ce176c44, 0x1ce176c50
// 0x1ce213000
// 0x1ce213860

// 0x1ce176c54, 0x1ce176c64
// 0x1cdeebf70

// 0x1ce176c68, 0x1ce176c7c

// 0x1ce176c80, 0x1ce176c88
// 0x1cded7c40

// 0x1ce176c8c, 0x1ce176ca4
// 0x1cdeebf70

// 0x1d013fcd0
// 0x1cdecf620
// 0x1d013fcc0
// 0x1cdeb0c24
// 0x1e8d38a30
// 0x1cded78c8
// 0x1d0140210
// 0x1cdeebf70
// 0x1cded7c40
// 0x1ce213860
// 0x1ce176ca8
#endif

#if MCUI_UNREAD
// 0x1cdeea158

// 0x1cdeebf70
// 0x1cdeea158

// 0x1d013da80
// 0x1d013fe10
// 0x1d013dff0
// 0x1d013fcd0
#endif


#if MCUI_UNREAD
// 0x1cdff5220
// 0x1cdff50c4

// 0x1cdff5220, 0x1cdff5244

// 0x1cdff5248
func unread_1cdff5248(_ objectArgument: Any, _ objectFlag: Any) -> Never { fatalError("UNREAD 0x1cdff5248") }

// 0x1cdff5330, 0x1cdff5340
// 0x1cdee8944
// 0x1ce13a7b8

// 0x1ce13a7b8, 0x1ce13a7d8

// 0x1ce13a7dc
// 0x1ce13a814
func fn_1ce13a814(_ capturedFirst: Any, _ capturedSecond: Any) -> Any {
    // 0x1cdeee930
    // 0x1cdec5608
    // 0x1cdee709c
    // 0x1cdedf9bc
    // 0x1cdee2878
    // 0x1cdee0c74
    // 0x1cdee8944
    return unread_1ce13a814_foreach()
}
// UNREAD 0x1ce13a814
func unread_1ce13a814_foreach() -> Any { fatalError("UNREAD 0x1ce13a814") }
// 0x1cdec5608
// 0x1cdee709c
// 0x1cdedf9bc
// 0x1cdee2878
func unread_0x1cdee2878(_ request: Int, _ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdee2878") }
// 0x1cdee0c74
// 0x1cdee8944
func unread_0x1cdee8944(_ a: Any, _ b: Any, _ c: Any, _ d: Any, _ e: Any) -> Any { fatalError("UNREAD 0x1cdee8944") }

// UNREAD 0x1ce13a818
func unread_1ce13a818() -> some View { fatalError("UNREAD 0x1ce13a818") }

// 0x1ce13a8b8
func unread_1ce13a8b8() -> some View { fatalError("UNREAD 0x1ce13a8b8") }

// 0x1ce13a8c0, 0x1ce13a8f4, 0x1ee6b4000
// UNREAD 0x1ce13a8c0, 0x1ce13a8f4, 0x1ee6b4000
func unread_1ce13a8c0() -> some View { fatalError("UNREAD 0x1ce13a8c0") }

// 0x1ce13a8f8, 0x1ce13a914

// 0x1ce13a918
// UNREAD 0x1ce13a944, 0x1e790c240, 0x1ce20f0a00, 0x1cdeb0b54
// 0x1ce13a948
func fn_1ce13a948() -> some View {
    // 0x1cdebcc50
    unread_0x1cdee8944(unread_0x1cdeee7e4(), unread_0x1ce13d210())
}

// UNREAD 0x1ce13a944
func unread_1ce13a944() -> some View { fatalError("UNREAD 0x1ce13a944") }

// 0x1ce13a960
func fn_1ce13a960(_ capturedFirst: Any, _ capturedSecond: Any) -> Any {
    // 0x1ce13a964, 0x1ce13a96c, 0x1ce13a974, 0x1ce13a978
    // 0x1cdedf9bc, 0x1cdee2878, 0x1cdee0c74
    // 0x1ce13aa84, 0x1ce13aab4, 0x1ce13ab48
    // 0x1cdeee668, 0x1cdebcc50, 0x1cdeee7e4
    // 0x1ce13b0b0
    return unread_0x1cdee8944(unread_1ce13a960_data(), unread_1ce13a960_key(), unread_1ce13a960_content(), unread_1ce13a960_metadata(), unread_1ce13a960_cached())
}
// UNREAD 0x1ce13a960
func unread_1ce13a960_data() -> Any { fatalError("UNREAD 0x1ce13a960") }
// UNREAD 0x1ce13a960
func unread_1ce13a960_key() -> Any { fatalError("UNREAD 0x1ce13a960") }
// UNREAD 0x1ce13a960
func unread_1ce13a960_content() -> Any { fatalError("UNREAD 0x1ce13a960") }
// UNREAD 0x1ce13a960
func unread_1ce13a960_metadata() -> Any { fatalError("UNREAD 0x1ce13a960") }
// UNREAD 0x1ce13a960
func unread_1ce13a960_cached() -> Any { fatalError("UNREAD 0x1ce13a960") }
// 0x1ce13a964, 0x1ce13a978
// 0x1ce13a97c, 0x1ce13a9b4, 0x1cdedf9bc, 0x1cdee2878
// 0x1ce13a9b8
// 0x1ce13aa1c
// 0x1cdeee7e4

// 0x1ce13aa24, 0x1ce13aa84
// 0x1ce13aa88, 0x1ce13aab0, 0x1cdee0c74, 0x1e0107000
// 0x1ce13aab4, 0x1ce13ab48
// 0x1ce13ab4c, 0x1ce13ab6c, 0x1e010b000
// 0x1ce13ab70, 0x1ce13ab90
// 0x1ce13ab94, 0x1ce13abc4, 0x1e0107000
// 0x1ce13abc8, 0x1ce13ac08, 0x1e0106000, 0x1ce20f000
// 0x1ce13ac0c
// 0x1ce13ac8c, 0x1ce1ff000, 0x1ce20f000, 0x1e0108000
// 0x1ce13ac90, 0x1ce13ad0c, 0x1e0107000
// 0x1ce13ad10
// 0x1ce13ad98
// 0x1ce13ad9c
// 0x1ce13adf8
func fn_1ce13adf8<Item: Hashable, Content: View>(_ values: [Item], _ content: @escaping (Item) -> Content) -> some View {
    ForEach(values, id: \.self) { id in
        content(id)
    }
}
// 0x1ce13adf8, 0x1ce13ae20
// UNREAD 0x1ce13ae24, 0x1ce13ae80, 0x1e0107000, 0x1e0106000
// 0x1ce13ae84, 0x1ce13af30, 0x1e010a000
// 0x1ce13af34, 0x1ce13afcc, 0x1e790c678, 0x1e790c680, 0x1e790c898, 0x1e0108000, 0x1cdeee7e4
// UNREAD 0x1ce13afd0, 0x1ce13b030, 0x1e010a000
// 0x1e0167000
// 0x1ce13b034, 0x1ce13b060, 0x1e790c238, 0x1ce20f000, 0x1cdebcc50
// 0x1ce13b068, 0x1ce13b070, 0x1cdeee668
// 0x1ce13b070, 0x1ce13b0b0, 0x1cdee8944, 0x1ce13d210
// 0x1cdee8944
// 0x1ce13b0b4, 0x1ce13b0d0

// 0x1ce13a7b8
// 0x1cdee8944
// 0x1e8d38a30

// 0x1cdee8944

// UNREAD 0x1ce13a8f8
func unread_1ce13a8f8() {
    fatalError("UNREAD 0x1ce13a8f8")
}

// 0x1cdfff154
func fn_1cdfff154<Value>(_ storedValue: Value, isInstalled: Bool) -> Value {
    if isInstalled { return storedValue }
    fn_1cdfff204()                                          // 0x1cdfff204
    let values = EnvironmentValues()                        // 0x1cdfff2c8
    return unread_1cdfff2d8(values, storedValue)
}

// 0x1cdfff204
func fn_1cdfff204() {
    os_log(.fault, log: unread_1cdfff20c(), "Accessing Environment<\("BackgroundArtwork", privacy: .public)>'s value outside of being installed on a View. This will always read the default value and will not update.")
}

// UNREAD 0x1cdfff20c
func unread_1cdfff20c() -> OSLog {
    fatalError("UNREAD 0x1cdfff20c")
}

// UNREAD 0x1ce13ae24
func unread_0x1ce13ae24() -> some View {
    fatalError("UNREAD 0x1ce13ae24")
}

// UNREAD 0x1ce13afd0
func unread_0x1ce13afd0() {
    fatalError("UNREAD 0x1ce13afd0")
}

// UNREAD 0x1cdfff2d8
func unread_1cdfff2d8<Value>(_ values: EnvironmentValues, _ keyPath: Value) -> Value {
    fatalError("UNREAD 0x1cdfff2d8")
}
#endif
