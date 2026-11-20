// Access: Apple declares OpacityModifier, AutomationModifier and RegisterExcludedGeometryModifier file-private (types.tsv 4th column);
// here they are internal in `MCUI` so other MCUI files can use them (same convention as MCUIArtworkModifiers.swift line 1).
// Literal port of MediaCoreUI (iOS 27.0.1, 24A446) mini-bar ViewModifiers. Every line cites the address it was read from.
// Gates for binary-only symbols and incomplete portions (no public substitutes):
//   MCUI_APPLE_INTERNAL  SwiftUI.LazyState / LazyState2 via `import SwiftUIPrivate` (exact Apple symbols; no public look-alike; no #else).
//   MCUI_NEEDS_MCUI      needs NowPlayingController / RootController / NowPlayingViewControllerProxy (declared only under that gate).
//   MCUI_UNREAD          a frame or body that is not read yet. This code is not compiled until its read is finished.

import SwiftUI
import Observation
import Foundation
import os
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate
#endif

// MARK: - OpacityModifier (descriptor 0x1ce2385f0; Apple: fileprivate, anonymous parent 0x1ce2385e8)
// Fields, descriptor order (types resolved through indirect refs):
//   opaqueForPlayerStyle  NowPlayingViewModel.PlayerStyle                        1 byte at +0
//   __playerStyle         SwiftUI.LazyState<PlayerStyle>                         (SwiftUIPrivate)
//   _presentation         SwiftUI.Environment<NowPlayingViewModel.Presentation>  (Observable overload)
// init 0x1cdedd1bc: strb of the indirect PlayerStyle arg into +0. LazyState(wrappedValue:) 0x1cdedd264 with autoclosure 0x1cdeef2a8
//   (stores byte 0 = .mini). Environment(Presentation.self) 0x1cdedd28c. The init label is taken from the field name (usage at
//   MCUINowPlayingView.swift:222 is not verified against the binary).
// bodytype: some(onChange)<ModifiedContent<ModifiedContent<_ViewModifier_Content<OpacityModifier>, _OpacityEffect>, _AppearanceActionModifier>, NowPlayingViewModel.PlayerStyle>
// body(content:) witness 0x1cdeb39d8 -> thunk to 0x1cdeb36d4.
#if MCUI_APPLE_INTERNAL
extension MCUI {
    struct OpacityModifier {
        let opaqueForPlayerStyle: MCUI.NPVM.PlayerStyle
        var __playerStyle: LazyState<MCUI.NPVM.PlayerStyle>                // Apple `_playerStyle` wrapper storage
        @Environment(MCUI.NPVM.Presentation.self) var presentation       // storage _presentation

        init(opaqueForPlayerStyle: MCUI.NPVM.PlayerStyle) {
            self.opaqueForPlayerStyle = opaqueForPlayerStyle                // 0x1cdedd1d8..0x1cdedd238 (strb at +0)
            self.__playerStyle = LazyState(wrappedValue: .mini)             // 0x1cdedd264; autoclosure 0x1cdeef2a8 returns case 0
            self._presentation = Environment(MCUI.NPVM.Presentation.self)  // 0x1cdedd28c
        }
    }
}

extension MCUI.OpacityModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .opacity(__playerStyle.wrappedValue == opaqueForPlayerStyle ? 1 : 0) // 0x1cdeb37f0..0x1cdeb3828
            .onAppear {                                                        // 0x1cdeb38ac..0x1cdeb38c4; 0x1cdf371a4 -> 0x1cdf36474
                let playerStyle = presentation.playerStyle                    // 0x1cdf36580..0x1cdf365d4
                MCUI.nowPlayingLogger.log("OpacityModifier for \(String(describing: opaqueForPlayerStyle), privacy: .public). Initial player style: \(String(describing: playerStyle), privacy: .public)") // 0x1cdf36690..0x1cdf3673c
                __playerStyle.wrappedValue = playerStyle                       // 0x1cdf367b4..0x1cdf367dc
            }
            .onChange(of: presentation.playerStyle, initial: false) { oldValue, newValue in // 0x1cdeb38c8..0x1cdeb399c; 0x1cdf37328 -> 0x1cdf36820
                MCUI.nowPlayingLogger.log("OpacityModifier for \(String(describing: opaqueForPlayerStyle), privacy: .public). Updated player style: \(String(describing: oldValue), privacy: .public) -> \(String(describing: newValue), privacy: .public)") // 0x1cdf36934..0x1cdf36ad0
                __playerStyle.wrappedValue = newValue                          // 0x1cdf36b3c..0x1cdf36b64
            }
    }
}
#endif

// MARK: - AutomationModifier (descriptor 0x1ce24a858; Apple: fileprivate, anonymous parent 0x1ce24a850)
// Fields: identifier: String; attributes: [String]; _placement: SwiftUI.Environment<PlayerStyle> (Apple: @Environment(\.playerStyle)).
// bodytype: ModifiedContent<_ViewModifier_Content<AutomationModifier>, AccessibilityAttachmentModifier>
// body witness 0x1ce17c700 -> 0x1ce17c5c4; identifier construction 0x1ce0ae700; bundle prefix 0x1ce0ae860.
// 0x1ce17c748 initializes placement with keypath 0x1ce214400 -> 0x1cdee94dc -> 0x1cdedb378.
// Getter 0x1cdedb390 uses witness accessor 0x1cdee365c, witness 0x1ce1ec610, metadata 0x1ee69db18.
extension MCUI {
    // Apple: fileprivate (anonymous parent 0x1ce2385a0); internal for the split port.
    struct __Key_nowPlayingPlacement: EnvironmentKey {                          // descriptor 0x1ce2385a8
        static var defaultValue: NPVM.PlayerStyle { .fullScreen }              // 0x1cdeef33c: byte 1
    }
}
extension EnvironmentValues {
    var nowPlayingPlacement: MCUI.NPVM.PlayerStyle {
        get { self[MCUI.__Key_nowPlayingPlacement.self] }                       // 0x1cdedb378..0x1cdedb3a8
        set { self[MCUI.__Key_nowPlayingPlacement.self] = newValue }            // same writable keypath 0x1ce1f9cf0
    }
}
extension MCUI {
    struct AutomationModifier: ViewModifier {
        let identifier: String
        let attributes: [String]
        // Both 0x1ce214400 and 0x1ce1f9cf0 read EnvironmentValues -> NPVM.PlayerStyle through 0x1cdedb378.
        @Environment(\.nowPlayingPlacement) var placement: MCUI.NPVM.PlayerStyle

        func body(content: Content) -> some View {
            let prefix = Bundle.main.bundleIdentifier?.split(separator: ".").last.map { String($0) }
                ?? Bundle.main.executableURL?.lastPathComponent ?? "MediaCoreUI" // 0x1ce0ae860..0x1ce0aeb20
            let name = (placement == .mini ? "miniPlayer" : "nowPlaying") + "." + identifier // 0x1ce17c608..0x1ce17c684
            let automationIdentifier = prefix + "." + name
                + (attributes.isEmpty ? "" : "[" + attributes.joined(separator: ",") + "]") // 0x1ce0ae724..0x1ce0ae844
            return content.accessibilityIdentifier(automationIdentifier) // 0x1ce17c6c4
        }
    }
}

// MARK: - NowPlayingView.MetadataInteractionModifier<A> (descriptor 0x1ce2393d8)
// FRAME (0x1ce2393d8): transform: Transform; enum descriptor 0x1ce239414: button(source: NPVM.MetadataButtonAction.Source?), none.
// bodytype: _ConditionalContent<ModifiedContent<_ViewModifier_Content<NowPlayingView.MetadataInteractionModifier<A>>, ButtonModifier<A>>, _ViewModifier_Content<NowPlayingView.MetadataInteractionModifier<A>>>
#if MCUI_NEEDS_MCUI
extension MCUI {
    struct MetadataInteractionModifier<A: NowPlayingController> {
        enum Transform {                                                       // 0x1ce239414 (button payload tags 0/1/2; none = 3)
            case button(source: NPVM.MetadataButtonAction.Source?)
            case none
        }
        let transform: Transform                                               // field record 0x1ce2393d8
        init(transform: Transform) { self.transform = transform }              // 0x1cdf55590..0x1cdf55598
    }
}
#endif
// Body witness 0x1cdf5563c -> 0x1cdf551f0: transform == .none returns content (0x1cdf553bc..0x1cdf55408);
// .button(source:) applies ButtonModifier<A> built by 0x1cdf554e4 (source at +0, LazyState2 action 0x1cdf5559c, RootController() 0x1cdf55570).
// UNREAD 0x1cdf554e4 external ButtonModifier initializer surface (owned by mini-bar buttons builder); body waits for its declaration.

