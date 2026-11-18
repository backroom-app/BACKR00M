// Literal port of the mini player bar content of MediaCoreUI (iOS 27.0.1, 24A446). PARTIAL: see UNREAD markers.
// The file split is ours. Apple file placement is judged from descriptor addresses (types.tsv order) and is not recorded:
//  - NowPlayingView.MiniPlayerMetadataView 0x1ce23a550, .Subtitle 0x1ce23a5e4, .Title 0x1ce23a620,
//    NowPlayingMetadataViewSpecs.MiniPlayer 0x1ce23a58c : one Apple file with the metadata views (medium confidence; contiguous descriptors).
//  - NowPlayingView.MiniPlayerContentView 0x1ce23e3a4, NowPlayingMiniPlayerSpecs 0x1ce23e3e0, .CenterView 0x1ce23e464 : one Apple file (medium).
//  - NowPlayingView.TransportControlsView.MiniPlayerCenterButton 0x1ce2405d4, MiniPlayerTransportSpecs 0x1ce240618 (anonymous parent 0x1ce240610
//    = file-private), .MiniPlayerEdgeButton 0x1ce24074c : one Apple file (medium).
//  - NowPlayingView.MiniPlayerAccessoryView 0x1ce24863c : own file or with the accessory layout (low).
//  - NowPlayingMiniPlayerAccessoryLayout 0x1ce24cc0c (+ .Standard 0x1ce24cc28, .Large 0x1ce24cc44, .Large.Metadata 0x1ce24cc60): low.
//  - NowPlayingView.MiniPlayerContentView.TrackingHoverState 0x1ce24c138 : separate descriptor region from CenterView, so likely an extension in another file (low).
// MCUI.NowPlayingView does not exist yet in our files, so nested Apple types are declared at `extension MCUI` level with `// Apple: NowPlayingView.<Name>`.
import SwiftUI
import Combine
import Observation
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate
#endif

extension MCUI {
    // MARK: - NowPlayingView.MiniPlayerContentView 0x1ce23e3a4
    // Apple: NowPlayingView.MiniPlayerContentView   (generic over the controller type A; parameter name ours)
    // Fields (field descriptor order):
    //   _controller        RootController<A>                      (descriptor 0x1ce23c554; backing storage of @RootController var controller)
    //   _layout            Environment<DeviceMetrics.Layout?>     (DeviceMetrics.Layout 0x1ce238ba0; other file)
    //   _windowProperties  Environment<WindowProperties>          (0x1ce23e0cc; other file)
    //   _presentation      Environment<Presentation>              (0x1ce23854c; existing MCUI.Presentation)
    // body witness: table 0x1cdedd84c -> thunk -> body 0x1cdebdff0 (to 0x1cdebf460 retab). 0x1cdedd86c is the Body type metadata accessor, not the body.
    // bodytype:
    //   ModifiedContent<ModifiedContent<ModifiedContent<some(accessibilityElement)<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<
    //   HStack<TupleContent<Pack{Optional<ModifiedContent<ModifiedContent<LeadingView<A>, TrackingHoverState<A>>, RegisterExcludedGeometryModifier>>,
    //     ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<CenterView<A>, _PaddingLayout>, _PaddingLayout>, TrackingHoverState<A>>,
    //       _TraitWritingModifier<LayoutPriorityTraitKey>>, AccessibilityAttachmentModifier>,
    //     ModifiedContent<ModifiedContent<TrailingView<A>, TrackingHoverState<A>>, RegisterExcludedGeometryModifier>}>>,
    //   _PaddingLayout>, _PaddingLayout>, _FrameLayout>, ExpandsNowPlayingModifier<A>>, ApplyingWidthConstraints>>, AccessibilityAttachmentModifier>,
    //   AutomationModifier>, _EnvironmentKeyWritingModifier<PlayerStyle>>
    // Body, read so far (0x1cdebec60..0x1cdebf460), outside-in as modifiers apply:
    //   HStack(alignment: .center, spacing: nil) { leading?; center; trailing? }          // 0x1cdebecc4, content closure 0x1cdff6d20 (UNREAD)
    //     .padding(.leading,  specs.padding.leading)    // 0x1cdebed10..0x1cdebed2c; specs = copy of NowPlayingMiniPlayerSpecs (x28[+8] = EdgeInsets.leading)
    //     .padding(.trailing, specs.padding.trailing)   // 0x1cdebed4c..0x1cdebed6c; (x28[+0x18]). specs: see compactSpecs/regularSpecs selection below
    //     .frame(width: wp[CGSize keypath 0x1ce1f9c98].width (+0x50), height: .height (+0x58), alignment: .center)   // 0x1cdebee68..0x1cdebee9c
    //        (the same keypath 0x1ce1f9c98 is accessed twice through the Observation registrar of WindowProperties; getter 0x1cdebf4d4)
    //     .modifier(ExpandsNowPlayingModifier<A>(<controller>))   // init 0x1cdedce74 (args x0 = captured self field, x1 = type metadata); 0x1cdebeecc..0x1cdebeef4 (other file, UNREAD)
    //     .modifier(ApplyingWidthConstraints(key: keypath 0x1ce1f9a40, environment: Environment(<Observable type from 0x1cdeb0e54>), lazyState via LazyState.init(wrappedValue: closure 0x1cdeef348))) // 0x1cdebef30..0x1cdebefe0
    //        (fields at +0 keypath, +8 flag byte 0, +0x10 Environment, +0x18 flag; LazyState at field offset [meta+0x18]); applied with .modifier at 0x1cdebefe0
    //     .accessibilityElement(children: .contain)                                       // 0x1cdebf024
    //     .accessibilityLabel(String(localized: "Mini Player" /* LocalizationValue literal packed 0x1cdebf07c..0x1cdebf094 = "Mini Player" */,
    //          bundle: <MediaCoreUI bundle global 0x1e7926bc8>, locale: .current, comment: "Accessibility label for Mini Player"))   // 0x1cdebf0a0..0x1cdebf150
    //     AutomationModifier("contentView", [ "viewState=\(<byte at +0x12 of the object read through keypath 0x1ce1f9cc8, Presentation (read via Observation registrar 0x1cdebf248)>)",
    //                                         "isPlaying=\(<byte at +0xc1 of the object returned by witness [+0x28] on 0x1cded78c8(...)>) ? "true" : "false")" ])   // 0x1cdebf178..0x1cdebf398
    //        (the array is a 2-element [String] built with String.append + _print_unlocked; init 0x1cdee9428, strings packed 0x1cdebf1b0..0x1cdebf2f8; the 'true'/'false' csel at 0x1cdebf304)
    //        (presentation field and the second object UNREAD: which property they are)
    //     .environment(\.UNREAD_nowPlayingPlacement_0x1ce1f9cf0 /* keypath 0x1ce1f9cf0, getter key '__Key_nowPlayingPlacement' */, PlayerStyle case 0 = .mini)   // 0x1cdebf3bc..0x1cdebf404
    //        (strb wzr at 0x1cdebf3cc is the value; the presentation's own +0x12 byte is playerStyle, so "viewState=" prints presentation.playerStyle)
    // Modifier operand facts (field descriptors read):
    //   ApplyingWidthConstraints 0x1ce249810 { _layout: Environment<DeviceMetrics.Layout?> (keypath 0x1ce1f9a40), _windowProperties: Environment<WindowProperties>,
    //                                          __regularConstraint: LazyState<WidthConstraint> (init closure 0x1cdeef348) }   -> `.modifier(ApplyingWidthConstraints())` with default wrappers
    //   ExpandsNowPlayingModifier 0x1ce24ab7c { _tapExcludedGeometries: LazyState2<TapExcludedGeometries>, _controller: RootController<A>,
    //                                          _viewController: EnvironmentObject<NowPlayingViewControllerProxy<A>> }
    //   RegisterExcludedGeometryModifier 0x1ce24abc0 (fileprivate) { geometry: ReferenceWritableKeyPath<TapExcludedGeometries, CGRect?> (keypath 0x1ce1f9d58 for leading/trailing, see below),
    //                                          _tapExcludedGeometries: Environment<TapExcludedGeometries>, __frame: LazyState<CGRect?> }
    //   TrackingHoverState 0x1ce24c138 { key: WritableKeyPath<EnvironmentValues, Bool> (keypath 0x1ce1f9d18, getter 0x1cdf027f0), __isHovered: LazyState<Bool> }
    //   LeadingView 0x1ce23e4c0 / TrailingView 0x1ce23e428 (fileprivate) { _controller: RootController<A>, _layout: Environment<DeviceMetrics.Layout?> }
    // HStack content closure 0x1cdff6d20 -> 0x1cdff321c (3 children, read 0x1cdff37cc..0x1cdff3a88 so far):
    //   child 1 (Optional): present iff layout == nil (tag 4, 0x1cdff37f8 b.eq) or layout >= 2 (.regular/.regularExtended, 0x1cdff37fc b.hs); absent for .compact/.compactLandscape:
    //       LeadingView(_controller: <controller, built by 0x1cdebdf88>, _layout: Environment(keypath 0x1ce1f9a40 = layout key, flag 0))   // 0x1cdff3838..0x1cdff3854
    //         .modifier(TrackingHoverState(key: keypath 0x1ce1f9d18))   // 0x1cdff384c..0x1cdff38b0
    //         .modifier(RegisterExcludedGeometryModifier(geometry: keypath 0x1ce1f9d58 /* ReferenceWritableKeyPath<TapExcludedGeometries, CGRect?>, leading */))   // 0x1cdff38f4..0x1cdff3954 (init 0x1cdec6058)
    //   child 2: CenterView(<metadata = controller.viewModel[+0x58]>, ...)   // 0x1cdff39bc..0x1cdff3a00: object from 0x1cded78c8 (Environment wrappedValue), witness[+0x28] -> vm, vm+0x58 -> MiniPlayerMetadata, builder 0x1cdebfe34
    //         .padding(.leading,  specs.centerViewLeadingPadding)    // 0x1cdff3a04..0x1cdff3a54, specs+0x20
    //         .padding(.trailing, specs.centerViewTrailingPadding)   // 0x1cdff3a90..0x1cdff3af0, specs+0x28
    //         .modifier(TrackingHoverState(...))  .layoutPriority(1.0) (0x1cdff3c28)  .accessibilitySortPriority(2.0) (0x1cdff3cb0)   // order per bodytype: TrackingHoverState, LayoutPriorityTrait, AccessibilityAttachment
    //   child 3: TrailingView(_controller: <0x1cdebdf88 result>, _layout: Environment(keypath 0x1ce1f9a40))     // 0x1cdff3cf4..0x1cdff3d08
    //         .modifier(TrackingHoverState(key: keypath 0x1ce1f9d18))                                      // 0x1cdff3d1c..0x1cdff3d70
    //         .modifier(RegisterExcludedGeometryModifier(geometry: keypath 0x1ce1f9d78 /* trailing */))    // 0x1cdff3db0..0x1cdff3dec
    //   child 2's TrackingHoverState key is keypath 0x1ce1f9d18 as well (0x1cdff3b38). The closure then assembles the Optional<child1>/child2/child3 TupleContent.
    // Gate MCUI_NEEDS_MCUI: types owned by other MCUI files that do not exist yet (RootController, WindowProperties, LeadingView, TrailingView,
    // ExpandsNowPlayingModifier, ApplyingWidthConstraints, AutomationModifier, RegisterExcludedGeometryModifier, TapExcludedGeometries, Artwork,
    // CenterAccessories, TimeControl, EnvironmentValues.layout / .nowPlayingPlacement keypaths). Gate MCUI_NEEDS_NPVM: NPVM.MiniPlayerMetadata.
    // Gate MCUI_APPLE_INTERNAL: SwiftUI.LazyState (used by TrackingHoverState, which the body applies).
    #if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
    struct MiniPlayerContentView<A: NowPlayingController>: View {                                        // 0x1ce23e3a4
        @RootController<A> var controller                                          // descriptor 0x1ce23c554
        @Environment(\.layout) var layout: DeviceMetricsLayout?                    // keypath 0x1ce1f9a40
        @Environment(NPVM.WindowProperties.self) var windowProperties                   // 0x1ce23e0cc
        @Environment(Presentation.self) var presentation                           // 0x1ce23854c