// MARK: - NowPlayingView.ExpandsNowPlayingModifier<A> (descriptor 0x1ce24ab7c)
// FRAME 0x1ce24ab7c: _tapExcludedGeometries: SwiftUI.LazyState2<TapExcludedGeometries>,
// _controller: RootController<A>, _viewController: EnvironmentObject<NowPlayingViewControllerProxy<A>>.
// bodytype: bodytype.py failed with IndexError on a generic substitution (associated witness 0x1ce2349cf).
#if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
extension MCUI {
    struct ExpandsNowPlayingModifier<A: NowPlayingController>: ViewModifier {
        var _tapExcludedGeometries: LazyState2<TapExcludedGeometries>           // field 0; exact SwiftUIPrivate symbol
        @RootController<A> var controller                                     // field 1, init 0x1cdedced8
        @EnvironmentObject var viewController: NowPlayingViewControllerProxy<A> // field 2, init 0x1cdedcf24

        // 0x1cdec6414
        func body(content: Content) -> some View {
            let tapExcludedGeometries = _tapExcludedGeometries.wrappedValue       // 0x1cdec6b58
            return content
                .environment(tapExcludedGeometries)                              // 0x1cdec6b80
                .contentShape(Rectangle())                                       // 0x1cdec6bb8
                .onTapGesture(count: 1, coordinateSpace: .local) { point in       // 0x1cdec6cc4
                    let excluded = (tapExcludedGeometries.leadingAccessories ?? .zero).contains(point)   // 0x1ce185444
                        || (tapExcludedGeometries.trailingAccessories ?? .zero).contains(point)          // 0x1ce185494
                    MCUI.nowPlayingLogger.log("Mini player received tap at \(String(describing: point), privacy: .public). Will expand = \(!excluded, privacy: .public) based on excluded tap areas: \(String(describing: tapExcludedGeometries), privacy: .public).")   // 0x1ce185664
                    if !excluded {                                           // 0x1ce1856c0
                        controller.fn_1ce12a50c(to: .fullScreen, animated: true)   // 0x1ce12a50c
                    }
                }
                .coordinateSpace(name: "MediaCoreUI.NowPlaying.MiniPlayer.TapExcludedGeometries")
                .onAppear {                                                      // 0x1cdec6ec4
                    unread_1ce18578c(tapExcludedGeometries)                       // 0x1ce18578c
                }
                .onDisappear {                                                   // 0x1cdec6fb0
                    unread_1ce18586c(tapExcludedGeometries)                       // 0x1ce18586c
                }
                .simultaneousGesture(                                            // 0x1cdec7198
                    DragGesture(minimumDistance: 50, coordinateSpace: .local)    // 0x1cdec7014
                        .onEnded { value in                                      // 0x1cdec70e8
                            guard value.translation.height < 0 else { return }    // 0x1ce18595c
                            controller.fn_1ce12a50c(to: .fullScreen, animated: true)   // 0x1ce12a50c
                        },
                    including: .all)                                             // 0x1cdec7110
        }
    }
}
#endif
// init 0x1cdedce74 takes A metadata and witness ONLY, not a controller instance; the mini content call site must use init().
// LazyState2 builder 0x1cdedf15c captures closure 0x1ce185240; body witness 0x1cdedf7a0 -> 0x1cdec6414.
// Body starts with .environment(tapExcludedGeometries), .contentShape(Rectangle()), then DragGesture in local space.
// UNREAD 0x1cdec6c98 remainder of gesture setup/action bodies.

// MARK: - ApplyingWidthConstraints (descriptor 0x1ce249810)
// Fields: _layout: Environment<DeviceMetrics.Layout?> (keypath; the existing \.mcuiDeviceMetrics.layout at MCUIArtwork.swift:152 is not verified against Apple's keypath 0x1ce1f9a40);
//   _windowProperties: Environment<NPVM.WindowProperties> (Observable overload);
//   __regularConstraint: LazyState<NowPlayingMiniPlayerAccessoryLayout.WidthConstraint> (types.tsv 791; the parent NowPlayingMiniPlayerAccessoryLayout is not declared in MCUI).
// body witness 0x1cdecf388 is NOT READ. UNREAD.

// MARK: - RegisterExcludedGeometryModifier (descriptor 0x1ce24abc0; Apple: fileprivate, anonymous parent 0x1ce24abb8)
// FRAME 0x1ce24abc0: geometry, _tapExcludedGeometries, __frame (in this order).
// bodytype: ModifiedContent <y> some(onChange)<ModifiedContent<_ViewModifier_Content<RegisterExcludedGeometryModifier>, _GeometryActionModifier<CGRect, CGRect, SQ, <?1>, <?2>, <?C>, <?o>, <?r>, <?e>>, <?r>, <?a>, <?p>, <?h>, <?i>, <?c>, <?s><<?H>, <?C>, <?g>>>, Optional<CGRect>, Optional<CGRect>, SQ, <?H>, <?P>, CGRect, SQ, _GeometryActionModifier<CGRect, CGRect, SQ, <?1>, <?2>, <?C>, <?o>, <?r>, <?e>><<?H>, <?C>, <?H>, <?C>, <?g>, <?0>>, _AppearanceActionModifier>
// Above is bodytype.py output verbatim; its renderer does not handle the repeated CoreGraphics substitutions.
#if MCUI_APPLE_INTERNAL
extension MCUI {
    struct RegisterExcludedGeometryModifier: ViewModifier {
        let geometry: ReferenceWritableKeyPath<TapExcludedGeometries, CGRect?> // descriptor field 0
        @Environment(TapExcludedGeometries.self) var tapExcludedGeometries    // descriptor field 1; Observable environment overload
        var __frame: LazyState<CGRect?>                                      // descriptor field 2
        func body(content: Content) -> some View {
            content
                .onGeometryChange(for: CGRect.self, of: { proxy in fn_1cdee28dc(proxy) }, action: { value in
                    unread_1ce186374(value, tapExcludedGeometries, geometry)     // 0x1ce186374
                })
                .onChange(of: __frame.wrappedValue, initial: true) { _, _ in
                    unread_1ce186500()                                           // 0x1ce186500
                }
                .onDisappear {
                    unread_1ce186518()                                           // 0x1ce186518
                }
        }
    }
}

// 0x1cdee28dc
func fn_1cdee28dc(_ proxy: GeometryProxy) -> CGRect {
    proxy.frame(in: .named("MediaCoreUI.NowPlaying.MiniPlayer.TapExcludedGeometries"))
}

func unread_1ce186374(_ value: CGRect, _ tapExcludedGeometries: TapExcludedGeometries, _ geometry: ReferenceWritableKeyPath<TapExcludedGeometries, CGRect?>) { fatalError("UNREAD 0x1ce186374") }
func unread_1ce186500() { fatalError("UNREAD 0x1ce186500") }
func unread_1ce186518() { fatalError("UNREAD 0x1ce186518") }
func unread_1ce18578c(_ tapExcludedGeometries: TapExcludedGeometries) { fatalError("UNREAD 0x1ce18578c") }
func unread_1ce18586c(_ tapExcludedGeometries: TapExcludedGeometries) { fatalError("UNREAD 0x1ce18586c") }
#endif

// MARK: - TapExcludedGeometries (descriptor 0x1ce24aad4, class)
// FRAME 0x1ce24aad4: leadingAccessories: CGRect?, trailingAccessories: CGRect?, _$observationRegistrar: ObservationRegistrar.
// Debug witness 0x1ce185e6c -> 0x1ce185d04 reads the stored fields directly (no Observation access).
// init allocation 0x1ce185240..0x1ce1852a0: both optionals nil (tag 1); ObservationRegistrar.init() at 0x1ce185290.
#if MCUI_UNREAD
extension MCUI {
    @Observable final class TapExcludedGeometries {
        var leadingAccessories: CGRect? = nil                                // 0x1ce18526c..0x1ce185274
        var trailingAccessories: CGRect? = nil                               // 0x1ce185278..0x1ce185280
    }
}
extension MCUI.TapExcludedGeometries: CustomDebugStringConvertible {
    var debugDescription: String {                                            // 0x1ce185d04..0x1ce185e68
        "(leadingAccessories: \(leadingAccessories.map { String(describing: $0) } ?? "nil"), trailingAccessories: \(trailingAccessories.map { String(describing: $0) } ?? "nil"))"
    }
}
#endif
// UNREAD 0x1ce185240 class initializer and PointContainable witness. Observable environment key is supplied by SwiftUI's type-based environment overload, not a named MCUI EnvironmentKey.

extension MCUI {
    static func widthConstraintRaw(width: CGFloat) -> UInt8 {
        var raw: UInt8 = width >= 594 ? 1 : 0                                   // 0x1cdeef414
        if (width < 0 || width.isNaN) && raw == 0 { raw = 2 }                   // 0x1cdeef41c
        if width >= 640 { raw = 2 }                                             // 0x1cdeef430
        return raw                                                              // 0x1cdeef440
    }

    static func miniPlayerTapExpands(point: CGPoint, first: CGRect?, second: CGRect?) -> Bool {
        let excluded = (first ?? .zero).contains(point) || (second ?? .zero).contains(point) // 0x1ce185418
        return !excluded                                                        // 0x1ce1856f8
    }
}

#if MCUI_NEEDS_MCUI
extension MCUI {
    struct MiniPlayerSwipeModifier: ViewModifier {
        let transition: (NPVM.PlayerStyle, Bool) -> Void
        func body(content: Content) -> some View {
            content.simultaneousGesture(
                DragGesture(minimumDistance: 50, coordinateSpace: .local)       // 0x1cdec7000
                    .onEnded { value in
                        guard value.translation.height < 0 else { return }      // 0x1ce18595c
                        transition(.fullScreen, true)                           // 0x1ce1859a0
                    },
                including: .all                                                 // 0x1cdec7110
            )
        }
    }
}
#endif

// ===== Wave 3 Haiku micro-ports (Nov 16 2026). Pseudo-Swift, gated: never compiled until each is finished and checked.
#if MCUI_UNREAD
// ---- 0x1cdecf388: ApplyingWidthConstraints body (thunk -> 0x1cdebf4ec): onChange(of:initial:)
// Port of 0x1cdecf388 (thunk) -> 0x1cdebf4ec: ApplyingWidthConstraints body witness.
// Thunk: 0x1cdecf388 b 0x1cdebf4ec (no other logic on the path). Entry is in the target.
// Literal register-level port; not compilable as-is. Unnamed bl targets are address-only.

extension ApplyingWidthConstraints {
    // 0x1cdebf4ec  pacibsp / prologue: saves x19-x30; x23 = self (from x20), x27 = content (x0), x28 = indirect return (x8)
    func body(content: Content) -> some View {
        // 0x1cdebf510-0x1cdebf518  x23 = self, x27 = content, x28 = return slot
        // 0x1cdebf51c-0x1cdecf38c  bl with x0 = 0  // UNREAD 0x1cdecf38c: metadata/self-type lookup, returns x0 = metadata
        let selfMeta = /* UNREAD 0x1cdecf38c */ metadataForSelf()

        // 0x1cdebf52c-0x1cdebf57c  signed-pointer (autda) loads of the metadata vtable slot at +0x40 (instance size)
        // 0x1cdebf580-0x1cdebf590  dynamic stack alloc of size(+0x40) rounded to 16 -> x24 (value buffer)
        // 0x1cdebf594-0x1cdeb0b54  bl with adrp targets 0x1e790c000+0xae0 / 0x1ce211000+0x7a8  // address-only: unnamed
        // 0x1cdebf5a8-0x1cdebf5e4  second dynamic alloc of metadata size -> x22 (result buffer); x20 unchanged
        // 0x1cdebf5e8-0x1cdeb2e54  reads _layout: x0 = [self+0], x1 = [self+8]
        //   // UNREAD 0x1cdeb2e54: Environment<DeviceMetrics.Layout?> getter; writes tag byte to x29-0x51
        let layoutTag = /* UNREAD 0x1cdeb2e54 */ readLayoutTag(self.layout)

        var phoneOrOther: UInt8   // w20
        if layoutTag == 4 || layoutTag > 1 {
            // 0x1cdebf674-0x1cdebf698  LazyState path
            // x19 = [x20+0x18] (signed offset into self), x20 = self + x19
            // 0x1cdeb0b54 (address-only), 0x1d014c880 = SwiftUI.LazyState.wrappedValue getter
            phoneOrOther = self.regularConstraint.wrappedValue   // w20 = byte at x29-0x52
        } else {
            // 0x1cdebf60c-0x1cdebcc98  _windowProperties: x0 = [self+0x10], x1 = [self+0x18]
            //   // UNREAD 0x1cdebcc98: Environment<WindowProperties> getter, returns x0 = WindowProperties
            let windowProps = /* UNREAD 0x1cdebcc98 */ readWindowProperties(self.windowProperties)
            // 0x1cdebf620-0x1cdebf628  keypath 0x1ce211000+0x818 via swift_getKeyPath (0x1d013fd80)
            // 0x1cdebf630-0x1cdebf63c  x20 = windowProps + [0x1e7911000+0x7b0]  (field offset)
            // 0x1cdebf640-0x1cdebf650  0x1cdecfbd0 (UNREAD, address-only) -> ObservationRegistrar.access(keyPath:)  // 0x1d0143930
            observationAccess(keyPath: /* 0x1ce211000+0x818 */ kpWindowProps, on: windowProps)
            // 0x1cdebf658  ldrb w19, [windowProps+0x48]  // the Bool/enum property
            let flag = windowProps.flagAt0x48
            // 0x1cdebf664-0x1cdebf670  cinc: w20 = (flag != 1) ? 2 : 1
            phoneOrOther = flag != 1 ? 2 : 1
        }

        // 0x1cdebf69c-0x1cdebf6a4  keypath 0x1ce211000+0x7b0 via swift_getKeyPath
        // 0x1cdebf6ac-0x1cdeb0b54  metadata 0x1ce211000+0x7f0 (address-only)
        // 0x1cdebf6c4-0x1cdebf6d8  witness load via autda, slot +0x10 -> x8   // UNREAD: witness method for DeviceMetrics/Layout key
        // 0x1cdebf6dc-0x1cdebf6e8  blraa x8: fills x22 buffer from content (x0 = x22, x1 = x27)  // UNREAD: witness target, address unknown
        let resultBuffer = /* UNREAD witness blraa */ fillBuffer(content, into: resultBuffer)

        // 0x1cdebf700-0x1cdebf708  field offset from metadata +0x24 -> x8 = x22 + off
        // 0x1cdebf708-0x1cdebf70c  store keypath pointer (x19) at [x8] and phoneOrOther (w20) at [x8+8]
        //   // the stored pair is the onChange `of:` value (keypath + tag byte)
        storeOfValue(resultBuffer, keyPath: kpWidth, value: phoneOrOther)

        // 0x1cdebf710-0x1cdecf314  bl (UNREAD 0x1cdecf314): retains/copies x23 (self) and x24 (buffer)
        // 0x1cdebf71c-0x1cdebf734  alloc size: x26 = field size (ldrb at [x26+0x50]), x27 = aligned start, x25 = closure ctx size
        // 0x1d013fa40 = swift_allocObject(box, size, align)  -> x19
        // 0x1cdeb0898 (address-only) copies x24 into box at x1 = x0 + x27
        let actionBox = allocAndCopy(/* UNREAD 0x1cdeb0898 */ capture: resultBuffer)

        // 0x1cdebf74c-0x1cdebf764  stp of a signed fn ptr (0x1cdeef000+0x3ec) with null context -> [x22 + off]  // UNREAD: fn ptr target, address-only
        // 0x1cdebf768-0x1cdebf778  stp of signed fn ptr (0x1ce153000+0xd4) with context x19 -> [x22 + off+0x10]  // the action closure
        let action = Closure(fn: /* UNREAD 0x1cdeef000+0x3ec */ nil, ctx: nil,
                             fn2: /* UNREAD 0x1ce153000+0xd4 */ nil, ctx2: actionBox)

        // 0x1cdebf77c  sturb w20 -> x29-0x53  (value passed by address to onChange)
        var ofValue = phoneOrOther

        // 0x1cdebf780-0x1cdecf314  bl (UNREAD 0x1cdecf314) copies self again
        // 0x1cdebf78c-0x1cdeb0898 : second box alloc (size x23 = aligned 0x11), x0 = box, stores w20 at [box+0x10]
        let secondBox = allocBox(size: 0x11, store: phoneOrOther)   // 0x1d013fa40 swift_allocObject
        // 0x1cdebf7bc-0x1cdecfb18  bl UNREAD: builds x20 = a witness/context argument
        let ctxA = /* UNREAD 0x1cdecfb18 */ makeContextA()
        // 0x1cdebf7c4-0x1cdecfa88  bl UNREAD: builds x7 = a witness/context argument
        let ctxB = /* UNREAD 0x1cdecfa88 */ makeContextB()
        // 0x1cdebf7cc-0x1cdebf7e0  x5 = 0x1ee6b5000+0xed8 (metadata), x16 = signed fn 0x1ce153000+0x144 (key path comparator)
        // 0x1cdebf7e4-0x1cdebf800  args: x0 = &ofValue, x1 = 1 (initial: true), x2 = comparator, x3 = secondBox,
        //                          x4 = resultBuffer metadata, x6 = ctxB, x8 = x28 (indirect return), x20 = x22
        // 0x1cdebf804  bl 0x1d014ba60 = SwiftUI.View.onChange(of:initial:_:) (Equatable value, initial: true, action)
        //   result: some View written to x28 (return slot)
        // Final return is the onChange result over `content`: x28 holds `content.onChange(of: ofValue, initial: true, ...)`
        return content.onChange(of: ofValue, initial: true) { _, _ in
            // UNREAD: action body is the closure at 0x1ce153000+0xd4 (not decoded here)
        }
        // 0x1cdebf808-0x1cdebf810  release x19 box, deallocate x22 buffer (0x1cdeb090c)
        // 0x1cdebf814-0x1cdebf830  epilogue, retab
    }
}