        // 0x1cdebdff0 (witness thunk 0x1cdedd84c)
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)   // (1 << layout) & 0x13, 0x1cdebec40..0x1cdebeca4
                ? NowPlayingMiniPlayerSpecs.compactSpecs : NowPlayingMiniPlayerSpecs.regularSpecs
            HStack(alignment: .center, spacing: nil) {                             // 0x1cdebecc4, closure 0x1cdff6d20 -> 0x1cdff321c
                if layout == nil || layout == .regular || layout == .regularExtended {   // 0x1cdff37f8 / 0x1cdff37fc
                    LeadingView(controller: controller)                            // 0x1cdff3838
                        .modifier(TrackingHoverState(key: \.UNREAD_0x1ce1f9d18))   // 0x1cdff384c
                        .modifier(RegisterExcludedGeometryModifier(geometry: \TapExcludedGeometries.UNREAD_0x1ce1f9d58))   // 0x1cdff38f4
                }
                CenterView(viewModel: controller.viewModel.UNREAD_miniPlayerMetadata_at_0x58)   // 0x1cdff39bc
                    .padding(.leading, specs.centerViewLeadingPadding)             // 0x1cdff3a04
                    .padding(.trailing, specs.centerViewTrailingPadding)           // 0x1cdff3a90
                    .modifier(TrackingHoverState(key: \.UNREAD_0x1ce1f9d18))    // 0x1cdff3b38
                    .layoutPriority(1.0)                                           // 0x1cdff3c28
                    .accessibilitySortPriority(2.0)                                // 0x1cdff3cb0
                TrailingView(controller: controller)                               // 0x1cdff3cf4
                    .modifier(TrackingHoverState(key: \.UNREAD_0x1ce1f9d18))    // 0x1cdff3d1c
                    .modifier(RegisterExcludedGeometryModifier(geometry: \TapExcludedGeometries.UNREAD_0x1ce1f9d78))   // 0x1cdff3db0
            }
            .padding(.leading, specs.padding.leading)                              // 0x1cdebed10
            .padding(.trailing, specs.padding.trailing)                            // 0x1cdebed4c
            .frame(width: windowProperties.miniPlayerContainerSize.width,          // keypath 0x1ce1f9c98 (CGSize at +0x50/+0x58; name by field order, offset not re-verified)
                   height: windowProperties.miniPlayerContainerSize.height, alignment: .center)   // 0x1cdebee68..0x1cdebee9c
            .modifier(ExpandsNowPlayingModifier(controller: controller))           // 0x1cdebeecc
            .modifier(ApplyingWidthConstraints())                                  // 0x1cdebef30..0x1cdebefe0
            .accessibilityElement(children: .contain)                              // 0x1cdebf024
            .accessibilityLabel(String(localized: "Mini Player", bundle: .mediaCoreUI /* global 0x1e7926bc8 */, locale: .current,
                                       comment: "Accessibility label for Mini Player"))   // 0x1cdebf0a0..0x1cdebf150
            .modifier(AutomationModifier("contentView", [
                "viewState=\(presentation.playerStyle)",                           // 0x1cdebf248 (byte +0x12)
                "isPlaying=\(controller.viewModel.UNREAD_object_0x1cded78c8.isPlaying ? "true" : "false")"   // 0x1cdebf304
            ]))                                                                    // 0x1cdebf178..0x1cdebf398
            .environment(\.UNREAD_nowPlayingPlacement_0x1ce1f9cf0, PlayerStyle.mini)                  // keypath 0x1ce1f9cf0, strb wzr 0x1cdebf3cc
        }
    }
    #endif
}

extension MCUI {
    // MARK: - NowPlayingMiniPlayerSpecs 0x1ce23e3e0 (struct, Apple: NowPlayingMiniPlayerSpecs)
    // Field descriptor order = memory order (offsets confirmed by the static initializers' stores): padding +0x00 (EdgeInsets, 32 bytes),
    // centerViewLeadingPadding +0x20, centerViewTrailingPadding +0x28, artworkMaxHeight +0x30, artworkMetadataSpacing +0x38,
    // leadingAccessorySize +0x40, leadingAccessoryFont +0x48 (Font?), trailingAccessorySize +0x50, trailingAccessoryScale +0x58,
    // trailingAccessorySpacing +0x60, trailingAccessoryFont +0x68.
    // Two global instances (swift_once, token 0x1e790e698 / 0x1e6362280). Their Swift names are not recorded by us; the names below are ours.
    // MiniPlayerContentView.body picks one from the Environment layout (DeviceMetrics.Layout?) at 0x1cdebec40..0x1cdebeca4:
    //   (1 << layout) & 0x13 != 0, i.e. layout in {0, 1, 4} = compact, compactLandscape, nil (Optional nil tag = 4)  -> `compactSpecs`
    //   else regular, regularExtended -> `regularSpecs`
    // (the layout enum case order matches MCUI.DeviceMetricsLayout in MCUIArtwork.swift: compact, compactLandscape, regular, regularExtended).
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

        // initializer 0x1cdff6b94 (global 0x1e7926830)
        static let compactSpecs = NowPlayingMiniPlayerSpecs(
            padding: EdgeInsets(top: 9, leading: 16, bottom: 8, trailing: 20),   // consts 0x1ce1f99f0 (9,16), 0x1ce1f9a00 (8,20)
            centerViewLeadingPadding: 0,                                          // xzr 0x1cdff6cac
            centerViewTrailingPadding: 0,
            artworkMaxHeight: 30,                                                 // const 0x1ce1f9a10 (30, 8)
            artworkMetadataSpacing: 8,
            leadingAccessorySize: 0,                                              // xzr 0x1cdff6cbc
            leadingAccessoryFont: nil,
            trailingAccessorySize: 32,                                            // 0x4040000000000000 at 0x1cdff6cc0
            trailingAccessoryScale: .medium,                                      // Image.Scale.medium (GOT 0x1e010ac20)
            trailingAccessorySpacing: 12,                                         // 0x4028000000000000
            trailingAccessoryFont: Font.body.weight(.semibold))                   // 0x1cdff6c7c..0x1cdff6c8c

        // initializer 0x1cdff6d2c (global 0x1e6378328)
        static let regularSpecs = NowPlayingMiniPlayerSpecs(
            padding: EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8),      // fmov 8.0 x4, stp q0,q0 0x1cdff6e48
            centerViewLeadingPadding: 10,                                         // const 0x1ce1f9a20 (10, 0)
            centerViewTrailingPadding: 0,
            artworkMaxHeight: 40,                                                 // const 0x1ce1f9a30 (40, 10)
            artworkMetadataSpacing: 10,
            leadingAccessorySize: 48,                                             // 0x4048000000000000 stored at +0x40
            leadingAccessoryFont: Font.subheadline.bold(),                        // 0x1cdff6dec..0x1cdff6df4, stored +0x48
            trailingAccessorySize: 48,                                            // str 0x1cdff6e68
            trailingAccessoryScale: .large,                                       // Image.Scale.large (GOT 0x1e010ac08)
            trailingAccessorySpacing: 6,                                          // 0x4018000000000000
            trailingAccessoryFont: Font.body.weight(.semibold))                   // 0x1cdff6e28..0x1cdff6e38
    }
}

extension MCUI {
    // MARK: - NowPlayingView.MiniPlayerContentView.CenterView 0x1ce23e464 (Apple: nested in MiniPlayerContentView)
    // Fields: _viewModel ObservedObject<NowPlayingViewModel.MiniPlayerMetadata> (0x1ce23a260), _timeControl Environment<TimeControl> (0x1ce247ef0),
    //         _layout Environment<DeviceMetrics.Layout?>, _width Environment<NowPlayingMiniPlayerAccessoryLayout.WidthConstraint> (0x1ce2497b4)
    // bodytype:
    //   ModifiedContent<some(accessibilityElement)<ModifiedContent<ModifiedContent<HStack<TupleContent<Pack{ModifiedContent<Artwork<A>, AccessibilityAttachmentModifier>,
    //     _ConditionalContent<HStack<TupleContent<Pack{ModifiedContent<ModifiedContent<ModifiedContent<MiniPlayerMetadataView<A>, AccessibilityAttachmentModifier>, _GeometryGroupEffect>, _FlexFrameLayout>,
    //       Spacer, Optional<CenterAccessories<A>>}>>, Spacer>}>>, _PaddingLayout>, _PaddingLayout>>, AutomationModifier>
    // body witness: 0x1cdff59ac -> body 0x1cdff40ec (to 0x1cdff4ac8 retab).
    // Body read so far (0x1cdff46f0..0x1cdff490c):
    //   specs = (layout in {0,1,nil}) ? NowPlayingMiniPlayerSpecs.compactSpecs : .regularSpecs      // same selection as MiniPlayerContentView, 0x1cdff4770..0x1cdff47d4
    //   width = self._width.wrappedValue (0x1ce0006f4 on the Environment at self+0x30)               // 0x1cdff47d8..0x1cdff47e4
    //   showsAccessories = (layout == nil || layout >= .regular)                                    // 0x1cdff47f4..0x1cdff4820 (tag 4 or >= 2 -> true)
    //   HStack(alignment: .center, spacing: specs.artworkMetadataSpacing) { <closure 0x1cdff734c capturing self, specs, width, showsAccessories> }   // 0x1cdff483c..0x1cdff486c (specs+0x38)
    //     .padding(.top,    specs.padding.top)       // 0x1cdff4870..0x1cdff4888 (specs+0x00)
    //     .padding(.bottom, specs.padding.bottom)    // 0x1cdff48a8..0x1cdff48c8 (specs+0x10)
    //     .accessibilityElement(children: .contain)  // 0x1cdff48f0..0x1cdff490c
    // CenterView HStack content closure: thunk 0x1cdff734c -> closure 0x1cdff4b0c (args: x0/x1 captured self pointers, w2 = showsAccessories Bool, x3/x4 = A + witness; x8 = result)
    //   Artwork<A>(...)  .accessibilitySortPriority(3.0)          // builder 0x1cdff5220 (call 0x1cdff4fe4), sort priority 0x1cdff500c
    //   _ConditionalContent<HStack<...>, Spacer>                  // first-branch tag stored 0x1cdff50c4 (swift_storeEnumTagMultiPayload w2=0); the *condition* is UNREAD (no branch in this closure;
    //                                                              the Bool w2 is forwarded into the inner closure: strb at 0x1cdff505c)
    //     first branch: HStack(alignment: .center, spacing: nil) { <closure 0x1cdff7364 capturing w2 flag> }   // 0x1cdff5060..0x1cdff5090
    //       inner bodytype: MiniPlayerMetadataView<A>.accessibility.._GeometryGroupEffect._FlexFrameLayout, Spacer, Optional<CenterAccessories<A>>
    //       Inner closure 0x1cdff5344 (thunk 0x1cdff7364; args x0 = self copy, x1 = specs copy, w2 = showsAccessories, x3/x4 = A + witness), read in full:
    //         MiniPlayerMetadataView<A>(<viewModel = self+8, builder 0x1cdee1dfc>)     // 0x1cdff5634
    //           .accessibilitySortPriority(2.0)                                         // 0x1cdff5658..0x1cdff566c
    //           .modifier(_GeometryGroupEffect)                                         // 0x1cdff5734 (call 0x1cdf7210c); bodytype shows _GeometryGroupEffect
    //           .frame(minWidth: nil, idealWidth: nil, maxWidth: nil, minHeight: nil, idealHeight: nil, maxHeight: specs.artworkMaxHeight, alignment: .center)   // 0x1cdff57bc..0x1cdff57e0; maxHeight = [specs+0x30]
    //         Spacer()   // minLength nil (xzr + flag 1 stored 0x1cdff58b8..0x1cdff58c0)
    //         if showsAccessories { CenterAccessories<A>(_controller: <0x1cdebdf88>, _layout: Environment(keypath 0x1ce1f9a40)) }   // flag test 0x1cdff5818 (cmp w8,#1); build 0x1cdff5830..0x1cdff5844
    //     second branch: Spacer                                                                       // UNREAD (not emitted in this closure; no condition test found in 0x1cdff4b0c)
    //   (Artwork 0x? and CenterAccessories<A> are other Apple types, not ported here.)
    //     AutomationModifier("metadataRegion", ["state=\(<viewModel.contentState>)"])          // 0x1cdff4954..0x1cdff4a6c, init 0x1cdee9428; 1-element [String]
    //        contentState = byte at viewModel+0x10 (NowPlayingViewModel.MiniPlayerMetadata.ContentState 0x1ce23a3d8, accessed under swift_beginAccess):
    //        0 -> "empty", 1 -> "loading", otherwise -> "populated"      // 0x1cdff49a0..0x1cdff49f0
}

#if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
extension MCUI.MiniPlayerContentView {
    // CenterView 0x1ce23e464
    struct CenterView: View {
        @ObservedObject var viewModel: NPVM.MiniPlayerMetadata                      // descriptor 0x1ce23a260
        @Environment(TimeControl.self) var timeControl                              // 0x1ce247ef0
        @Environment(\.layout) var layout: MCUI.DeviceMetricsLayout?                // keypath 0x1ce1f9a40
        @Environment(\.UNREAD_width_key) var width: MCUI.NowPlayingMiniPlayerAccessoryLayoutWidthConstraint   // 0x1ce2497b4; key UNREAD

        // 0x1cdff40ec (witness 0x1cdff59ac)
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)   // 0x1cdff4770..0x1cdff47d4
                ? MCUI.NowPlayingMiniPlayerSpecs.compactSpecs : MCUI.NowPlayingMiniPlayerSpecs.regularSpecs
            let width = self.width                                                  // 0x1cdff47d8
            let showsAccessories = layout == nil || layout == .regular || layout == .regularExtended   // 0x1cdff47f4..0x1cdff4820
            HStack(alignment: .center, spacing: specs.artworkMetadataSpacing) {     // 0x1cdff483c
                Artwork<A>(UNREAD_0x1cdff5220)                                      // builder 0x1cdff5220
                    .accessibilitySortPriority(3.0)                                 // 0x1cdff500c
                if true {                                                           // tag 0 stored unconditionally 0x1cdff50c4; original condition folded (UNREAD)
                    HStack(alignment: .center, spacing: nil) {                      // 0x1cdff5060
                        MiniPlayerMetadataView<A>(viewModel: viewModel)             // 0x1cdff5634
                            .accessibilitySortPriority(2.0)                         // 0x1cdff5658
                            ._geometryGroup()                                       // _GeometryGroupEffect 0x1cdff5734
                            .frame(minWidth: nil, idealWidth: nil, maxWidth: nil, minHeight: nil, idealHeight: nil,
                                   maxHeight: specs.artworkMaxHeight, alignment: .center)   // 0x1cdff57bc..0x1cdff57e0
                        Spacer(minLength: nil)                                      // 0x1cdff58b8
                        if showsAccessories {                                       // 0x1cdff5818
                            CenterAccessories<A>(controller: UNREAD_0x1cdebdf88)    // 0x1cdff5830
                        }
                    }
                } else {
                    Spacer(minLength: nil)                                          // second branch per bodytype
                }
            }
            .padding(.top, specs.padding.top)                                       // 0x1cdff4870
            .padding(.bottom, specs.padding.bottom)                                 // 0x1cdff48a8
            .accessibilityElement(children: .contain)                               // 0x1cdff48f0
            .modifier(AutomationModifier("metadataRegion", ["state=\(viewModel.contentState)"]))   // 0x1cdff4954..0x1cdff4a6c; empty/loading/populated
        }
    }

    // TrackingHoverState 0x1ce24c138 (SwiftUI.LazyState $s7SwiftUI9LazyStateVMn)
    struct TrackingHoverState: ViewModifier {
        var key: WritableKeyPath<EnvironmentValues, Bool>
        @LazyState var isHovered = false                                            // init 0x1cdee8cd0 (LazyState(wrappedValue: false) 0x1ce1b1dbc)
        // body(content:) 0x1cdebff44 (witness 0x1cdee337c)
        func body(content: Content) -> some View {
            content
                .environment(key, isHovered)                                        // 0x1cdec00c8 / 0x1cdec010c
                .onHover { isHovered = $0 }                                         // closure 0x1ce1b220c, 0x1cdec01f8
        }
    }
}
#endif

extension MCUI {
    // MARK: - MiniPlayerTransportSpecs 0x1ce240618 (fileprivate struct, anonymous parent 0x1ce240610), NowPlayingPlatformSpec
    // Fields: centerButtonFont (CGFloat) -> Font, centerButtonImageScale Image.Scale, edgeButtonFont (TransportButtonImage, CGFloat) -> Font.
    // Two global instances (names ours), chosen by layout exactly like NowPlayingMiniPlayerSpecs ((1 << layout) & 0x13: compact, compactLandscape, nil -> compact)
    // in MiniPlayerCenterButton.body 0x1cdecc884..0x1cdecc8e4: compact = once 0x1ce036364 / global 0x1e790eb48, regular = once 0x1ce036598 / global 0x1e79080d8.
    fileprivate struct MiniPlayerTransportSpecs {
        var centerButtonFont: (CGFloat) -> Font
        var centerButtonImageScale: Image.Scale
        var edgeButtonFont: (TransportButtonImage, CGFloat) -> Font

        // initializer 0x1ce036364. Closures are the shared thunk 0x1ce03a7ac that returns its captured Font (ignores its arguments).
        nonisolated(unsafe) static let compactSpecs = MiniPlayerTransportSpecs(
            centerButtonFont: { [font = Font.body.weight(.bold)] _ in font },       // 0x1ce03647c..0x1ce036490, stored 0x1ce036538 (disc 0x3a77)
            centerButtonImageScale: .medium,                                          // GOT 0x1e010ac20 (Image.Scale.medium)
            edgeButtonFont: { [font = Font.system(size: 18, weight: .bold, design: nil)] _, _ in font })   // 0x1ce0364c0..0x1ce036510, stored 0x1ce036574 (disc 0x233b)

        // initializer 0x1ce036598
        nonisolated(unsafe) static let regularSpecs = MiniPlayerTransportSpecs(
            centerButtonFont: { size in Font.system(size: size < 56 ? 19 : 26, weight: .bold, design: nil) },   // closure 0x1ce03665c: fcmp d8,#56; fcsel mi -> 19 else 26
            centerButtonImageScale: .large,                                           // GOT 0x1e010ac08 (Image.Scale.large)
            edgeButtonFont: { image, size in                                          // closure 0x1ce036768: fcmp size,#56; ccmp tag(+0x20),#1 ... fcsel eq -> 14 else 19
                var isPackage = false
                if case .package = image { isPackage = true }                          // tag byte +0x20 == 1 is the 2nd case (`package`)
                return Font.system(size: (size < 56 && isPackage) ? 14 : 19, weight: .bold, design: nil)
            })
    }

    // MARK: - TransportButtonImage 0x1ce249d54 (enum, field-record order: symbol, package, lookup; tag byte follows a 0x20-byte payload)
    enum TransportButtonImage {
        case symbol(String)
        case package(String, axLabel: String)       // record type "SS_SS7axLabelt"
        case lookup(NowPlayingLookupID)
    }
    // MARK: - NowPlayingLookupID 0x1ce24ccb4 (struct { id: ID }), .ID 0x1ce24cd18 (enum internal(String), external(String))
    struct NowPlayingLookupID: Hashable {                                  // Hashable/Equatable per allconf (== 0x1cdeedc80)
        enum ID: Hashable {                                                  // Hashable/Equatable per allconf; also CustomDebugStringConvertible (debugDescription UNREAD)
            case `internal`(String), external(String)
            // debugDescription: UNREAD
        }
        var id: ID
    }
    // MARK: - NowPlayingMiniPlayerAccessoryLayout.WidthConstraint 0x1ce2497b4 (struct { value: Value }), .Value 0x1ce2497d0. Name ours (flattened).
    struct NowPlayingMiniPlayerAccessoryLayoutWidthConstraint {
        enum Value { case small, medium, unconstrained }
        var value: Value
    }
}