// Notes:
// - Unknown: exact type/name of the onChange `of:` value (x19 keypath + w20 byte); it is a 2-state value: 1 or 2.
// - Unknown: which closure 0x1ce153000+0xd4 and 0x1cdeef000+0x3ec are (not decoded; no further disassembly done).
// - Unknown: all unnamed bl targets (0x1cdecf38c, 0x1cdeb0b54, 0x1cdeb2e54, 0x1cdebcc98, 0x1cdecfbd0,
//   0x1cdecf314, 0x1cdeb0898, 0x1cdecfb18, 0x1cdecfa88, 0x1cdeb090c) are address-only, not named.
// ---- 0x1cdec6c98: mini player gesture setup: tap, coordinateSpace, onAppear/Disappear, DragGesture(min 50).onEnded, simultaneousGesture
// Port of MediaCoreUI 0x1cdec6c98, line by line, from d-1cdec6c98.s (lines 2-347).
// NOT compilable. Register-level detail is in comments. Unnamed closures and
// witness calls are given by address only. Nothing guessed.
//
// Shape: the view value flows through a chain of modifiers in this order:
//   tapGesture -> coordinateSpace(name:) -> onAppear -> onDisappear
//   -> DragGesture(onEnded) -> simultaneousGesture(.all)
// Closure bodies are not in this function; only their function pointers are.

func port_1cdec6c98<V: View>(_ view: V /* x20/x22 */) -> some View {

    // 0x1cdec6c98-0x1cdec6c9c  let local = CoordinateSpace.local
    //   bl 0x1d014a120 (CoordinateSpaceProtocol.local getter)
    let local = CoordinateSpace.local

    // 0x1cdec6cac-0x1cdec6cf4  view.onTapGesture(count: 1, coordinateSpace: local, perform: tapClosure)
    //   w0=1 (count), x2=fn 0x1ce1865a8 (signed, perform), ctx x3=x19 x4=x26 x5=x21 x6=x27
    //   UNREAD 0x1ce1865a8 body and meaning of captures x19/x26/x21/x27
    var v1 = view.onTapGesture(count: 1, coordinateSpace: local,
                               perform: { /* 0x1ce1865a8 */ _ in })   // closure body not in this function

    // 0x1cdec6cf8  swift_release(x19)            // releases a capture from setup
    // 0x1cdec6d18  blraa [x25 witness +8](x0=x25, x1=x21)
    //   UNREAD protocol witness at slot +8; not named by the .s file
    // 0x1cdec6d38  blraa [x20 witness +8](x0=x20, x1=x26)
    //   UNREAD protocol witness at slot +8
    // 0x1cdec6d3c  store (x26,x21) -> [sp-0x78], (x27,x23) -> [sp-0x68]
    //   UNREAD: these two pairs are a local value; their type is not named here
    let pair0 = (/* x26 */ 0, /* x21 */ 0)   // UNREAD type
    let pair1 = (/* x27 */ 0, /* x23 */ 0)   // UNREAD type

    // 0x1cdec6d54  x19 = swift_getOpaqueTypeConformance2(pair, mode 1)
    // 0x1cdec6d5c-0x1cdec6d74  x0 = metadata 0x1e1a78e08, x2 = [0x1e0167820], x4 = [0x1e0167830]
    //   UNREAD: the two GOT loads (x2, x4) are not named
    // 0x1cdec6d94  v1 = v1.coordinateSpace(name: x21)    // View.coordinateSpace(name:) (Hashable)
    //   x1 = name value x21 ([sp-0xd0]), x3 = Hashable conformance x19
    //   UNREAD what the name value is (x21 comes from [sp-0xd0]; origin not in this function)
    v1 = v1.coordinateSpace(name: /* x21 */ 0 as AnyHashable)

    // 0x1cdec6db4  blraa [x28 witness +8](x0=x28, x1=x21)     // UNREAD
    // 0x1cdec6dd4  blraa [x20 witness, key 0xe3ba](x0=x20, x1=[sp-0xc8], x2=x24)   // UNREAD
    // 0x1cdec6e04  swift_allocObject(0x1ee6b7ba0, size = x22+x24, align 7)
    // 0x1cdec6e18  store (x9=[sp-0x30], x8=[sp-0xf0]) at box+0x10, box+0x18
    //   UNREAD: what the box captures; closure box for the next witness call
    // 0x1cdec6e3c  blraa [x22 witness, key 0x48d8](x0=box+x22, x1=x20, x2=x23)   // UNREAD init of boxed value

    // 0x1cdec6e40-0x1cdec6e6c  x0 = metadata 0x1e790c6c0, x1 = 0x1e790c6b8, x2 = 0x1ce2151e8, x3 = 0x1e0109678 (signed)
    // 0x1cdec6e6c  bl 0x1cdebcc50 -> generic metadata accessor (unnamed)
    //   UNREAD: 0x1cdebcc50 is an unnamed bl target; result stored as x0
    // 0x1cdec6e70  [sp-0x98] = (x19, x0)
    // 0x1cdec6e90  x19 = swift_getWitnessTable(x23, x25)

    // 0x1cdec6ec4  v1 = v1.onAppear(perform: fn 0x1ce186624 (signed))
    //   x0 = fn 0x1ce186624, x1 = view x21, x2 = metadata x25, x3 = conformance x19
    //   UNREAD: the closure at 0x1ce186624 has no visible context (x20 = x26 is set, not passed)
    v1 = v1.onAppear(perform: { /* 0x1ce186624 */ })
    // 0x1cdec6ec8  swift_release(x21)
    // 0x1cdec6eec  blraa [x26 witness +8](x0=x26, x1=x25)     // UNREAD

    // 0x1cdec6f00-0x1cdec6f14  blraa [x9 witness, key 0xe3ba](x0=x26, x1=[sp-0xc8], x2=[sp-0x18])   // UNREAD
    // 0x1cdec6f30  swift_allocObject(0x1ee6b7bc8, size = x20+x24, align 7)
    // 0x1cdec6f44  store (x28, x8=[sp-0xf0]) at box+0x10, box+0x18
    // 0x1cdec6f60  blraa [x22 witness, key 0x48d8](x0=box+x20, x1=x26, x2=x25)   // UNREAD

    // 0x1cdec6f6c  [sp-0xa8] = (x19, x27 = 0x1e0109878)     // UNREAD: second conformance pair
    // 0x1cdec6f84  x19 = swift_getWitnessTable(x23 (from [sp-0xa8]), ...)

    // 0x1cdec6f98  v1 = v1.onDisappear(perform: fn 0x1ce18663c (signed))
    //   x0 = fn 0x1ce18663c, x1 = view x21, x2 = x23, x3 = x19
    //   Same shape as onAppear above (0x1ce186624)
    v1 = v1.onDisappear(perform: { /* 0x1ce18663c */ })
    // 0x1cdec6fbc  swift_release(x21)
    // 0x1cdec6fd8  blraa [x20 witness +8](x0=x20, x1=x23)     // UNREAD

    // 0x1cdec6fe8  let local2 = CoordinateSpace.local     (x21 = result)
    let local2 = CoordinateSpace.local

    // 0x1cdec7000-0x1cdec7014  let drag = DragGesture(minimumDistance: 50, coordinateSpace: local2)
    //   d0 = 0x4049000000000000 = 50.0 (CGFloat)
    //   bl 0x1d0148110 (DragGesture.init(minimumDistance:coordinateSpace:))
    let drag = DragGesture(minimumDistance: 50, coordinateSpace: local2)

    // 0x1cdec7024-0x1cdec7034  blraa [x9 witness, key 0xe3ba](x0=x26, x1=[sp-0xc8], x2=x25)   // UNREAD
    // 0x1cdec7054  swift_allocObject(0x1ee6b7bf0, size = x24+x8, align 7)
    // 0x1cdec7064  store (x28, x8=[sp-0xf0]) at box+0x10, box+0x18
    //   UNREAD: this box is the onEnded closure's captures
    // 0x1cdec707c  blraa [x22 witness, key 0x48d8](x0=box+x24, x1=x26, x2=x25)   // UNREAD

    // 0x1cdec7088-0x1cdec70b4  x1 = fn-ptr 0x1e0104a90 (signed A), x2 = 0x1e0104a88 (signed data)
    //   x3 = bl 0x1cdeefb1c(x1, x2)     // UNREAD: unnamed bl target
    // 0x1cdec70c0  x0 = fn 0x1ce186814 (signed)
    // 0x1cdec70e8  drag.onEnded(handler)   // Gesture.onEnded(_:)  (x1=drag x21, x2=x23)
    //   handler fn 0x1ce186814; its context is the box made at 0x1cdec7054..7080
    //   UNREAD: the handler body and the meaning of the captured box
    let ended = drag.onEnded({ _ in /* 0x1ce186814 */ })
    // 0x1cdec70ec  swift_release(x21)
    // 0x1cdec70fc  blraa [x20 witness +8](x0=x20, x1=x23)     // UNREAD

    // 0x1cdec7110  let mask = GestureMask.all                 // 0x1d0148160
    let mask = GestureMask.all

    // 0x1cdec7134  x19 = swift_getWitnessTable(x23 from [sp-0x88], ...)  // UNREAD which witness table

    // 0x1cdec7140-0x1cdec7168  x0 = metadata 0x1e790cde0, x1 = 0x1e790cdd8, x2 = 0x1ce2151d8,
    //   x3 = class-metadata ref 0x1e0106f98 (signed). Listing text for this symbol is garbled:
    //   "noProtocolVersionyA2EmFWC". Treat as UNREAD.
    // 0x1cdec7168  bl 0x1cdebcc50 -> metadata accessor, result x5     // UNREAD (same bl target as 0x1cdec6e6c)

    // 0x1cdec7194  v2 = v1.simultaneousGesture(ended, including: mask)
    //   View.simultaneousGesture<T: Gesture>(_:including:)
    //   x0 = view x22, x1 = gesture value x20 (the GestureMask/result path), x2 = x23,
    //   x3 = x21 ([sp-0x50]), x4 = conformance x19, x5 = metadata from 0x1cdebcc50
    //   Note: the listing passes GestureMask.all (x20) in x1. The gesture value is [sp-0x50].
    //   Recheck with the arg order before relying on it. UNREAD exact slot mapping.
    let v2 = v1.simultaneousGesture(ended, including: mask)

    // 0x1cdec71a4  blraa [x22 witness +8](x0=x22, x1=x21)     // UNREAD
    // 0x1cdec71c4  blraa [x20 witness +8](x0=x20, x1=x23)     // UNREAD

    // 0x1cdec71dc-0x1cdec71f8  epilogue: restore sp, x29, x30, callee-saved; retab
    return v2
}
#endif // wave 3

// ===== Wave 4 Haiku micro-ports (Nov 16 2026). Pseudo-Swift / notes, gated: never compiled until finished and checked.
#if MCUI_UNREAD
// ---- 1ce1865a8: tap action (body 0x1ce1852a4): transition(to:animated: true) unless tap is inside the 2 excluded tap areas
// Literal port skeleton of MediaCoreUI 0x1ce1865a8 (onTapGesture(count:1, coordinateSpace:.local) action)
// and the body it forwards to, 0x1ce1852a4. Identifiers marked UNREAD are not established from the disassembly.
// Only the calls named by `; sym:` notes or by the disassembly are asserted here.

// 0x1ce1865a8: outer closure. Takes the tap point (v0 = x, v1 = y), fetches a context object via
// 0x1cdee01b4 (UNREAD: what it returns), reads a byte at +0x50 to compute an aligned offset into the
// captured context (x20), then tail-forwards (point, offset context) to the body.
// UNREAD 0x1cdee01b4 why: unnamed call, returns the object whose +0x50 byte gives the offset.
// UNREAD 0x1ce1865a8 offset rule: aligned-offset arithmetic `(x + 0x20) & ~x` is read literally, its meaning is not.

// 0x1ce1852a4: body. point = (tapX, tapY) from the outer closure.
func miniPlayerTapBody(point: CGPoint, context: UNREADContext /* 0x1ce1852a4 x19 = x0 */) {
    // 0x1ce185418-0x1ce185444: flag byte at state+0x30; if != 1 read CGRect at state+0x10 (d0-d3), else zero rect.
    //   0x1ce185444 CGRectContainsPoint(rectA, point) -> excludedA
    // UNREAD state name: LazyState.wrappedValue (0x1d016c1a0) gives `state` at 0x1ce1853fc.
    // UNREAD rectA meaning: "excluded tap area" per the log string.
    let excludedA = CGRectContainsPoint(rectA, point) // sym: _CGRectContainsPoint

    var excluded = excludedA
    if !excludedA {
        // 0x1ce185454-0x1ce185498: same check on the second rect at state+0x38, flag at state+0x58, else zero rect.
        // UNREAD rectB meaning.
        excluded = CGRectContainsPoint(rectB, point) // sym: _CGRectContainsPoint
    }
    // 0x1ce185498: stored to [x29-0xb4] as w27; w27 is the "excluded" bit, read later at 0x1ce1856c0/0x1ce1856f0.

    // 0x1ce1854a0-0x1ce1854b8: os_log path. Logger (0x1d013cc00 metadata, 0x1d013cbe0 logObject) and
    //   os_log_type default; logs "Mini player received tap at %s. Will expand = %d based on excluded tap areas: %s."
    //   with expand = !excluded. Log formatting/logging is not part of the behavior.
    // UNREAD 0x1cdeb13fc / 0x1cdf2437c / 0x1cdee1afc / 0x1cdebcb1c: string conversion of point and rect(s) for logging only.

    if !excluded {
        // 0x1ce1856f8-0x1ce185744: expand branch.
        // UNREAD 0x1cded78c8(payload, byte at +8, ...) returns `viewModel` (x21); the PlayerStyle enum is built at [x29-0xa8].
        // UNREAD the controller reference: loaded from `[x8]` where x8 = x19 + ldrsw([x19+0x24]) + captured offset (x9 = [x29-0xb0]).
        let style: UNREADPlayerStyle = UNREAD // built from 0x1cded78c8 result
        controller.transition(to: style, animated: true) // sym: _$s11MediaCoreUI20NowPlayingControllerPAAE10transition2to8animatedyAA0dE9ViewModelC11PlayerStyleO_SbtF (0x1ce12a50c)
    }
    // excluded == true: return with no transition (0x1ce185748).
}
// Summary: tap -> expand unless the point lies inside one of the two excluded rects.
// The expand call is NowPlayingController.transition(to:animated:) with animated = true.
// Not verified: the controller and style values, and the meaning of rectA/rectB. Both are UNREAD.
// ---- g-appear: onAppear 0x1ce186624 -> 0x1ce18578c, onDisappear 0x1ce18663c -> 0x1ce18586c (bodies unread)
// Port of MediaCoreUI mini player gesture closures (set up in 0x1cdec6c98).
// Status: thunks resolved, real bodies NOT yet read. No Swift written (nothing to port literally yet).