// MARK: - FRAME of the remaining types (stored properties in Apple's field-descriptor order; bodies UNREAD unless noted)
// Wrapper/type names shown as `UNREAD_` where the field descriptor's type is a symbolic reference we have not resolved.
#if MCUI_NEEDS_MCUI
extension MCUI {
    // NowPlayingView.MiniPlayerMetadataView 0x1ce23a550 (generic over controller A)
    struct MiniPlayerMetadataView<A: NowPlayingController>: View {
        @ObservedObject var viewModel: NPVM.MiniPlayerMetadata                      // _viewModel
        @RootController<A> var controller                                           // _controller
        @EnvironmentObject var routeObserver: NowPlayingRouteObserver               // _routeObserver (EnvironmentObject<NowPlayingRouteObserver> 0x1ce246b58); class in another file
        @Environment(NPVM.Presentation.self) var presentation                       // _presentation (Environment<Presentation>)
        @EnvironmentObject var lifecycle: NPVM.Lifecycle                            // _lifecycle (EnvironmentObject<NowPlayingViewModel.Lifecycle>); our NPVM.Lifecycle is @Observable, Apple reads it through the Observation registrar (0x1cdee8110)
        @Environment(\.layout) var layout: DeviceMetricsLayout?                     // _layout
        @Environment(NPVM.WindowProperties.self) var windowProperties                    // _windowProperties
        // bodytype: some(dynamicTypeSize)<some(onChange)<ModifiedContent<ModifiedContent<ModifiedContent<VStack<TupleContent<Pack{Optional<ModifiedContent<ModifiedContent<Text,
        //   _EnvironmentKeyWritingModifier<Optional<Int>>>, AutomationModifier>>, MiniPlayerMetadataView.Title<A>, Optional<MiniPlayerMetadataView.Subtitle<A>>}>>,
        //   CoordinatedMarquees>, MarqueeFeatheringModifier>, _EnvironmentKeyWritingModifier<Sh<HorizontalEdge>>>, NowPlayingViewModel.PlayerStyle>, PartialRangeThrough<DynamicTypeSize>>
        // body: witness thunk 0x1cdf778f4 -> 0x1cdee79b0. Specs selection 0x1cdee7f94..0x1cdee7fe8 (same as Title: compact/compactLandscape/nil -> compactSpecs).
        // VStack content closure thunk 0x1cdf7e4b8 -> 0x1cdf76e80 (args: self, specs, Bool flag below).
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? NowPlayingMetadataViewSpecsMiniPlayer.compactSpecs : NowPlayingMetadataViewSpecsMiniPlayer.regularSpecs
            // flag captured by the VStack content (strb w21 at 0x1cdee8194 -> closure byte +0x30): viewModel.canMarquee (+0x3a, 0x1cdee8088) and
            // lifecycle.transitionPhase (+0x10, keypath 0x1ce1f0a40, Observation access 0x1cdee8110) is .collapsed (5, 0x1cdee811c) or .expanding (0, 0x1cdee8168)
            let marqueeFlag = viewModel.canMarquee && (lifecycle.transitionPhase == .collapsed || lifecycle.transitionPhase == .expanding)
            VStack(alignment: .leading, spacing: specs.titleSubtitleSpacing) {      // 0x1cdee81c4 (w2 = 0: spacing not nil; d = specs+0)
                // closure 0x1cdf76e80
                if let route = routeObserver.route, !route.isDeviceRoute {          // Published keypaths 0x1ce1f0ab0 (MPAVRoute?) / 0x1ce1f0ad8; -[MPAVRoute isDeviceRoute] 0x1cdf76f14, tbz -> shown iff not a device route
                    Text(route.routeName)                                           // -[MPAVRoute routeName] 0x1cdf76f3c (bridged to String) ; Text.init 0x1cdf76f7c
                        .font(specs.eyebrow.font)                                   // 0x1cdf76fa8; specs+0x08
                        .foregroundStyle(specs.eyebrow.style)                       // 0x1cdf77010; specs+0x10
                        .environment(\.lineLimit, 1)                                // keypath 0x1ce1f0b28 (_EnvironmentKeyWritingModifier<Int?>) value 1 (0x1cdf770c4..0x1cdf770cc)
                        .modifier(AutomationModifier(identifier: "route", attributes: []))   // smol "route" 0x1cdf770d0
                }
                MiniPlayerMetadataViewTitle(text: viewModel.title,                  // 0x1cdf7710c (viewModel+0x18)
                                            canMarquee: marqueeFlag,                // w25 & 1, 0x1cdf7711c
                                            interaction: NPVM.MetadataInteraction(value: .none),   // strb 2, 0x1cdf77128
                                            controller: controller)                 // 0x1cdf77134 (0x1cdebdf88)
                if (routeObserver.route == nil || routeObserver.route!.isDeviceRoute),   // cbz x19 0x1cdf771a8 / isDeviceRoute 0x1cdf771b0 / cbz w20 0x1cdf771bc
                   let subtitle = viewModel.subtitle {                              // viewModel+0x28, tag +0x38 (<= 0xfd = non-nil, 0x1cdf771d8)
                    MiniPlayerMetadataViewSubtitle(subtitle: subtitle,              // 0x1cdf771fc
                                                   canMarquee: marqueeFlag,         // 0x1cdf77210 (flag << 8)
                                                   isInteractive: false,            // strb wzr 0x1cdf773b0
                                                   controller: controller)          // 0x1cdf77228
                }
            }
            .mcui.coordinatedMarquees()                                             // 0x1cdee82d4
            .mcui.marqueeFeathering(.trailing, specs.marqueeTrailingFeathering)     // 0x1cdee835c (w0 = 1 = HorizontalEdge.trailing; specs+0x38; w2 = 0 not nil)
            .environment(\.UNREAD_boundsRestrictedEdges_0x1ce1f0550, [.trailing])   // keypath 0x1ce1f0550 (Set<HorizontalEdge>, getter 0x1cdee8774; name not found), static array 0x1ee6a0730 = [1] (.trailing)
            .onChange(of: presentation.playerStyle, initial: true) { _, _ in        // keypath 0x1ce1f0598 (getter 0x1cdee877c) -> Presentation.playerStyle (+0x12); initial = 1 at 0x1cdee8514; closure thunk 0x1cdf7e4c8 -> 0x1cdf775e0
                let isMini = presentation.playerStyle == .mini                      // cmp w26,#0 ; cset eq, 0x1cdf77700
                viewModel.canMarquee = isMini                                       // helper 0x1ce12b064 with \MiniPlayerMetadata.canMarquee (0x1ce1f0a68) / \.$canMarquee (0x1ce1f0a90)
                MCUI.nowPlayingLogger.log("Mini player marquee \(isMini ? "enabled" : "disabled", privacy: .public)")   // os_log default "Mini player marquee %{public}s" 0x1cdf77838; Logger global 0x1e79267a0 (once 0x1e790d268), name not found
            }
            .dynamicTypeSize(...DynamicTypeSize.large)                              // GOT 0x1e01074b8 = .large; 0x1cdee8678
        }
    }

    // NowPlayingView.MiniPlayerMetadataView.Title 0x1ce23a620
    struct MiniPlayerMetadataViewTitle<A: NowPlayingController>: View {
        let text: String
        let canMarquee: Bool
        let interaction: NPVM.MetadataInteraction                                   // NowPlayingMetadataConfiguration.Interaction 0x1ce2391fc; byte at +0x11
        @RootController<A> var controller
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        @Environment(\.UNREAD_width_key) var width: NowPlayingMiniPlayerAccessoryLayoutWidthConstraint
        // bodytype: HStack<ModifiedContent<ModifiedContent<ModifiedContent<ModifiedContent<Marquee<ModifiedContent<ModifiedContent<some(dynamicTypeSize)<ModifiedContent<ModifiedContent<Text,
        //   _EnvironmentKeyWritingModifier<Optional<Int>>>, AutomationModifier>, PartialRangeThrough<DynamicTypeSize>>, MetadataInteractionModifier<A>>, _ContentShapeModifier<Rectangle>>>,
        //   _EnvironmentKeyWritingModifier<Optional<Font>>>, AccessibilityAttachmentModifier>, _EnvironmentKeyWritingModifier<MarqueeAnimationDirection>>, _TraitWritingModifier<LayoutPriorityTraitKey>>>
        // body: witness thunk 0x1cdf78cb4 -> 0x1cdf778f8. Layout selection (1 << layout) & 0x13 -> NowPlayingMetadataViewSpecsMiniPlayer.compactSpecs (global 0x1e79267f0,
        //   once 0x1e790e538) else .regularSpecs (global 0x1e6378180, once 0x1e635ff68), 0x1cdf77954..0x1cdf779a8; self.width is not read by the body.
        // HStack content closure thunk 0x1cdf7eb70 -> 0x1cdf77e30; Marquee content closure thunk 0x1cdf7eb7c -> 0x1cdf7864c.
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)   // 0x1cdf77954..0x1cdf7996c
                ? NowPlayingMetadataViewSpecsMiniPlayer.compactSpecs : NowPlayingMetadataViewSpecsMiniPlayer.regularSpecs
            HStack(alignment: .center, spacing: nil) {                              // 0x1cdf77dc0
                Marquee(isActive: true,                                             // w5 = 1 at 0x1cdf7837c
                        configuration: MarqueeConfiguration(spacing: 20, rate: 30, delay: 3,   // d0/d1/d2 0x1cdf78354..0x1cdf7835c
                                                            isAnimating: canMarquee,             // w0 = [self+0x10] 0x1cdf78308
                                                            preferredFrameRateRange: nil,        // x1 = 0, x2 = 0x100000000 (isNil flag)
                                                            loggingContext: "MiniPlayer-Title")) {   // 0x1cdf782f8
                    Text(text)                                                      // 0x1cdf7885c (Text.init<S: StringProtocol>)
                        .font(specs.title.font)                                     // 0x1cdf78884; specs+0x18
                        .foregroundStyle(specs.title.style)                         // 0x1cdf788e8; specs+0x20 (AnyShapeStyle)
                        .environment(\.lineLimit, 1)                                // _EnvironmentKeyWritingModifier<Int?> keypath 0x1ce1f0af8 value 1 (stur 1 at 0x1cdf7894c)
                        .modifier(AutomationModifier(identifier: "title", attributes: []))   // fields written inline 0x1cdf78954..0x1cdf78974 (identifier "title", [], @Environment keypath 0x1ce1f06b8 = placement)
                        .dynamicTypeSize(...DynamicTypeSize.large)                  // GOT 0x1e01074b8 = DynamicTypeSize.large; 0x1cdf78ad8
                        .modifier(MetadataInteractionModifier<A>(transform: {       // init 0x1cdf55590 (stores the Transform byte); byte computed 0x1cdf78b38..0x1cdf78b54:
                            switch interaction.value {                              //   Interaction byte (+0x11): 1 (button(splitAction)) -> 0, 2 (none) -> 3, 0 (button(singleAction)) -> 2
                            case .button(let button): return button.value == .splitAction ? .button(source: .title) : .button(source: nil)
                            case .none: return .none
                            }
                        }()))
                        .contentShape(Rectangle())                                  // 0x1cdf78c6c
                }
                .font(specs.title.font)                                             // 0x1cdf783bc (View.font(Font?) -> _EnvironmentKeyWritingModifier<Optional<Font>>); specs+0x18
                .accessibilityLabel(text)                                           // 0x1cdf78468 (StringProtocol overload)
                .accessibilityRespondsToUserInteraction(true)                       // 0x1cdf784ac
                .mcui.marqueeAnimationDirection(text.isNaturallyRTL ? .right : .left)   // -[NSString isNaturallyRTL] on text bridged 0x1cdf78560..0x1cdf78574 (byte 0/1 = left/right, field-record order); 0x1cdf78598
                .layoutPriority(1.0)                                                // 0x1cdf78608
            }
        }
    }

    // NowPlayingView.MiniPlayerMetadataView.Subtitle 0x1ce23a5e4
    struct MiniPlayerMetadataViewSubtitle<A: NowPlayingController>: View {
        let subtitle: NPVM.MiniPlayerSubtitleValueResolved                          // MiniPlayerSubtitle.Value.Resolved 0x1ce23a34c
        let canMarquee: Bool
        let isInteractive: Bool
        @RootController<A> var controller
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        // bodytype tool crashes on this type (IndexError in bodytype.py); body read directly.
        // body: witness thunk 0x1cdf7a3c8 -> 0x1cdf78cb8. Specs selected like Title (0x1cdf79200..0x1cdf7928c; swift_once 0x1e790e538 / 0x1e635ff68).
        // Group content closure thunk 0x1cdf7ebdc -> 0x1cdf796f8 (switch on `subtitle`); Marquee content closure thunk 0x1cdf7ec20 -> 0x1cdf79f44.
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)   // 0x1cdf79200..0x1cdf79264
                ? NowPlayingMetadataViewSpecsMiniPlayer.compactSpecs : NowPlayingMetadataViewSpecsMiniPlayer.regularSpecs
            Group {                                                                 // 0x1cdf7932c (Group.init(content:))
                switch subtitle {                                                   // tag byte (+0x10) sign bit: 0x1cdf79c5c tbnz
                case .text(let text):
                    Marquee(isActive: true,                                         // w5 = 1 at 0x1cdf79d10
                            configuration: MarqueeConfiguration(spacing: 20, rate: 30, delay: 3,   // 0x1cdf79ce0..0x1cdf79ce8
                                                                isAnimating: canMarquee,             // [self+0x11] 0x1cdf79c68 -> w0
                                                                preferredFrameRateRange: nil,        // x1 = 0, x2 = 0x100000000
                                                                loggingContext: "MiniPlayer-Subtitle")) {   // 0x1cdf79c70, length 0x13
                        Text(text)                                                  // 0x1cdf7a118 (Text.init<S: StringProtocol>)
                            .dynamicTypeSize(...DynamicTypeSize.large)              // GOT 0x1e01074b8 = DynamicTypeSize.large; 0x1cdf7a240
                            .modifier(MetadataInteractionModifier<A>(transform: isInteractive ? .button(source: .subtitle) : .none))   // byte = isInteractive(+0x12) ? 1 : 3, 0x1cdf7a274..0x1cdf7a280; init 0x1cdf55590
                            .contentShape(Rectangle())                              // 0x1cdf7a384
                    }
                    .mcui.marqueeAnimationDirection(text.isNaturallyRTL ? .right : .left)   // 0x1cdf79d6c..0x1cdf79da8
                case .customView(let id):                                           // branch 0x1cdf79e04..0x1cdf79f20
                    UNREAD_customView_0x1cdf79e04(id)                               // controller (+0x18) -> 0x1cded78c8 -> witness[+0x30] ... 0x1cded7c40(id) -> witness[+0x20]; UNREAD
                }
            }
            .font(specs.subtitle.font)                                              // 0x1cdf79480; specs+0x28 (global+8 + 0x20)
            .foregroundStyle(specs.subtitle.style)                                  // 0x1cdf7951c; specs+0x30
            .lineLimit(1)                                                           // 0x1cdf795c0 (w0 = 1, w1 = 0)
            .modifier(AutomationModifier(identifier: "subtitle", attributes: []))   // 0x1cdf7965c (init 0x1cdee9428; smol "subtitle")
        }
    }

    // TextSpec 0x1ce23a698 (fields: font Font, style AnyShapeStyle; 16 bytes)
    struct TextSpec {
        var font: Font
        var style: AnyShapeStyle
    }

    // NowPlayingMetadataViewSpecs.MiniPlayer 0x1ce23a58c (0x40 bytes: +0 spacing, +8 eyebrow, +0x18 title, +0x28 subtitle, +0x38 feathering; field descriptor order)
    struct NowPlayingMetadataViewSpecsMiniPlayer {
        var titleSubtitleSpacing: CGFloat
        var eyebrow: TextSpec
        var title: TextSpec
        var subtitle: TextSpec
        var marqueeTrailingFeathering: CGFloat

        // initializer 0x1cdf7a84c (swift_once token 0x1e790e538, global 0x1e79267f0); chosen for layout compact / compactLandscape / nil
        static let compactSpecs = NowPlayingMetadataViewSpecsMiniPlayer(
            titleSubtitleSpacing: 1,                                                // 0x3ff0000000000000, 0x1cdf7aa84
            eyebrow: TextSpec(font: Font.caption.leading(.tight),                   // 0x1cdf7a8e8..0x1cdf7a924; Font.Leading.tight (GOT 0x1e010a350)
                              style: AnyShapeStyle(Color.primary)),                 // 0x1cdf7a948..0x1cdf7a970
            title: TextSpec(font: Font.footnote.weight(.semibold).leading(.tight),  // 0x1cdf7a97c..0x1cdf7a9b8
                            style: AnyShapeStyle(Color.primary)),                   // 0x1cdf7a9d8..0x1cdf7a9fc
            subtitle: TextSpec(font: Font.caption.leading(.tight),                  // 0x1cdf7aa08..0x1cdf7aa30
                               style: AnyShapeStyle(Color.primary)),                // 0x1cdf7aa50..0x1cdf7aa70
            marqueeTrailingFeathering: 20)                                          // 0x4034000000000000, 0x1cdf7aaa0

        // initializer 0x1cdf7aac8 (swift_once token 0x1e635ff68, global 0x1e6378180); chosen for regular / regularExtended
        static let regularSpecs = NowPlayingMetadataViewSpecsMiniPlayer(
            titleSubtitleSpacing: 0,                                                // xzr at +0, 0x1cdf7aba4
            eyebrow: TextSpec(font: Font.subheadline,                               // 0x1cdf7aae8
                              style: AnyShapeStyle(Color.primary)),                 // 0x1cdf7aaf0..0x1cdf7ab1c
            title: TextSpec(font: Font.subheadline.weight(.semibold),               // 0x1cdf7ab28..0x1cdf7ab38
                            style: AnyShapeStyle(Color.primary)),                   // 0x1cdf7ab44..0x1cdf7ab60
            subtitle: TextSpec(font: Font.subheadline,                              // 0x1cdf7ab6c
                               style: AnyShapeStyle(Color.primary)),                // 0x1cdf7ab74..0x1cdf7ab90
            marqueeTrailingFeathering: 20)                                          // 0x4034000000000000, 0x1cdf7abb0
    }

    // Protocol descriptor 0x1ce249ce0. The image getter is called at witness +0x10 in 0x1cdec5048..0x1cdec5078.
    protocol TransportButtonConfiguration {
        var image: TransportButtonImage { get }
        // Both configuration conformances have null witness slot +8, image getter 0x1cdee1c4c at +0x10,
        // and _swift_deletedMethodError at +0x18 (0x181e88e18). No usable extra method is invented for those slots.
    }

    // Dependency frames from descriptors 0x1ce240724 / 0x1ce240700 / 0x1ce240810.
    struct NowPlayingTransportButtonStyle: ButtonStyle {
        @Environment(\.colorScheme) var colorScheme
        @Environment(\.isEnabled) var isEnabled
        @Environment(\.playerStyle) var placement: NPVM.PlayerStyle
        var scale: CGFloat
        @Binding var isPressed: Bool
        // 0x1cdec58d0..0x1cdec5d98; witness 0x1cdedb3b8.
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .foregroundStyle(.primary) // 0x1cdec5a54..0x1cdec5a80
                .opacity(isEnabled ? 1 : 0.5) // 0x1cdec5a84..0x1cdec5ab4
                .onChange(of: configuration.isPressed, initial: false) { // 0x1cdec5ab8..0x1cdec5bd0; closure 0x1ce039adc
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
        // 0x1cdecd618..0x1cdecd78c; GOT 0x1e0106860 resolves to SwiftUI.ColorScheme.dark.
        func resolve(in environment: EnvironmentValues) -> AnyShapeStyle {
            AnyShapeStyle(environment.colorScheme == .dark ? Color.white : Color.black)
        }
        // _apply(to:) 0x1cded2b24 is SwiftUI's default witness; no custom/private implementation required.
    }

    #if MCUI_APPLE_INTERNAL
    // Descriptor 0x1ce240448; no initializer defaults or action timing inferred.
    @Observable final class LongPressManager {
        let actionSubject: PassthroughSubject<NPVM.TransportButtonAction, Never>
        var isAnimating: Bool
        var isTouchingDown: Bool
        var isLongPressing: Bool
        var longPressTask: Task<Void, Never>?
        // UNREAD initializer and task body; touch-down 0x1ce037de8, release 0x1ce038a64.
    }

    struct TransportButton<A: NowPlayingController>: View {
        let configuration: any TransportButtonConfiguration
        var isPressed: Bool
        let action: (NPVM.TransportButtonAction) -> Void
        @LazyState2 var pressManager: LongPressManager
        // bodytype: SubscriptionView<PassthroughSubject<NowPlayingViewModel.TransportButtonAction, Never>, some(onChange)<VStack<_ConditionalContent<_ConditionalContent<SymbolTransportButton, ModifiedContent<ModifiedContent<AnimatedTransportButton, _ScaleEffect>, AccessibilityAttachmentModifier>>, NowPlayingView.LookupView<A>>>, Bool>>
        // UNREAD 0x1ce037de8 / 0x1ce038a64: LongPressManager touch-down/release implementations, called by pressed-state onChange.
        // body 0x1cdec2db0 (witness 0x1cdedd864) builds VStack(alignment: .center, spacing: nil),
        // .onChange(of: isPressed, initial: false) -> 0x1ce037ac4, then .onReceive(pressManager.actionSubject) { action($0) } (0x1ce03c3d8).
        // Image branches: symbol -> SymbolTransportButton; package -> AnimatedTransportButton, horizontal flip for a configuration cast (target UNREAD), accessibilityLabel(axLabel);
        // lookup -> LookupView<A> built at 0x1ce1c7998. Content thunk 0x1cdee7014 -> 0x1cdec4104.
    }
    #endif

    // NowPlayingView.TransportControlsView.MiniPlayerCenterButton 0x1ce2405d4
    struct MiniPlayerCenterButton<A: NowPlayingController>: View {
        @Environment(NPVM.TransportControls.self) var viewModel                     // _viewModel; descriptor type is Environment<TransportControls>
        @RootController<A> var controller
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        @Environment(NPVM.WindowProperties.self) var windowProperties
        // bodytype: ModifiedContent<ModifiedContent<some(dynamicTypeSize)<ModifiedContent<ModifiedContent<some(buttonStyle)<ModifiedContent<ModifiedContent<Button<ModifiedContent<Rectangle,
        //   _MaskAlignmentEffect<ModifiedContent<ModifiedContent<Image, _HiddenModifier>, _OverlayModifier<CAPackageView>>>>>, _EnvironmentKeyWritingModifier<Optional<Font>>>,
        //   _EnvironmentKeyWritingModifier<Image.Scale>>, NowPlayingTransportButtonStyle>, _ForegroundStyleModifier<TransportButtonColor>>, _EnvironmentKeyTransformModifier<Bool>>>,
        //   AccessibilityAttachmentModifier>, AutomationModifier>
        // body 0x1cdecc56c (selects MiniPlayerTransportSpecs at 0x1cdecc884..0x1cdecc8e4; Button(action:label:) 0x1cdecca50, buttonStyle 0x1cdeccc10,
        //   dynamicTypeSize 0x1cdeccd28, accessibilityLabel 0x1cdeccde4, EnvironmentValues.isEnabled read 0x1cdeccfa0 / write 0x1cdeccfd0)
        // Historical body map (subsequently emitted below as code; unresolved dependent types remain gated):
        //   Button action (thunk 0x1ce03a528 -> 0x1ce035770, read): controller.<NowPlayingController>.togglePlayback()   // RootController resolved by 0x1cded78c8 (flag byte +0x18), then 0x1ce12a8ec,
        //     which logs os_log "NowPlayingController.togglePlayback() called, old value = %{bool}d" (global logger 0x1e79267a0) and toggles playback. Action closure object captures self.controller (+0x10..+0x18).
        //   Button label (thunk 0x1cdee1c00 -> 0x1cdee1b1c -> 0x1cdedf9ec, read): Rectangle().mask(alignment: .center /* Alignment.center 0x1cdee1b4c */) {
        //       Image(systemName: "play.fill") .hidden() .overlay(CAPackageView(name: "NowPlaying.PlayPauseStop" /* 0x1ce270030 */,
        //           state: ["play", "pause", "stop"][centerState] /* tables 0x1ce200770 (small strings) / 0x1ce200788 (their discriminators); index = viewModel center-state byte at +0x31,
        //                                                           read via keypath 0x1ce1ffa68 + Observation access 0x1cdeef7b8; = NPVM.CenterTransportButtonState play 0, pause 1, stop 2 */,
        //           <alloc 0x20 object holding small string "MiniPlayer" (q at 0x1ce1ff690), callback 0x1ce03a7a4 -- CAPackageView operands UNREAD>)) }
        //   Button(action: <closure object alloc 0x59, captures self.viewModel/controller, 0x1cdecc990..0x1cdecc9f4>,
        //          label: <closure 0x1cdee1c00 / 0x1ce03a528: Rectangle masked by _MaskAlignmentEffect{Image hidden + CAPackageView overlay}>)   // Button.init 0x1cdecca50
        //     (reads windowProperties CGSize keypath 0x1ce1f9..7a8 +0x58 as d8, 0x1cdecc980, to size the label: UNREAD how)
        //   .environment(\.font /* Optional<Font>, key 0x1ce1ff...; centerButtonFont(size) from MiniPlayerTransportSpecs */)   // UNREAD (0x1cdecca70..0x1cdeccaa0)
        //   .environment(\.imageScale, specs.centerButtonImageScale)                                                          // UNREAD
        //   .buttonStyle(NowPlayingTransportButtonStyle(<keypaths 0x1ce200020, 0x1ce200050, 1.0, ...>))                       // 0x1cdeccc10; inline init 0x1cdeccb18..0x1cdeccbb0 (UNREAD fields)
        //   .foregroundStyle(TransportButtonColor(<0x1cdfff154 / 0x1ce034130 on viewModel state>))                              // UNREAD
        //   .transformEnvironment(<keypath 0x1ce200088 (Bool)>) { <closure 0x1cdee48f8 capturing !(0x1ce034130(...) & 0x100)> }  // alloc 0x11 at 0x1cdeccc94
        //   .dynamicTypeSize(.large)                                                                                          // 0x1cdeccd28; GOT 0x1e0107 4b8 = DynamicTypeSize.large (single value)
        //   .accessibilityLabel(Text(<from 0x1cdec7818>))                                                                    // 0x1cdeccde4
        //   .modifier(AutomationModifier(identifier: "playbackTransportControl", attributes: [<UNREAD>]))                    // string 0x1cdecce24; 0x1cdecce60 (0x1cdee8fe4)
        // 0x1cdeef728..0x1cdeef848: CAPackageView stored operands verified: name "NowPlaying.PlayPauseStop", state ["play", "pause", "stop"][center byte +0x31],
        // callback 0x1ce03a7a4 captures "MiniPlayer"; target 0x1ce0eb5ec allocates the ViewState object (0x48 bytes),
        // zeroes its fields and stores that String at +0x20. CAPackageView's final flag at +0x30 is false. Exact initializer labels remain unresolved.
        // 0x1cdee48f8..0x1cdee490c: transform closure writes currentValue && !captured; captured = !(availabilityResult & 0x100 != 0).
        // 0x1cdecc56c, witness 0x1cdedd85c. Dependent button style/color types remain unported (MCUI_NEEDS_MCUI).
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
            let centerIsEnabled = viewModel.availabilityOverride?.center ?? true // 0x1ce034130..0x1ce034268; captured before transform closure creation
            Button(action: { controller.togglePlayback() }) { // 0x1ce03a528 -> 0x1ce035770
                Rectangle().mask(alignment: .center) { // 0x1cdee1b1c
                    Image(systemName: "play.fill").hidden() // 0x1cdedf9ec
                        .overlay(alignment: .center) {
                            // 0x1cdeef728: reference the separately ported type; its loggingContext argument label remains UNREAD.
                            MCUI.CAPackageView(packageName: "NowPlaying.PlayPauseStop", selectedState: selectedState, loggingContext: "MiniPlayer")
                        }
                }
            }
            .environment(\.font, specs.centerButtonFont(windowProperties.miniPlayerContainerSize.height)) // 0x1cdecc980 / 0x1cdecca54..0x1cdeccaa0
            .environment(\.imageScale, specs.centerButtonImageScale) // 0x1cdeccaa4..0x1cdeccb10
            // 0x1ce240724 / 0x1ce240700: style and color implementations ported above.
            .buttonStyle(NowPlayingTransportButtonStyle(scale: 1, isPressed: .constant(false))) // 0x1cdeccb18..0x1cdeccc10
            .foregroundStyle(TransportButtonColor()) // bodytype + stateless descriptor 0x1ce240700
            .transformEnvironment(\.isEnabled) { // 0x1cdeccc48..0x1cdecccc0; closure 0x1cdee48f8
                $0 = $0 && centerIsEnabled // availability getter 0x1ce034130, result bit 8
            }
            .dynamicTypeSize(.large) // 0x1cdeccd28
            .accessibilityLabel(accessibilityText) // 0x1cdeccde4
            .modifier(AutomationModifier(identifier: "playbackTransportControl", attributes: [])) // 0x1cdecce20..0x1cdecce98; GOT 0x1e0169448 -> array storage 0x1e822c0a0, count at +0x10 = 0
        }
        // 0x1cdec7818..0x1cdec7a6c: accessibility Text wraps localized "Play" / "Pause" / "Stop" for center cases 0 / 1 / 2;
        // bundle global 0x1e7926bc8, locale .current, comments "Accessibility label for play button" / "Accessibility label for pause button" / "Accessibility label for stop button".
    }

    // NowPlayingView.TransportControlsView.MiniPlayerEdgeButton 0x1ce24074c
    #if MCUI_APPLE_INTERNAL
    struct MiniPlayerEdgeButton<A: NowPlayingController>: View {
        let configuration: any TransportButtonConfiguration                         // protocol descriptor 0x1ce249ce0
        let action: (NPVM.TransportButtonAction) -> Void
        @LazyState var isPressed: Bool                                              // __isPressed: SwiftUI.LazyState<Bool>, field descriptor verified
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        @Environment(NPVM.WindowProperties.self) var windowProperties
        // bodytype: ModifiedContent<some(dynamicTypeSize)<some(buttonStyle)<ModifiedContent<ModifiedContent<TransportButton<A>, _AspectRatioLayout>,
        //   _EnvironmentKeyWritingModifier<Optional<Font>>>, NowPlayingTransportButtonStyle>>, _ForegroundStyleModifier<TransportButtonColor>>
        // 0x1cdec48ec, witness 0x1cdedd860. TransportButton and button style/color dependencies remain MCUI_NEEDS_MCUI.
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? MiniPlayerTransportSpecs.compactSpecs : MiniPlayerTransportSpecs.regularSpecs // 0x1cdec4e60..0x1cdec4ed4
            TransportButton<A>(configuration: configuration, isPressed: isPressed, action: action) // 0x1cdec4f88..0x1cdec4fec
                .aspectRatio(1, contentMode: .fit) // 0x1cdec4ff8..0x1cdec5018
                .font(specs.edgeButtonFont(configuration.image, windowProperties.miniPlayerContainerSize.height)) // 0x1cdec4f80 / 0x1cdec503c..0x1cdec50c0
                .buttonStyle(NowPlayingTransportButtonStyle(scale: 1, isPressed: $isPressed)) // 0x1cdec50e4..0x1cdec51c8
                .dynamicTypeSize(.large) // 0x1cdec5204..0x1cdec5260
                .foregroundStyle(TransportButtonColor()) // 0x1cdec52c4..0x1cdec52ec
        }
    }
    #endif

    // 0x1ce24cc0c..0x1ce24cc60: field-descriptor-backed layout storage. No initializer defaults inferred.
    // MCUI_NEEDS_MCUI: NowPlayingLayoutBuilder.Component and NowPlayingMiniPlayerAccessoryID are not ported.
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

    // NowPlayingView.MiniPlayerAccessoryView 0x1ce24863c (generic parameters UNREAD; field descriptor order)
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
        // bodytype: tool still throws IndexError; raw associated-type witness 0x1ce2312cb resolves the outer type to
        // HStack<ForEach<...>> -> _FlexFrameLayout -> _TraitWritingModifier<LayoutPriorityTraitKey>.
        // 0x1cdee09d8 -> 0x1cdedfca8: layout evaluation, group preservation, RTL reversal and single wrapping.
        // Body deliberately unfinished at ForEach content; no EmptyView substitute.
        var body: some View {
            let values = layout(environment).values.flatMap { value in
                switch value {
                case .single(let id):
                    return [id]
                case .group(let ids):
                    return layoutDirection == .rightToLeft ? Array(ids.reversed()) : ids // 0x1cdedfe28..0x1cdedff00
                }
            }
            // UNREAD 0x1ce13a7b8: ForEach(values) content (standard-ID branches, lookup and per-item sizing/modifiers).
            // No HStack is returned until that content has been ported.
        }
        // body 0x1cdec3734, witness 0x1cdedd858: HStack(alignment: itemAlignment, spacing: spacing), content thunk 0x1ce13d200 -> 0x1ce13a7b8;
        // .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: frameAlignment) 0x1cdec4000..0x1cdec4070;
        // .layoutPriority(-1) 0x1cdec40b4..0x1cdec40c4. Inner ForEach content and normalization must be read before emitting the body.
    }
}
#endif