// 0x1ce186624 (onAppear action)
// 0x1ce186624 adrp x16, #0x1ce185000 ; add x16, x16, #0x78c  -> x16 = 0x1ce18578c (signed pointer, pacia key 0x336)
// 0x1ce186634 mov x0, x16 ; b 0x1ce186654 (shared pacibsp epilogue)
// UNREAD 0x1ce18578c real body of onAppear: thunk only resolves to a signed pointer; the target was not disassembled (call budget spent on the thunk pass)

// 0x1ce18663c (onDisappear action)
// 0x1ce18663c adrp x16, #0x1ce185000 ; add x16, x16, #0x86c  -> x16 = 0x1ce18586c (signed pointer, pacia key 0x336)
// 0x1ce18664c mov x0, x16 ; b 0x1ce186654 (shared pacibsp epilogue)
// UNREAD 0x1ce18586c real body of onDisappear: thunk only resolves to a signed pointer; the target was not disassembled (call budget spent on the thunk pass)
// ---- 1ce186814: drag onEnded: forwarder -> 0x1ce185930 (real logic unread)
// 0x1ce186814 (thunk, 0x1ce186814-0x1ce1868a0): prologue pacibsp/stp x22,x21,x20,x19,x29,x30; x19=x0 (self/out pointer)
// 0x1ce186814: x21,x22 = closure context [x20+0x10..0x20] (captured values, not named)
// 0x1ce186814: x0=0, x1=x21, x2=x22 -> bl 0x1cdee01b4
// 0x1ce186840: x0 = returned metadata pointer; auth check on x16 = [x0-8] (autda, brk on mismatch)
// 0x1ce186864: w8 = byte at metadata+0x50 (field offset alignment); x8 = (x8+0x20) & ~x8 ... aligned offset
// 0x1ce186870: x1 = x20 + aligned offset; x0=x19; x2=x21; x3=x22
// 0x1ce186880: epilogue (ldp x29,x30 / x20,x19 / x22,x21; autibsp)
// 0x1ce18689c: b 0x1ce185930 (tail call, forwards x0..x3 unchanged)

// Fields of DragGesture.Value read by this closure: NONE in this thunk.
// No fmov / ldr d-register float constants, no threshold, no comparison in this function.
// translation / velocity / predictedEndTranslation are not touched here; they live in the tail-call target.

// UNREAD 0x1cdee01b4 - bl callee taking (x0=0, x1=captured A, x2=captured B), returns metadata used for the field offset. Body not read; not named.
// UNREAD 0x1ce185930 - tail-call target with (x0=self, x1=context+aligned offset, x2=A, x3=B). This is where the actual onEnded logic must be (DragGesture.Value reads, thresholds). Body not read; this is the real port target.
// UNREAD 0x1cdec6c98 - not read; the modifier setup, so I could not confirm this thunk is the onEnded closure rather than another captured-context closure.
// UNREAD captured-value meaning (x21, x22 at context +0x10/+0x18) - not named; cannot say which DragGesture or state values they are.

// No Swift body written: the only logic here is a forwarding thunk, so there is nothing literal to port until 0x1ce185930 is read.
// ---- g-width: width closures: 0x1cdeef3ec buckets width <594 / <640 / else; 0x1ce1530d4 partial -> 0x1ce1522b8
// Literal port of two MediaCoreUI arm64 closures used by ApplyingWidthConstraints body (0x1cdebf4ec).
// Text-only reference, not compiled. Callee bodies not read are marked UNREAD.

// 0x1ce1530d4
// Entry: x0 saved to x19. x20 is never written in this closure, so the base it adds at 0x1ce153120 is the CALLER's x20 (caller not read).
func port_1ce1530d4(x0: UnsafeMutableRawPointer, x20FromCaller: UnsafeMutableRawPointer) {
    // 0x1ce1530d8-0x1ce1530e4: prologue, x19 = x0
    // 0x1ce1530e8-0x1ce1530ec: x0 = 0; bl 0x1cdecf38c
    let metadata = UNREAD_0x1cdecf38c_metadataAccessor(0) // UNREAD 0x1cdecf38c: target type not known
    // 0x1ce1530f0-0x1ce153110: vwt = metadata[-8] (PAC-authenticated, discriminator 0x2e3f), trap on mismatch (brk) -- kept as precondition
    let vwt = metadata.load(fromByteOffset: -8, as: UnsafeRawPointer.self) // auth step omitted, see note
    // 0x1ce153114-0x1ce15311c: alignMask = byte at vwt+0x50 (low byte of VWT flags); off = (alignMask + 0x10) & ~alignMask
    let alignMask = UInt(vwt.load(fromByteOffset: 0x50, as: UInt8.self))
    let off = (alignMask &+ 0x10) & ~alignMask
    // 0x1ce153120-0x1ce153124: x1 = x20 + off; x0 = x19
    let x1 = x20FromCaller + Int(off)
    // 0x1ce153128-0x1ce153134: epilogue, pointer-auth return
    // 0x1ce153140: tail call b 0x1ce1522b8
    UNREAD_0x1ce1522b8(x0, x1) // UNREAD 0x1ce1522b8: tail-call target not read
}

#endif // wave 4

// ===== Wave 5 Haiku micro-ports (Nov 16 2026). Pseudo-Swift / notes, gated.
#if MCUI_UNREAD
// ---- 1ce18578c: onAppear body: LazyState read, calls 0x1ce18d59c / 0x1ce1bdac0
// Literal port of MediaCoreUI 0x1ce18578c (mini player gesture modifier, onAppear action body).
// Source: d-1ce18578c.s. Not compiled. Types are placeholders; nothing is inferred beyond the asm.
// Unnamed bl targets are kept as addresses only.

// 0x1ce185790-0x1ce1857a4: prologue (pacibsp, sub sp #0x70, save x19-x24, x29/x30)
// 0x1ce1857a8-0x1ce1857b0: x19 = arg2 (x2), x21 = arg1 (x1), x20 = self (x0)
// 0x1ce1857b4-0x1ce1857b8: x0 = 0; call 0x1cdee01b4 (unnamed) -> metadata M0
// 0x1ce1857bc-0x1ce1857c4: x8 = Int32 load [M0 + 0x28]; x8 = self + x8
// 0x1ce1857c4: x22, x23 = load pair [x8]  (two words of a stored property; meaning UNREAD)
// 0x1ce1857c8-0x1ce1857d4: x0 = 0, x1 = x21, x2 = x19; call 0x1cded8670 (unnamed) -> x19
// 0x1ce1857dc-0x1ce1857f4: x16 = pacda(0x1ce217000 + 0xaf4, disc 0xc6eb); x0 = x16, x1 = x19;
//                          call _swift_getWitnessTable -> x3
// 0x1ce1857fc-0x1ce185808: x0 = x22, x1 = x23, x2 = x19, x3 = witness; call 0x1ce18d59c (unnamed) -> x19
// 0x1ce185810-0x1ce185814: x0 = 0; call 0x1cdee1afc (unnamed) -> x0
// 0x1ce185818-0x1ce185820: x8 = 0x1ee6b7000 + 0x9e0; store (x0, x8) to sp+0x20
// 0x1ce185824: call _swift_retain_x19 (retain x19)
// 0x1ce185828-0x1ce185838: x0 = 0x1e790c000 + 0xfc8, x1 = 0x1ce215000 + 0x90; call 0x1cdeb0b54 (unnamed, lazy-init style)
// 0x1ce18583c-0x1ce185840: x8 = sp+8; call $s7SwiftUI10LazyState2V12wrappedValuexvg (LazyState.wrappedValue getter)
//                          x0 at this call is whatever 0x1cdeb0b54 returned; self-argument convention UNREAD
// 0x1ce185844-0x1ce185850: x0 = sp+8; x20 = x19 (dead: x20 is restored from stack in epilogue);
//                          call 0x1ce1bdac0 (unnamed); x1 at this call is not set here: UNREAD
//                          call _swift_release_x19 (release x19)
// 0x1ce185854-0x1ce185868: epilogue (restore x19-x24, x29/x30, add sp #0x70, retab). Returns void.