// ===== Wave 4 Haiku micro-ports (Nov 16 2026). Pseudo-Swift / notes, gated: never compiled until finished and checked.
#if MCUI_UNREAD
// ---- g-accessors: 0x1ce176ca8 forwarder -> 0x1ce176b00; 0x1cded78c8 = @Environment accessor via key helper 0x1cded78b0
// Literal port notes from MediaCoreUI disassembly. Not compiled. Callee bodies not read are marked UNREAD.

// 0x1ce176ca8
// 1ce176ca8  ldr x9, [x20]                    // x9 = *(x20)            (context/self value)
// 1ce176cac  ldp x2, x3, [x0, #0x10]          // x2,x3 = two words at x0+0x10
// 1ce176cb0  ldrb w1, [x20, #8]               // w1 = byte at x20+8
// 1ce176cb4  mov x0, x9                       // x0 = x9
// 1ce176cb8  b 0x1ce176b00                    // tail call; args x0,x1(byte),x2,x3
// UNREAD 0x1ce176b00 why: tail-call target not in the two supplied files; its signature and body are unknown, so no Swift call can be written without guessing.
func port_1ce176ca8_stub() {
    // UNREAD 0x1ce176b00 (tail-call target) why: body not supplied; port blocked until it is read.
    fatalError("UNREAD 0x1ce176b00")
}

// 0x1cded78c8  (SwiftUI @Environment accessor; returns object field at wrapped value +0x10)
// 1cded78c8  pacibsp                           // pointer-auth prologue
// 1cded78cc  sub sp, sp, #0x40
// 1cded78d0  stp x20, x19, [sp, #0x20]
// 1cded78d4  stp x29, x30, [sp, #0x30]
// 1cded78d8  add x29, sp, #0x30
// 1cded78dc  str x0, [sp, #0x10]              // spill arg0
// 1cded78e0  strb w1, [sp, #0x18]             // spill arg1 (byte)
// 1cded78e4  mov w0, #0xff                     // arg0 = 0xff
// 1cded78e8  mov x1, x2                        // arg1 = x2
// 1cded78ec  mov x2, x3                        // arg2 = x3
// 1cded78f0  bl 0x1cded78b0                    // call with (0xff, x2, x3); returns x0
// UNREAD 0x1cded78b0 why: callee not in supplied files; its meaning (key/tag derivation) is unknown.
// 1cded78f4  mov x1, x0                        // x1 = result of 0x1cded78b0
// 1cded78f8  mov x0, #0                        // x0 = 0
// 1cded78fc  bl _$s7SwiftUI11EnvironmentVMa    // Environment<...> metadata accessor (x0=0, x1=type)
// 1cded7900  add x8, sp, #8                    // indirect return slot
// 1cded7904  add x20, sp, #0x10                // x20 = &arg0 spill
// 1cded7908  bl _$s7SwiftUI11EnvironmentV12wrappedValuexvg   // Environment.wrappedValue getter
// 1cded790c  ldr x20, [sp, #8]                 // x20 = wrapped value object
// 1cded7910  ldr x19, [x20, #0x10]             // x19 = *(wrapped + 0x10)   <-- returned field
// 1cded7914  mov x0, x19
// 1cded7918  bl swift_unknownObjectRetain      // retain x19 (AnyObject-typed)
// 1cded791c  bl swift_release_x20              // release wrapped value
// 1cded7920  mov x0, x19                       // return x19
// 1cded7924..1cded7930  epilogue, retab
//
// Answer to "which object/field": the accessor returns the unknown-object (AnyObject-typed) word at offset +0x10 of the value produced by Environment.wrappedValue.
// The Swift property name ("isPlaying" / "viewModel.<object>") is NOT shown by these 29 lines. UNREAD 0x1cded78b0 why: the key/tag it builds from 0xff and x2/x3 decides which environment entry is read, so the link to isPlaying cannot be confirmed from this disassembly.
func port_1cded78c8_stub() -> AnyObject {
    // UNREAD 0x1cded78b0 (key derivation) why: body not supplied.
    // UNREAD Environment wrappedValue getter 0x1d0177980 why: body not supplied.
    fatalError("UNREAD 0x1cded78b0 / 0x1d0177980")
}
#endif // wave 4

// ===== Wave 5 Haiku micro-ports (Nov 16 2026). Pseudo-Swift / notes, gated.
#if MCUI_UNREAD
// ---- 1ce176b00: ViewProvider<A,B,W> build into sret via 0x1cdeebf70 (17-byte local: constant 0x1ce213860 + false)
// Literal port of 0x1ce176b00 (MediaCoreUI, arm64). NOT compiled, never built.
// Source: scratchpad/d-1ce176b00.s (108 lines, lines 2-107 are instructions).
// Entry registers: x0=a0, x1=a1, x2=a2, x3=a3, x8=sret (indirect result).
// Callees whose bodies are not in the .s file are UNREAD stubs at the bottom.
// Addresses are Word values; "[p+k]" means a load from p+k.

typealias Word = UInt64

// 0x1ce176b00-0x1ce176b2c  prologue: save callee-saved regs, keep args
// UNREAD 0x1ce176b1c sp -= 0x20 (scratch frame), modeled only as the scratch area used below
// x21=a3, x22=a2, x20=a1, x23=a0, x19=sret

// 0x1ce176b34-0x1ce176b50  x24 = 0x1ce247df0 (adrp 0x1ce247000 + 0xdf0)
// x25 = swift_getAssociatedTypeWitness(w0=0xff, x1=a3, x2=a2 (unchanged), x3=x24)
// UNREAD argument meaning of 0xff and of x24 (protocol/requirement descriptor, not decoded)

// 0x1ce176b54-0x1ce176b58  x26 = UNREAD_0x1cdecf620(x0 = result in x25)
// UNREAD 0x1cdecf620 body not in .s; result treated as type metadata B

// 0x1ce176b5c-0x1ce176b78  x4 = 0x1ce247e00 (adrp 0x1ce247000 + 0xe00)
// x0 = swift_getAssociatedConformanceWitness(x0=a3, x1=a2, x2=x25, x3=x24, x4=0x1ce247e00)
// UNREAD 0x1d013fcc0 semantics; result is conformance W

// 0x1ce176b7c-0x1ce176b94  build 4-word argument block on stack (x29-0x60..-0x48):
//   [-0x60] = 0x1ee6ba000+0xa38 (descriptor, adrp+add)
//   [-0x58] = x25 (A)
//   [-0x50] = x26 (B)
//   [-0x48] = x0  (W)
// x24 = ViewProvider metadata accessor(request=0, args=&block)
// symbol: $s11MediaCoreUI12ViewProviderVMa (name from disassembler)

// 0x1ce176b98-0x1ce176bcc  x9 = x24; x8 = [x24-8]; x25 = autda(x8, discriminator x24-8)
//   x25 is now the value witness table (VWT) of ViewProvider metadata

// 0x1ce176bcc-0x1ce176be4  x16 = autda(VWT, discriminator x24-8) again
//   size = [VWT+0x40]  (VWT size slot)
//   x8 = (size + 15) & ~15

// 0x1ce176be8-0x1ce176bf4  UNREAD call via ptr-auth slot at 0x1e8d38000+0xa30 (blraa x16, x17=slot)
//   called with no explicit args; disassembler decoded the slot bytes as a string (" ©S"), so the callee is unidentified
//   presumed stack probe for a dynamic buffer; NOT verified

// 0x1ce176bf8-0x1ce176c00  x26 = sp - x8 ; sp = x26
//   tmp = dynamic stack buffer of VWT size (x26)

// 0x1ce176c04-0x1ce176c18  x20 = UNREAD_0x1cded78c8(x0=a0, x1=a1, x2=a2, x3=a3)
//   a1 is used only as this argument (value passed through, not dereferenced here)
//   return object kept in x20 (AnyObject-like, released at 0x1ce176c40)

// 0x1ce176c1c-0x1ce176c30  x9 = a3 + 0x30 ; x10 = [a3+0x30] (witness entry)
//   x8 = tmp (sret for the witness call), x0 = a2, x1 = a3
// 0x1ce176c34-0x1ce176c38  call x10 with PAC discriminator blend(x9 = a3+0x30, 0xf8c9)
//   i.e. witness[0x30 of a3](sret=tmp, a2, a3)
// UNREAD identity of witness slot 0x30 (not decoded)

// 0x1ce176c3c-0x1ce176c40  swift_unknownObjectRelease(x20)

// 0x1ce176c44-0x1ce176c50  L = 17-byte local:
//   L[0..15] = 16-byte constant loaded from 0x1ce213000+0x860 (q0)
//   L[16]    = 0 (sturb wzr, Bool false)
// UNREAD 0x1ce213860 constant bytes: not in the .s file, value NOT known

// 0x1ce176c54-0x1ce176c64  x0 = &L ; x8 = sret (x19) ; x1 = x24 (ViewProvider metadata) ; x20 = tmp
//   UNREAD_0x1cdeebf70(x0: &L, x1: metadata, x8: sret) -> writes ViewProvider value into sret (x19)

// 0x1ce176c68-0x1ce176c7c  x25 = VWT + 8 ; x8 = [VWT+8] (VWT destroy slot)
//   destroy(tmp, metadata) with PAC discriminator blend(x25, 0x4f8)
//   tmp is the temp of witness result; destroyed after use

// 0x1ce176c80-0x1ce176c88  x0,x1 = L[0..15] (ldp) ; w2 = L[16] (ldurb)
//   UNREAD_0x1cded7c40(x0, x1, w2): result discarded (no store to x19 here)

// 0x1ce176c8c-0x1ce176ca4  epilogue: restore sp, x29/x30, x19-x26; retab
//   function returns void; its result is the value written to sret x19 by 0x1cdeebf70

// ---------- UNREAD callee stubs (bodies not in d-1ce176b00.s) ----------
// UNREAD 0x1d013fcd0 swift_getAssociatedTypeWitness (symbol only)
// UNREAD 0x1cdecf620 (argument/return semantics unknown)
// UNREAD 0x1d013fcc0 swift_getAssociatedConformanceWitness (symbol only)
// UNREAD 0x1cdeb0c24 $s11MediaCoreUI12ViewProviderVMa (symbol only; metadata accessor)
// UNREAD 0x1e8d38a30 ptr-auth call slot (purpose unverified)
// UNREAD 0x1cded78c8 (returns unknown-object; body not read)
// UNREAD 0x1d0140210 swift_unknownObjectRelease (symbol only)
// UNREAD 0x1cdeebf70 (builds ViewProvider into sret; body not read)
// UNREAD 0x1cded7c40 (takes 16-byte value + Bool, result discarded; body not read)
// UNREAD 0x1ce213860 16-byte constant (value not in .s)
// UNREAD caller 0x1ce176ca8 tail-call and its argument setup (x1 byte [x20+8], x0/x2/x3 words): not in input
#endif // wave 5

// ===== Wave 6 Haiku micro-ports (Nov 16 2026). Pseudo-Swift / notes, gated.
#if MCUI_UNREAD
// ---- 1cdeea158: Optional<Assoc> firstIndex(of:)-style lookup into sret (not a ViewProvider field writer)
// Literal port of MediaCoreUI 0x1cdeea158 (arm64). Not compiled, not built.
// Register-level: each arm64 register is a named local. Runtime calls keep the symbol named in the dump.
// Entry (as read from the code, not from callers):
//   x0  = element pointer, passed to firstIndex(of:) as the element
//   x1  = context pointer (x21) holding the fields read below
//   x8  = sret pointer (x19), receives an Optional<Assoc> value
//   x20 = swiftself (self storage base), passed through to firstIndex and the witness call
// UNREAD items are marked inline. Nothing is guessed.

typealias P = UnsafeRawPointer

func port_1cdeea158(x0: P, x1: P, x8: P, x20: P) {
    // 0x1cdeea158-0x1cdeea170  pacibsp; sub sp,#0x50; stp x24..x29   (prologue, callee-saved)
    // 0x1cdeea174  x21 = x1
    let x21 = x1
    // 0x1cdeea178  x22 = x0
    var x22 = x0
    // 0x1cdeea17c  x19 = x8   (sret)
    let x19 = x8
    // 0x1cdeea180  x1 = [x21+0x10]
    let elemMeta = x21.load(fromByteOffset: 0x10, as: P.self)
    // 0x1cdeea184  x0 = 0
    // 0x1cdeea188  bl $sSaMa(0, elemMeta)  -> x23 = Array<Element> metadata
    let x23 = arrayMetadata(request: 0, elem: elemMeta)
    // 0x1cdeea18c  x23 = x0 (above)
    // 0x1cdeea190-0x1cdeea19c  x16 = [0x1e0167000+0xa48], pacda disc 0xc6eb
    // UNREAD: descriptor at 0x1e0167000+0xa48, symbol name in the dump is garbage ("cls:Ïúíþ"); identity not resolved.
    let conformanceDesc = UNREAD_desc_1e0167a48
    // 0x1cdeea1a0-0x1cdeea1a8  x0 = x16; x1 = x23; bl swift_getWitnessTable -> x2
    let x2 = getWitnessTable(conformanceDesc, x23)   // Collection witness for Array<Element>
    // 0x1cdeea1ac  x2 = x0 (above)
    // 0x1cdeea1b0-0x1cdeea1b4  x8 = [x21+0x20]; x3 = [x8+8]
    let x3 = x21.load(fromByteOffset: 0x20, as: P.self).load(fromByteOffset: 8, as: P.self)  // Equatable witness for Element
    // 0x1cdeea1b8  x8 = sp (Optional<Int> result buffer)
    // 0x1cdeea1bc-0x1cdeea1c0  x0 = x22 (element pointer); x1 = x23
    // 0x1cdeea1c4  bl firstIndex(of:) with self = x20 (swiftself, untouched here), x2 = Collection witness, x3 = Equatable witness, x8 = sp
    let (foundIndex, tag) = firstIndex(of: x22, selfMeta: x23, collWit: x2, eqWit: x3, selfCtx: x20)
    // result: Int at sp+0, tag byte at sp+8 (Optional<Int> layout, tag 1 = empty case assumed from the Optional layout)

    // 0x1cdeea1c8  w8 = [sp+8]
    // 0x1cdeea1cc  cmp w8,#1
    // 0x1cdeea1d0  b.ne 0x1cdeea200
    var payloadTypeMeta: P
    var w1Tag: UInt32
    if tag == 1 {
        // path A (nil; falls through from 0x1cdeea1d0)
        // 0x1cdeea1d4  x1 = [x21+0x28]
        let wit = x21.load(fromByteOffset: 0x28, as: P.self)
        // 0x1cdeea1d8  x2 = [x21+0x18]
        let conf = x21.load(fromByteOffset: 0x18, as: P.self)
        // 0x1cdeea1dc-0x1cdeea1e8  x3 = 0x1ce248000+0x9a4; x4 = 0x1ce248000+0x9c4
        // UNREAD: the two requirement descriptors at 0x1ce248000+0x9a4 / +0x9c4 (not read in the dump).
        // 0x1cdeea1ec  x0 = 0
        // 0x1cdeea1f0  bl swift_getAssociatedTypeWitness(0, wit, conf, req0, req1) -> x3
        payloadTypeMeta = getAssociatedTypeWitness(0, wit, conf, UNREAD_req0, UNREAD_req1)
        // 0x1cdeea1f4  x3 = x0 (above)
        // 0x1cdeea1f8  w1 = 1   (empty case tag for the sret)
        w1Tag = 1
        // 0x1cdeea1fc  b 0x1cdeea25c
    } else {
        // path B (found; branch taken at 0x1cdeea1d0 to 0x1cdeea200)
        // 0x1cdeea200  x0 = [sp]  (foundIndex)
        // 0x1cdeea204  x8 = sign-extended 32-bit [x21+0x34]
        let fieldOff = Int(x21.load(fromByteOffset: 0x34, as: Int32.self))
        // 0x1cdeea208  x22 = [x21+0x28]
        x22 = x21.load(fromByteOffset: 0x28, as: P.self)
        // 0x1cdeea20c  x9 = x22
        // 0x1cdeea210  x10 = [x9+0x30]; x9 = x9+0x30 (pre-index)
        // 0x1cdeea214  x21 = [x21+0x18]   (x21 reassigned here, per the dump)
        let x21b = x21.load(fromByteOffset: 0x18, as: P.self)
        // 0x1cdeea218  x20 = x20 + x8   (self storage base advanced by the Int32 field offset)
        let x20b = x20 + fieldOff
        // 0x1cdeea21c  x8 = x19   (sret)
        // 0x1cdeea220-0x1cdeea224  x1 = x21 (new); x2 = x22 (new)
        // 0x1cdeea228-0x1cdeea230  x17 = x9 with 0xcb7e<<48 discriminator; blraa x10, x17
        //   call witness slot +0x30 of x22 with x0 = foundIndex, x1 = x21, x2 = x22, swiftself = x20b, sret = x19
        // UNREAD: what the witness at slot +0x30 of the conformance x22 is, and what it writes into the sret beyond the call itself.
        witnessSlot30(foundIndex, x21b, x22, x20b, x19)
        // 0x1cdeea234-0x1cdeea248  x3 = 0x1ce248000+0x9a4; x4 = 0x1ce248000+0x9c4; x0 = 0; x1 = x22; x2 = x21
        // UNREAD: same two requirement descriptors as path A (0x9a4 / 0x9c4), not read in the dump.
        payloadTypeMeta = getAssociatedTypeWitness(0, x22, x21b, UNREAD_req0, UNREAD_req1)
        // 0x1cdeea254  x3 = x0
        // 0x1cdeea258  w1 = 0   (payload-present tag)
        w1Tag = 0
    }

    // common tail, 0x1cdeea25c
    // 0x1cdeea25c  x8 = x3 (payload type metadata)
    // 0x1cdeea260-0x1cdeea26c  x16 = [x8-8] (value witness table pointer), autda with disc x8+0x2e3f<<48
    let vwt = payloadTypeMeta.load(fromByteOffset: -8, as: P.self)
    // 0x1cdeea270  x8 = [x16+0x38]  (pre-index: x16 += 0x38)
    // UNREAD: VWT slot +0x38 identity. Read from the arm64 code only: called as (x0 = sret, w1 = tag, w2 = 1).
    //   Assumed to be the Swift runtime's storeEnumTagSinglePayload. Not checked against runtime headers.
    // 0x1cdeea274  x0 = x19 (sret)
    // 0x1cdeea278  w2 = 1   (number of empty cases)
    // 0x1cdeea27c-0x1cdeea280  blraa x8, x16 (disc 0xa0d1<<48)
    storeEnumTagSinglePayload(x19, w1Tag, 1)
    // 0x1cdeea284-0x1cdeea298  ldp x29,x30 / x20,x19 / x22,x21 / x24,x23; add sp,#0x50; retab   (epilogue)
}