// Summary of effects (from asm only):
//   reads: self stored property pair (x22, x23) at offset from metadata field 0x28; LazyState wrappedValue
//   calls: 0x1cdee01b4, 0x1cded8670, _swift_getWitnessTable, 0x1ce18d59c, 0x1cdee1afc,
//          _swift_retain, 0x1cdeb0b54, LazyState.wrappedValue getter, 0x1ce1bdac0, _swift_release
//   writes: stack only (sp+0x20, sp+8 scratch). No stores into self observed.
//   UNREAD: 0x1ce18d59c, 0x1cded8670, 0x1cdee01b4, 0x1cdee1afc, 0x1cdeb0b54, 0x1ce1bdac0 (targets unnamed; purpose not confirmed)
// ---- 1ce18586c: onDisappear body: calls 0x1ce18d59c / 0x1ce1bdac0
// Literal port of arm64 function 0x1ce18586c (MediaCoreUI).
// Source: scratchpad/d-1ce18586c.s. Role "onDisappear action of mini player gesture modifier" is from the task, NOT verified by this listing.
// Register inputs: x0 -> x21, x1 -> x20, x2 -> x19.
// Named symbols in the listing: _swift_getWitnessTable, _swift_retain_preservemost, _swift_release_preservemost. Everything else is unnamed.

// UNREAD 0x1cdee01b4: called with x0=0; its x0 result is used as a metadata pointer (ldrsw +0x28). Body not read.
// UNREAD 0x1cded8670: called with x0=0, x1=x20, x2=x19; result -> x19. Body not read.
// UNREAD 0x1ce217af4: pacda-signed address (discriminator 0xc6eb), passed as x0 to _swift_getWitnessTable. Not read.
// UNREAD 0x1ce18d59c: called with x0=x21, x1=x22, x2=x19, x3=witness table; result stored in local A. Body not read. Only possible state change in this function.
// UNREAD 0x1ce1bdac0: called with x0=&C (32-byte zeroed local buffer). Body not read. Only other possible state change.

func port_1ce18586c(x0: UnsafeRawPointer, x1: UnsafeRawPointer, x2: UnsafeRawPointer) {
    // 0x1ce185870-0x1ce18587c: prologue, saves x19-x22, x29, x30 (stack frame 0x70).
    // 0x1ce185880-0x1ce18588c: x21 = x0, x20 = x1, x19 = x2.
    var x21 = x0
    var x20 = x1
    var x19 = x2

    // 0x1ce185890-0x1ce185894: x0 = 0; call UNREAD 0x1cdee01b4 -> M0.
    let m0 = unread_1cdee01b4(0)

    // 0x1ce185898-0x1ce1858a0: off = sign-extended Int32 at M0+0x28; x8 = x21 + off; (x21, x22) = two words loaded from x8.
    let off = load_i32_sx(m0 + 0x28)
    let (w0, w1) = load_two_words(x21 + off)
    x21 = w0
    var x22 = w1

    // 0x1ce1858a4-0x1ce1858b4: x0 = 0, x1 = x20, x2 = x19; call UNREAD 0x1cded8670; x19 = result.
    x19 = unread_1cded8670(0, x20, x19)

    // 0x1ce1858b8-0x1ce1858d0: x0 = pacda(0x1ce217af4, 0xc6eb), x1 = x19; call _swift_getWitnessTable -> x3.
    let witness = swift_getWitnessTable(unread_1ce217af4_signed, x19)

    // 0x1ce1858d4-0x1ce1858e4: x0 = x21, x1 = x22, x2 = x19, x3 = witness; call UNREAD 0x1ce18d59c; store result as A (sp+8).
    let a = unread_1ce18d59c(x21, x22, x19, witness)

    // 0x1ce1858e8-0x1ce1858f4: slot B (sp+0x30) = 0; buffer C (sp+0x10..0x1f) = 0 (32 bytes). Both are locals only.
    var b: UInt = 0
    var c = [UInt8](repeating: 0, count: 32)

    // 0x1ce1858f8: x0 is still A here; call _swift_retain_preservemost(A).
    swift_retain_preservemost(a)

    // 0x1ce1858fc-0x1ce185904: x0 = &C; x20 = A (callee-saved, not passed); call UNREAD 0x1ce1bdac0(&C).
    x20 = a
    unread_1ce1bdac0(&c)

    // 0x1ce185908-0x1ce185918: x0 = A; epilogue restores x19-x22, x29, x30, frame popped.
    // 0x1ce18591c-0x1ce185928: pointer-auth return check (no logic).
    // 0x1ce18592c: tail-call _swift_release_preservemost(A).
    swift_release_preservemost(a)

    // Notes: no store into self or any field of self in this function. Only effects are the UNREAD callees
    // 0x1ce18d59c and 0x1ce1bdac0, plus the retain/release pair on A. b and x22 are dead after their stores.
    _ = b
}

// Stubs for named or helper operations. Not real implementations.
func unread_1cdee01b4(_ x0: UInt) -> UnsafeRawPointer { fatalError("UNREAD 0x1cdee01b4") }
func unread_1cded8670(_ x0: UInt, _ x1: UnsafeRawPointer, _ x2: UnsafeRawPointer) -> UnsafeRawPointer { fatalError("UNREAD 0x1cded8670") }
func unread_1ce18d59c(_ x0: UnsafeRawPointer, _ x1: UInt, _ x2: UnsafeRawPointer, _ x3: UnsafeRawPointer) -> UnsafeRawPointer { fatalError("UNREAD 0x1ce18d59c") }
func unread_1ce1bdac0(_ buf: UnsafeMutableRawPointer) { fatalError("UNREAD 0x1ce1bdac0") }
let unread_1ce217af4_signed: UnsafeRawPointer = fatalErrorPlaceholder() // UNREAD 0x1ce217af4
func swift_getWitnessTable(_ desc: UnsafeRawPointer, _ metadata: UnsafeRawPointer) -> UnsafeRawPointer { fatalError("_swift_getWitnessTable") }
func swift_retain_preservemost(_ p: UnsafeRawPointer) {}
func swift_release_preservemost(_ p: UnsafeRawPointer) {}
func load_i32_sx(_ p: UnsafeRawPointer) -> Int { 0 }
func load_two_words(_ p: UnsafeRawPointer) -> (UnsafeRawPointer, UInt) { fatalError() }
func fatalErrorPlaceholder() -> UnsafeRawPointer { fatalError() }
// ---- 1ce185930: drag onEnded: if translation.height < 0 -> transition(to: case 1, animated: true) (swipe up expands)
// Port of MediaCoreUI 0x1ce185930: body of DragGesture(minimumDistance: 50).onEnded
// Only reads: DragGesture.Value.translation (height, d1). Only float constant: 0.0.