// Stubs referenced above. Signatures are inferred from the call-site registers, not checked against the runtime.
// None of these are implemented here; this file is a reading aid, not a build target.
// arrayMetadata(request:elem:)      <- 0x1d013da80 $sSaMa
// getWitnessTable(_:_:)              <- 0x1d013fe10 swift_getWitnessTable
// firstIndex(of:selfMeta:collWit:eqWit:selfCtx:)  <- 0x1d013dff0 $sSlsSQ7ElementRpzrlE10firstIndex2of0C0QzSgAB_tF
// getAssociatedTypeWitness(_:_:_:_:_:) <- 0x1d013fcd0 swift_getAssociatedTypeWitness
// witnessSlot30(...)                 <- indirect call through x22+0x30 (address not resolved)
// storeEnumTagSinglePayload(_:_:_:)  <- indirect call through VWT slot +0x38 (see UNREAD above)
// UNREAD_desc_1e0167a48, UNREAD_req0, UNREAD_req1 are unresolved placeholders for the data words named above.
#endif // wave 6

// ===== Wave 7 Haiku micro-ports (Nov 16 2026). Pseudo-Swift / notes, gated.

#if MCUI_UNREAD
// ---- 1cdff5220: "Artwork" builder: actually builds a struct (ObservedObject + Environment<Presentation> + 2 keypaths), not Artwork<A> itself
// Line-group port of MediaCoreUI 0x1cdff5220 (arm64), from d-1cdff5220.s.
// Not compiled. Opaque callees are stand-ins named after their address.
// FINDING: this function never calls an Artwork initializer. It writes one
// aggregate result (x8) holding an ObservedObject, an Environment, a
// presentation-metadata-dependent value and two KeyPaths.
// Artwork<A>(...) is not built here. Caller 0x1cdff50c4 is not read.

// 0x1cdff5220-0x1cdff5244  prologue
// arg0 (x0) -> x22 (observed object), arg1 (x1) -> x21, arg2 (x2) -> x20, result (x8) -> x19

func unreadPseudocode_1cdff5248() {
// 0x1cdff5248-0x1cdff524c  call 0x1cded00f8 with x0 = 0 -> x23
// UNREAD 0x1cded00f8 no symbol in dump, meaning of x23 not verified
let meta23 = unread_0x1cded00f8(0)

// 0x1cdff5254-0x1cdff5284  build x2 from:
//   x0 = 0x1e7910000 + 0x2b0, x1 = signed fn ptr 0x1cded00f8 (IA, disc 0x2a59),
//   x2 = signed data ptr 0x1ce1ef000 + 0xdf0 (DA, disc 0xc6eb); call 0x1cdeb0cdc -> x2
// UNREAD 0x1cdeb0cdc no symbol in dump, result and args' roles not verified
let witness2 = unread_0x1cdeb0cdc(descriptor_0x1e7910000_2b0, fnptr_0x1cded00f8, data_0x1ce1ef000_df0)

// 0x1cdff5288-0x1cdff5298  ObservedObject init
//   args: x0 = arg0, x1 = meta23, x2 = witness2; bl 0x1d0148850 (SwiftUI ObservedObject init(wrappedValue:) per symbol)
//   store x0,x1 at result+0x00 (16 bytes)
result.observedObject = SwiftUI_ObservedObject_init_wrappedValue(arg0, meta23, witness2)

// 0x1cdff529c-0x1cdff52a8  call 0x1cdebdf88(x0 = arg1, x1 = arg2) -> (x0, w1)
//   store x0 at result+0x10, w1 at result+0x18
// UNREAD 0x1cdebdf88 no symbol in dump, meaning of the (ptr, byte) result not verified
let field10 = unread_0x1cdebdf88(arg1, arg2)
result.field10 = field10.0   // +0x10
result.flag18 = field10.1    // +0x18

// 0x1cdff52b0-0x1cdff52b4  call presentation metadata accessor (NowPlayingViewModel.Presentation, per symbol) with x0 = 0 -> x20
let presentationMeta = NowPlayingViewModel_Presentation_metadataAccessor(0)

// 0x1cdff52b8-0x1cdff52ec  build x2 from:
//   x0 = 0x1e7910000 + 0xa70, x1 = signed fn ptr 0x1cdecf7c8 (IA, disc 0x2a59),
//   x2 = signed data ptr 0x1ce1ec000 + 0x3f0 (DA, disc 0xc6eb); call 0x1cdeb0cdc -> x2
// UNREAD second call to 0x1cdeb0cdc, same unresolved callee, roles not verified
let witness2b = unread_0x1cdeb0cdc(descriptor_0x1e7910000_a70, fnptr_0x1cdecf7c8, data_0x1ce1ec000_3f0)

// 0x1cdff52f4-0x1cdff5300  Environment init
//   args: x0 = presentationMeta, x1 = presentationMeta, x2 = witness2b
//   bl 0x1d0148150 (symbol: SwiftUI Environment init with Observation Observable constraint; exact signature not confirmed)
//   store x0 at result+0x20, w1 at result+0x28
let env = SwiftUI_Environment_init(presentationMeta, presentationMeta, witness2b)
result.environment = env.0   // +0x20
result.envFlag = env.1       // +0x28

// 0x1cdff5308-0x1cdff5318  KeyPath #1
//   x0 = 0x1ce1f9000 + 0xa40; bl swift_getKeyPath -> store at result+0x30; zero byte at result+0x38
// UNREAD key path pattern at 0x1ce1f9a40 not read, root and value types unknown
result.keyPath30 = swift_getKeyPath(pattern_0x1ce1f9a40)
result.byte38 = 0

// 0x1cdff531c-0x1cdff532c  KeyPath #2
//   x0 = 0x1ce1fa000 + 0x180; bl swift_getKeyPath -> store at result+0x40; zero byte at result+0x68
// UNREAD key path pattern at 0x1ce1fa180 not read, root and value types unknown
// UNREAD result+0x48..+0x67 never written in this function, layout of that gap unknown
result.keyPath40 = swift_getKeyPath(pattern_0x1ce1fa180)
result.byte68 = 0

// 0x1cdff5330-0x1cdff5340  epilogue, restore x19-x24, x29, x30, retab; result returned via x8
// ---- 1ce13a7b8: MiniPlayerAccessoryView ForEach content: straight-line; ID lookup/sizing in 0x1cdee8944; PlainButtonStyle + hover effect
// Port attempt for arm64 function 0x1ce13a7b8 (MediaCoreUI), ForEach content closure of NowPlayingView.MiniPlayerAccessoryView.
// Source: d-1ce13a7b8.s (586 lines). Result: NO standard-ID branches are present in this function body.
// The disassembly is straight-line: no cmp/b.cond against any ID value. Only PAC checks (b.eq/brk) branch.
// Everything below is what the excerpt shows. Nothing is inferred.

// 0x1ce13a7b8 - 0x1ce13a7d8  prologue: saves x19-x28, x29/x30, sp -= 0x1b0. Args: x0=x19, x1=x20, x2=x28, x3=x26, x4=x27, x5=x25, x8=indirect result.
// UNREAD 0x1ce13a7b8 - 0x1ce13a7d8: meaning of x0/x1 (ID value vs. data) not decodable from this excerpt.

// 0x1ce13a7dc - 0x1ce13a814  spills args into frame. Calls 0x1cdeee930 with x0=0, x1=&frame -> result x21. Meaning UNREAD.

// 0x1ce13a818 - 0x1ce13a8b8  x21 metadata: loads instance size from x22+0x40 (x23), allocates stack buffer of size x23 via witness at +0xa30 (blraa). Calls _swift_getKeyPath (sym) with descriptor 0x1ce20f000+0xa08; stored at frame -0x60.
// UNREAD 0x1ce13a818 - 0x1ce13a8b8: the witness called at x22+0x10 (x17=x8 signed) and the keypath's role are not identified.

// 0x1ce13a8c0 - 0x1ce13a8f4  swift_allocObject(0x1ee6b4000+0xd18, x23+pad, align) -> closure context; stores x28,x26 at +0x10 and x27,x25 at +0x20.
// UNREAD 0x1ce13a8c0 - 0x1ce13a8f4: the type behind 0x1ee6b4000+0xd18 is not named in the excerpt.

// 0x1ce13a8f8 - 0x1ce13a914  witness call at x22+0x20; swift_bridgeObjectRetain(x19). UNREAD: which protocol requirement.

// 0x1ce13a918 - 0x1ce13a944  metadata lookup at 0x1e790c240 / 0x1ce20f0a00 (via 0x1cdeb0b54); call 0x1cdec5608(x28,x27) -> x19. UNREAD: what type.
// 0x1ce13a948 - 0x1ce13a960  call 0x1cdee709c(x28,x27) -> x2. UNREAD.
// 0x1ce13a964 - 0x1ce13a978  _$s7SwiftUI19_ConditionalContentVMa(x19, x2) -> x22.
// 0x1ce13a97c - 0x1ce13a9b4  call 0x1cdedf9bc -> x19; call 0x1cdee2878 -> x20; _$s7SwiftUI16PlainButtonStyleVMa -> x21.
//   SwiftUI.PlainButtonStyle metadata: .buttonStyle(.plain) type. Whether it is applied in a branch: UNREAD (no branch in this function).
// 0x1ce13a9b8 - 0x1ce13aa1c  swift_getWitnessTable(0x1e790c...a00 witness, x20) -> x23; _swift_getKeyPath-like call 0x1cdeee7e4 with x1=signed 0x3198 ptr. UNREAD.

// 0x1ce13aa24 - 0x1ce13aa84  _swift_getOpaqueTypeMetadata2(x21 ...) -> x0; _ConditionalContentVMa(x19,...)->x21; _ConditionalContentVMa(x22,x21)->x24.
//   Opaque return types of the content. UNREAD: which views.
// 0x1ce13aa88 - 0x1ce13aab0  call 0x1cdee0c74 -> x1; _$s7SwiftUI15ModifiedContentVMa(x2 = class cls at 0x1e0107000+0x3a0) -> x19.
//   ModifiedContent<_, _> metadata. Modifier arguments: UNREAD (ModifiedContent generic args not decoded).
// 0x1ce13aab4 - 0x1ce13ab48  swift_getAssociatedTypeWitness / ConformanceWitness on x27/x28, then Optional metadata (_$sSqMa) -> x28; _ConditionalContentVMa(x19,x28)->x0.
// 0x1ce13ab4c - 0x1ce13ab6c  _ConditionalContentVMa with x2 = class at 0x1e010b000+0x5c0 (the excerpt has a corrupted symbol note, lines 235-236). UNREAD: that type.
// 0x1ce13ab70 - 0x1ce13ab90  _ConditionalContentVMa(x24)->x1; SwiftUI.Group metadata (_$s7SwiftUI5GroupVMa).
//   Group: a grouping wrapper. UNREAD: which content is grouped.
// 0x1ce13ab94 - 0x1ce13abc4  ModifiedContent(x26 = witness-table arg x2 from x26)->x1; ModifiedContent(x1, 0x1e0107000+0xa50 class).
// 0x1ce13abc8 - 0x1ce13ac08  ModifiedContent(x1, 0x1e0106000+0xd88 class); witness table at 0x1ce20f000+0xca0.
//   Modifiers: UNREAD. Class refs at 0xa50 / 0xd88 are not named in the excerpt.
// 0x1ce13ac0c - 0x1ce13ac8c  witness tables (0x1ce1ff000+0xe20, 0x1ce20f000+0xc50, 0x1ce20f000+0xc00 etc.); 0x1e0108000+0x948 witness. UNREAD: protocols.
// 0x1ce13ac90 - 0x1ce13ad0c  _$s7SwiftUI20AutomaticHoverEffectVMa -> x20 region; witness at 0x1e0107000+0x390 stored in frame.
//   SwiftUI.AutomaticHoverEffect: the hover-effect modifier type. Whether it is applied to a given item: UNREAD (no branch).
// 0x1ce13ad10 - 0x1ce13ad98  witness tables for 0x1e0107000+0x670 with opaque conformance; 0x1e010b000+0x5b8 witness. UNREAD.
// 0x1ce13ad9c - 0x1ce13adf8  remaining witness tables; frame stores. UNREAD.
// 0x1ce13adf8 - 0x1ce13ae20  stores witness at frame -0x10 / -0x8 (value x8 from frame -0x78).
// 0x1ce13ae24 - 0x1ce13ae80  witness via 0x1e0107000+0xa40 (frame -0x20/-0x18), witness via 0x1e0106000+0xd78 (frame -0x30/-0x28); opaque conformance; UNREAD.
// 0x1ce13ae84 - 0x1ce13af30  _swift_getOpaqueTypeMetadata2 (0x1e010a000+0x768) -> x19; _$s7SwiftUI15ModifiedContentVMa(x19, x28)->x28; _$s7SwiftUI20AutomaticHoverEffectVMa -> x20.
//   So the excerpt builds ModifiedContent<opaque, AutomaticHoverEffect>. Which ID gets it: UNREAD (no branch here).
// 0x1ce13af34 - 0x1ce13afcc  second ModifiedContent layer at 0x1e790c678 / 0x1e790c680 / 0x1e790c898 witness tables; witness via 0x1e0108000+0x968/0x960 calls 0x1cdeee7e4.
// 0x1ce13afd0 - 0x1ce13b030  _swift_getOpaqueTypeMetadata2(0x1e010a000+0x6a8) -> x19; Netrb.framework class ref at 0x1e0167000+0xa40 (private framework, excerpt note). UNREAD: its use.
// 0x1ce13b034 - 0x1ce13b060  witness table for 0x1e790c238/0x240 with 0x1ce20f000+0xa00; call 0x1cdebcc50 -> x20.
// 0x1ce13b068 - 0x1ce13b070  call 0x1cdeee668 -> x7.
// 0x1ce13b070 - 0x1ce13b0b0  call 0x1cdee8944(x0=&frame-0x80, x1=frame-0x60, x2=0x1ce13d210 signed, x3=frame-0x68, x4=frame-0x70, x5=x19, x6=x20, x8=frame-0x58 value).
//   This is the call that produces the result. The ID lookup, per-item sizing and modifiers (if any) are INSIDE 0x1cdee8944 or callers; not in this function.
//   UNREAD 0x1cdee8944: not part of this 586-line excerpt. Must read it (or its disassembly) before any ID branch can be ported.
// 0x1ce13b0b4 - 0x1ce13b0d0  epilogue; retab.

// Summary:
// 1. Standard-ID branches (ID -> view + modifiers + constants): NONE in 0x1ce13a7b8. No float constants appear in this excerpt.
// 2. Lookup / per-item sizing: delegated to 0x1cdee8944 (UNREAD).
// 3. Modifiers seen as type metadata only: PlainButtonStyle, AutomaticHoverEffect, Group, ModifiedContent (applied unconditionally in this body).
// 4. Notes in the .s file that say "str:" for 0x1e8d38a30 are wrong: that slot is a signed function pointer (blraa), not a string.
}

func miniPlayerAccessoryForEachContent_1ce13a7b8() {
    // UNREAD 0x1ce13a7b8: Swift signature cannot be reconstructed from this excerpt. Stub only.
    // UNREAD 0x1cdee8944: the ID branches live here or upstream. Read it next.
}
// ---- g-w7press: LongPressManager: touch-down logs "press began", +0x19=true, starts MainActor Task (0x1ce1ff9b0); release logs "press ended", cancels task, sends 2 on subject if +0x1a
// Literal port notes of two MediaCoreUI arm64 functions (LongPressManager touch-down / release).
// Source: scratchpad/g-w7press.s. NOT compiled, NOT built. Offsets are from self (x19 = self).
// Field names are unknown, so fields are named by offset only: self+0x10, +0x18, +0x19, +0x1a, +0x20.
// Every helper call not in the source file is marked UNREAD.

// MARK: 0x1ce037de8 - touch-down (press began)

// 0x1ce037de8-0x1ce037e0c: prologue; x19 = self (entry x20).
// 0x1ce037e10-0x1ce037e34: self isa loaded, PAC-checked (brk on mismatch) -> x22 = self metatype.
// 0x1ce037e38-0x1ce037e48: UNREAD 0x1cdeb0b54(0x1e7913000+0x7e0, 0x1ce1f3000+0xfb0) (static/once helper).
// 0x1ce037e4c-0x1ce037e74: Logger value-witness size (vwt+0x40) -> alloca in x21; UNREAD witness call 0x1e8d38000+0xa30.
// 0x1ce037e88: call Logger metadata accessor 0x1d013cc00 -> x23 = os.Logger metatype.
// 0x1ce037f08-0x1ce037f18: if dyld once-token (0x1e790d268) == -1, skip; else swift_once(0x1e790d268, 0x1cdee4000+0x458) (UNREAD init of Logger static).
// 0x1ce037f1c-0x1ce037f38: UNREAD witness call (x24+0x10) with x0=x20, x2=x23.
// 0x1ce037f3c-0x1ce037f54: os_log object = Logger.logObject (0x1d013cbe0); type = os_log_type_t.default (0x1d013e0f0);
//                          enabled = os_log_type_enabled(log, default).
// 0x1ce037f58-0x1ce037fa0 (enabled path): os_log_impl(dso 0x1cdeaa000, log, default, "TransportControls.LongPressManager registered press began.", buf, size 2); free buf.
// 0x1ce037fa4: objc_release(x25).
// 0x1ce037fa8-0x1ce037fbc (enabled) and 0x1ce037fc4-0x1ce037fdc (disabled): UNREAD witness call (x24+0x8) with x0=x20, x1=x23 (same call on both paths; logging does not change it).
// 0x1ce037fe0-0x1ce037fe4: UNREAD 0x1ce03930c(self).
// 0x1ce037fe8-0x1ce037fec: self+0x19 = true   (press-began flag).
// 0x1ce037ff0-0x1ce038020: MainActor type metadata (0x1d013dbc0 TaskSet type accessor, x25); UNREAD witness call (x16+0x38) on x21.
// 0x1ce038048-0x1ce038058: x20 = type accessor 0x1d013dba0; retain self; x24 = MainActor.shared (0x1d013db90).
// 0x1ce038060-0x1ce038074: swift_allocObject(0x30-byte closure context) -> x23; captures: +0x10 = MainActor, +0x18 = metatype, +0x20 = self, +0x28 = self isa (x22).
// 0x1ce038088-0x1ce0380a0: UNREAD witness call (x26+0x30) -> w0 (Bool-like).
// 0x1ce0380a4-0x1ce0380f0: if result == 1: priority = 0x1c00 | (executor path via x24: Actor.unownedExecutor 0x1d013dae0);
//                          else: priority = 0x1c00 | rawValue(0x1d013dbb0) (UNREAD which enum). Exact branch values are UNREAD in part.
// 0x1ce03810c-0x1ce038134: swift_allocObject(0x20 bytes) -> x4; +0x10 = thunk 0x1ce1ff9a8 (UNREAD), +0x18 = closure ctx x23.
// 0x1ce038138-0x1ce038154: optional stack context (x1) if executor non-nil.
// 0x1ce038154-0x1ce038178: swift_task_create(flags = priority, executor, ctx, entry 0x1ce1ff9b0). ENTRY BODY 0x1ce1ff9b0 IS UNREAD.
// 0x1ce03817c: new Task -> x20.
// 0x1ce038180-0x1ce038194: UNREAD 0x1cdebd834(stack temp x21, 0x1e7913000+0x7e0, 0x1ce1f3000+0xfb0).
// 0x1ce038198-0x1ce0381a0: old = self+0x20; self+0x20 = newTask; if old != nil:
// 0x1ce0381a4-0x1ce0381c8:     retain old; UNREAD witness; Task.cancel(old) (0x1d013dc10); release old.
// 0x1ce0381cc-0x1ce0381e8: epilogue, return.
// 0x1ce0381ec-0x1ce038208: swift_once path for the dyld token, then branch back to 0x1ce037f0c.
//
// Actions fired by touch-down: os_log (default) if enabled; UNREAD witness calls; self+0x19 = true;
// start a Task on MainActor (closure captures self; body at 0x1ce1ff9b0 is UNREAD); cancel the previous self+0x20 Task if any.
// Timers/delays: none in this function. Any delay constant would live in the UNREAD Task body 0x1ce1ff9b0.

// MARK: 0x1ce038a64 - release (press ended)

// 0x1ce038a64-0x1ce038a84: prologue; x19 = self (entry x20).
// 0x1ce038a88-0x1ce038abc: Logger metadata accessor (0x1d013cc00); self-isa PAC check -> x22.
// 0x1ce038ac4-0x1ce038b0c: Logger vwt size -> alloca in x20; UNREAD witness call (0x1e8d38000+0xa30); once-token 0x1e790d268 check.
// 0x1ce038b10-0x1ce038b24: UNREAD 0x1cdeb13fc (Logger static accessor).
// 0x1ce038b28-0x1ce038b3c: UNREAD witness call (x22+0x10), x0 = x20, x2 = x21.
// 0x1ce038b40-0x1ce038b5c: logObject (0x1d013cbe0), default type (0x1d013e0f0), os_log_type_enabled.
// 0x1ce038b5c-0x1ce038bac (enabled): os_log_impl(dso 0x1cdeaa000, log, default, "TransportControls.LongPressManager registered press ended.", buf, 2); free; release.
// 0x1ce038bac-0x1ce038bc4 (enabled) and 0x1ce038bc8-0x1ce038be0 (disabled): UNREAD witness call (x22+0x8) with x0 = x20, x1 = x21.
// 0x1ce038be4-0x1ce038bec: t = self+0x20; self+0x20 = nil.
// 0x1ce038bec-0x1ce038c14: if t != nil: UNREAD load 0x1e0169000+0x430 (Task type) ; Task.cancel(t) (0x1d013dc10); release t.
// 0x1ce038c18-0x1ce038c20: if self+0x1a != 1: goto end (0x1ce038ce4).
// 0x1ce038c24-0x1ce038c34: subj = self+0x10; stack value = 2 (UInt8 enum); PassthroughSubject.send(value) (0x1d0147530) on subj.
//                          Meaning of enum value 2 is UNREAD (case name not in this file).
// 0x1ce038c38-0x1ce038c40: if self+0x18 != 1: self+0x18 = false (0x1ce038ce0), goto end.
// 0x1ce038c44-0x1ce038cd8: keypath = static keyPath 0x1ce1ff968 (0x1d013fd80);
//                          withMutation(of: keyPath) on the Observation registrar at self + field offset (0x1e7911000+0x978);
//                          closure 0x1ce03c5c4 (UNREAD) and helper 0x1ce039fb8 (UNREAD) computed in x5; release keypath.
// 0x1ce038ce4-0x1ce038cf8: epilogue, return.
// 0x1ce038d00-0x1ce038d1c: swift_once for the dyld token; branch back to 0x1ce038b10.
//
// Actions fired by release: os_log (default) if enabled; UNREAD witness calls; cancel and clear self+0x20 Task;
// if self+0x1a == 1: PassthroughSubject.send(2) on self+0x10; then if self+0x18 == 1: Observation withMutation on the
// keypath for the field (UNREAD closure body), else self+0x18 = false.
// Timers/delays: none in this function.
//
// Gaps (UNREAD): helpers 0x1ce03930c (touch-down), 0x1ce039fb8 and 0x1ce03c5c4 (release), Task body 0x1ce1ff9b0,
// thunk 0x1ce1ff9a8, keypath 0x1ce1ff968, the witness tables used at x24/x26/x22, and who sets self+0x1a and self+0x18.
// The enum value 2 meaning and the field names are not in this file.
#endif // wave 7