// UNREAD 0x1ce185930-0x1ce185954: which of x0..x3 is the DragGesture.Value and which is the captured self.
// x0 -> x20, x1 -> x22 (base for field load), x2 -> x21, x3 -> x19. Signature left open on purpose.
func onEndedBody(/* UNREAD value register */ _ value: Any, /* UNREAD self register x1 */ _ selfRef: Any) {
    // 0x1ce185958: bl DragGesture.Value.translation getter (x0..x3 unchanged). Returns CGSize: d0 = width, d1 = height.
    // 0x1ce18595c: fcmp d1, #0.0
    // 0x1ce185960: b.pl 0x1ce1859b8 (skip when height >= 0; NaN also takes the skip)
    // translation.height < 0 is the only gate.
    // guard translation.height < 0 else { return }
    // Thresholds: none besides 0.0.

    // UNREAD 0x1ce185964-0x1ce185970: bl 0x1cdee01b4 with (0, x21, x19). Result used as base for ldrsw [x0, #0x24]. Callee not symbolized.
    // UNREAD 0x1ce185974-0x1ce185980: ldrsw x8, [x0, #0x24]; x8 = x22 + that offset; x0 = [x8] (8-byte ref), w1 = [x8+8] (1-byte tag). Field type not identified.
    // UNREAD 0x1ce185988-0x1ce18598c: bl 0x1cded78c8 (ref, tag, x21, x19). Result kept in x20. Callee not symbolized.

    // 0x1ce185994-0x1ce18599c: store 1 to a 1-byte stack temp; pass its address as x0. Enum case index 1; case name UNREAD.
    // 0x1ce1859a0-0x1ce1859ac: w1 = 1 (animated: true), x2 = x21, x3 = x19.
    //   bl 0x1ce12a50c = NowPlayingController protocol-extension transition(to: ViewModel.PlayerStyle, animated: Bool).
    //   UNREAD receiver: no register in the snippet holds x20 at this call, so the self-passing convention is not resolved.
    // 0x1ce1859b0-0x1ce1859b4: x0 = x20; bl swift_unknownObjectRelease (release of the 0x1cded78c8 result).
    // 0x1ce1859b8-0x1ce1859c8: epilogue, returns.
}
// ---- 1ce1522b8: width onChange: writes the new WidthConstraint into a LazyState (likely __regularConstraint)
// Literal port of arm64 0x1ce1522b8 (MediaCoreUI). Not compiled.
// Unread parts are UNREAD placeholders. Nothing here is inferred.

// 0x1ce1522b8-0x1ce1522cc  prologue: pacibsp, sub sp #0x40, save x19-x22, x29, x30. No Swift equivalent.
// 0x1ce1522d0  x19 = x1  (second arg: base pointer of the object)
// 0x1ce1522d4  w20 = *(UInt8*)x0  (first arg: pointer to a 1-byte value)
// 0x1ce1522d8-0x1ce1522dc  x0 = call 0x1cdecf38c(0)  UNREAD 0x1cdecf38c: callee body not read
// 0x1ce1522e0  x21 = Int32 load at [x0 + 0x18]  UNREAD 0x1ce1522e0: meaning of this offset not established
// 0x1ce1522e4  tmp(sp+0xf) = w20  (strb)
// 0x1ce1522e8-0x1ce1522f8  x1 = call 0x1cdeb0b54(x0 = 0x1e790c2c8, x1 = 0x1ce211720)  UNREAD: cache and accessor not read; likely type metadata, unverified
// 0x1ce1522fc-0x1ce152300  x0 = &tmp (sp+0xf)
// 0x1ce152304  x20 = x19 + x21  (address of the field inside x19)
// 0x1ce152308  call _$s7SwiftUI9LazyStateV12wrappedValuexvs(x0 = &tmp, x1 = metadata)
//              UNREAD: the self argument is not set anywhere in this excerpt (x20 is computed but not passed)
// 0x1ce15230c-0x1ce15231c  epilogue: restore regs, add sp #0x40, retab. Returns void.

func port_1ce1522b8(x0: UnsafeRawPointer, x1: UnsafeMutableRawPointer) {
    // 0x1ce1522d0
    let x19 = x1
    // 0x1ce1522d4
    let w20 = x0.load(as: UInt8.self)
    // 0x1ce1522d8-0x1ce1522e0
    let x21: Int = UNREAD_fieldOffset_0x1ce1522e0
    // 0x1ce1522e4
    var tmp: UInt8 = w20
    // 0x1ce1522e8-0x1ce1522f8
    let x1m: Any.Type = UNREAD_metadata_0x1ce1522e8
    // 0x1ce152304
    let x20 = x19 + x21
    // 0x1ce152308
    UNREAD_LazyState_wrappedValue_setter(newValue: &tmp, metadata: x1m, self: UNREAD_0x1ce152308_self_arg)
    // 0x1ce15230c-0x1ce15231c: return void
    _ = x20
}
#endif // wave 5

// ===== Wave 6 Haiku micro-ports (Nov 16 2026). Pseudo-Swift / notes, gated.
#if MCUI_UNREAD
// ---- g-w6appear: 0x1ce1bdac0: weak self -> LazyState read 0x1cdf257ac, then 0x1cdebd834(self,K1,K2); 0x1ce18d59c: nil-check then 0x1ce18d5a4
// Literal port of two arm64 functions from MediaCoreUI (mini player gesture modifier onAppear/onDisappear path).
// Not built. Unread callees are declared only, with no body, so nothing is guessed.
// Constants: K1 = adrp 0x1e7911000 + 0x7c0 = 0x1e79117c0 ; K2 = adrp 0x1ce217000 + 0xc78 = 0x1ce217c78

// Registers on entry: x0 = self (saved to x19). x20 is NOT set in this function; it is the caller's value.
// Weak field lives at x20 + 0x10.

// UNREAD 0x1cdf257ac: args (x0 = self, x1 = &tmp at sp+8, x2 = K1, x3 = K2). Reads LazyState wrappedValue into tmp? Not verified from body.
func UNREAD_0x1cdf257ac(_ self_: UnsafeMutableRawPointer, _ out: UnsafeMutableRawPointer, _ k1: UnsafeRawPointer, _ k2: UnsafeRawPointer) {}

// UNREAD 0x1ce1baf24: args (x0 = &tmp at sp+8). Cleanup of tmp. Not verified.
func UNREAD_0x1ce1baf24(_ tmp: UnsafeMutableRawPointer) {}

// UNREAD 0x1cdebd834: args (x0 = self, x1 = K1, x2 = K2). Called on BOTH paths as the final step. Likely the register/unregister point, but its body is not read.
func UNREAD_0x1cdebd834(_ self_: UnsafeMutableRawPointer, _ k1: UnsafeRawPointer, _ k2: UnsafeRawPointer) {}

// Named in dump: _swift_unknownObjectWeakLoadStrong (0x1d0140260), _objc_release_x20 (0x1d013f710).

// 0x1ce1bdac0
func fn_0x1ce1bdac0(_ self_: UnsafeMutableRawPointer, _ x20: UnsafeMutableRawPointer) {
    // weak load of x20 + 0x10 (swift_unknownObjectWeakLoadStrong)
    if let obj = swift_unknownObjectWeakLoadStrong(x20 + 0x10) {
        // obj stored in x20 (strong ref), released later via objc_release_x20
        var tmp: UnsafeMutableRawPointer? = nil   // sp+8 slot
        withUnsafeMutablePointer(to: &tmp) { p in
            UNREAD_0x1cdf257ac(self_, UnsafeMutableRawPointer(p), K1, K2)
        }
        UNREAD_0x1ce1baf24(&tmp)
        objc_release(obj)                          // _objc_release_x20
    }
    // both paths (nil and non-nil) end here
    UNREAD_0x1cdebd834(self_, K1, K2)
}

// 0x1ce18d59c  (5 lines in dump; continuation at 0x1ce18d5a4 is NOT in the file)
// 0x1ce18d59c: cbz x0, #0x1ce18d5a4 ; ret
func fn_0x1ce18d59c(_ x0: UnsafeMutableRawPointer?) {
    guard x0 == nil else { return }                // ret when x0 != 0
    // 0x1ce18d5a4: pacibsp ... body UNREAD
    UNREAD_0x1ce18d5a4()
}

// UNREAD 0x1ce18d5a4: first instruction is pacibsp; remaining body not in the dump.
func UNREAD_0x1ce18d5a4() {}

// Placeholders above: swift_unknownObjectWeakLoadStrong, objc_release, K1, K2 are referenced but not declared here.
#endif // wave 6
