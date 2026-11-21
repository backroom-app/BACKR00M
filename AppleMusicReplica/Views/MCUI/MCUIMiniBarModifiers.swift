
import SwiftUI
import Observation
import Foundation
import os
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate
#endif

// 0x1ce2385f0, 0x1ce2385e8
// 0x1cdedd1bc, 0x1cdedd264, 0x1cdeef2a8
// 0x1cdedd28c
// 0x1cdeb39d8, 0x1cdeb36d4
#if MCUI_APPLE_INTERNAL
extension MCUI {
    struct OpacityModifier {
        let opaqueForPlayerStyle: MCUI.NPVM.PlayerStyle
        var __playerStyle: LazyState<MCUI.NPVM.PlayerStyle>
        @Environment(MCUI.NPVM.Presentation.self) var presentation

        init(opaqueForPlayerStyle: MCUI.NPVM.PlayerStyle) {
            self.opaqueForPlayerStyle = opaqueForPlayerStyle   // 0x1cdedd1d8, 0x1cdedd238
            self.__playerStyle = LazyState(wrappedValue: .mini)   // 0x1cdedd264, 0x1cdeef2a8
            self._presentation = Environment(MCUI.NPVM.Presentation.self)  // 0x1cdedd28c
        }
    }
}

extension MCUI.OpacityModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .opacity(__playerStyle.wrappedValue == opaqueForPlayerStyle ? 1 : 0) // 0x1cdeb37f0..0x1cdeb3828
            .onAppear {   // 0x1cdeb38ac, 0x1cdeb38c4, 0x1cdf371a4, 0x1cdf36474
                let playerStyle = presentation.playerStyle                    // 0x1cdf36580..0x1cdf365d4
                MCUI.nowPlayingLogger.log("OpacityModifier for \(String(describing: opaqueForPlayerStyle), privacy: .public). Initial player style: \(String(describing: playerStyle), privacy: .public)") // 0x1cdf36690..0x1cdf3673c
                __playerStyle.wrappedValue = playerStyle                       // 0x1cdf367b4..0x1cdf367dc
            }
            .onChange(of: presentation.playerStyle, initial: false) { oldValue, newValue in   // 0x1cdeb38c8, 0x1cdeb399c, 0x1cdf37328, 0x1cdf36820
                MCUI.nowPlayingLogger.log("OpacityModifier for \(String(describing: opaqueForPlayerStyle), privacy: .public). Updated player style: \(String(describing: oldValue), privacy: .public) -> \(String(describing: newValue), privacy: .public)") // 0x1cdf36934..0x1cdf36ad0
                __playerStyle.wrappedValue = newValue                          // 0x1cdf36b3c..0x1cdf36b64
            }
    }
}
#endif

// 0x1ce24a858, 0x1ce24a850
// 0x1ce17c700, 0x1ce17c5c4, 0x1ce0ae700, 0x1ce0ae860
// 0x1ce17c748, 0x1ce214400, 0x1cdee94dc, 0x1cdedb378
// 0x1cdedb390, 0x1cdee365c, 0x1ce1ec610, 0x1ee69db18
extension MCUI {
    // 0x1ce2385a0
    struct __Key_nowPlayingPlacement: EnvironmentKey {   // 0x1ce2385a8
        static var defaultValue: NPVM.PlayerStyle { .fullScreen }   // 0x1cdeef33c
    }
}
extension EnvironmentValues {
    var nowPlayingPlacement: MCUI.NPVM.PlayerStyle {
        get { self[MCUI.__Key_nowPlayingPlacement.self] }                       // 0x1cdedb378..0x1cdedb3a8
        set { self[MCUI.__Key_nowPlayingPlacement.self] = newValue }   // 0x1ce1f9cf0
    }
}
extension MCUI {
    struct AutomationModifier: ViewModifier {
        let identifier: String
        let attributes: [String]
        // 0x1ce214400, 0x1ce1f9cf0, 0x1cdedb378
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

extension View {
    // 0x1cdee9428
    func fn_1cdee9428(_ identifier: String, attributes: [String]) -> some View {
        modifier(MCUI.AutomationModifier(identifier: identifier, attributes: attributes))
    }
}

// 0x1ce2393d8
// 0x1ce2393d8, 0x1ce239414
#if MCUI_NEEDS_MCUI
extension MCUI {
    struct MetadataInteractionModifier<A: NowPlayingController> {
        enum Transform {   // 0x1ce239414
            case button(source: NPVM.MetadataButtonAction.Source?)
            case none
        }
        let transform: Transform   // 0x1ce2393d8
        init(transform: Transform) { self.transform = transform }              // 0x1cdf55590..0x1cdf55598
    }
}
#endif
// 0x1cdf5563c, 0x1cdf551f0, 0x1cdf553bc, 0x1cdf55408
// 0x1cdf554e4, 0x1cdf5559c, 0x1cdf55570

// 0x1ce24ab7c
// 0x1ce24ab7c
// 0x1ce2349cf
#if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
extension MCUI {
    struct ExpandsNowPlayingModifier<A: NowPlayingController>: ViewModifier {
        var _tapExcludedGeometries: LazyState2<TapExcludedGeometries>
        @RootController<A> var controller   // 0x1cdedced8
        @EnvironmentObject var viewController: NowPlayingViewControllerProxy<A>   // 0x1cdedcf24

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
                    // 0x1ce18578c
                    fn_1ce1bdac0(viewController, _tapExcludedGeometries.wrappedValue)
                }
                .onDisappear {                                                   // 0x1cdec6fb0
                    fn_1ce1bdac0(viewController, nil)                            // 0x1ce18586c
                }
                .simultaneousGesture(                                            // 0x1cdec7198
                    DragGesture(minimumDistance: 50, coordinateSpace: .local)    // 0x1cdec7014
                        .onEnded { value in                                      // 0x1cdec70e8
                            // 0x1ce185930
                            guard value.translation.height < 0 else { return }    // 0x1ce18595c
                            controller.fn_1ce12a50c(to: .fullScreen, animated: true)   // 0x1ce12a50c
                        },
                    including: .all)                                             // 0x1cdec7110
        }
    }
}
#endif
// 0x1cdedce74
// 0x1cdedf15c, 0x1ce185240, 0x1cdedf7a0, 0x1cdec6414
// 0x1cdec6c98

// 0x1ce249810
// 0x1ce1f9a40
// UNREAD 0x1cdecf388

// 0x1ce24abc0, 0x1ce24abb8
// 0x1ce24abc0
#if MCUI_APPLE_INTERNAL
extension MCUI {
    struct RegisterExcludedGeometryModifier: ViewModifier {
        let geometry: ReferenceWritableKeyPath<TapExcludedGeometries, CGRect?>
        @Environment(TapExcludedGeometries.self) var tapExcludedGeometries
        var __frame: LazyState<CGRect?>
        func body(content: Content) -> some View {
            content
                .onGeometryChange(for: CGRect.self, of: { proxy in fn_1cdee28dc(proxy) }, action: { value in
                    // 0x1ce186374
                    __frame.wrappedValue = value
                })
                .onChange(of: __frame.wrappedValue, initial: true) { _, _ in
                    tapExcludedGeometries[keyPath: geometry] = __frame.wrappedValue // 0x1ce185a40
                }
                .onDisappear {
                    // 0x1ce186518
                    tapExcludedGeometries[keyPath: geometry] = nil
                }
        }
    }
}

// 0x1cdee28dc
func fn_1cdee28dc(_ proxy: GeometryProxy) -> CGRect {
    proxy.frame(in: .named("MediaCoreUI.NowPlaying.MiniPlayer.TapExcludedGeometries"))
}

#endif

#if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
// 0x1ce1bdac0
func fn_1ce1bdac0<A: MCUI.NowPlayingController>(_ proxy: MCUI.NowPlayingViewControllerProxy<A>, _ value: MCUI.TapExcludedGeometries?) {
    if let viewController = proxy.viewController {                               // 0x1ce1bdae0
        fn_1ce1baf24(viewController, value)                                      // 0x1ce1bdb0c, 0x1ce1bdb14
    }
}

// 0x1ce1baf24
func fn_1ce1baf24<A: MCUI.NowPlayingController>(_ viewController: MCUI.NowPlayingViewController<A>, _ value: MCUI.TapExcludedGeometries?) {
    viewController.miniPlayerAccessoryControlsGeometry = value
}
#endif

// 0x1ce24aad4
// 0x1ce24aad4
// 0x1ce185e6c, 0x1ce185d04
// 0x1ce185240, 0x1ce1852a0, 0x1ce185290
#if MCUI_UNREAD
extension MCUI.TapExcludedGeometries: CustomDebugStringConvertible {
    var debugDescription: String {                                            // 0x1ce185d04..0x1ce185e68
        "(leadingAccessories: \(leadingAccessories.map { String(describing: $0) } ?? "nil"), trailingAccessories: \(trailingAccessories.map { String(describing: $0) } ?? "nil"))"
    }
}
#endif
// 0x1ce185240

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

#if MCUI_UNREAD
// 0x1cdecf388, 0x1cdebf4ec
// 0x1cdecf388, 0x1cdebf4ec
// 0x1cdecf388, 0x1cdebf4ec

extension ApplyingWidthConstraints {
    // 0x1cdebf4ec
    func body(content: Content) -> some View {
        // 0x1cdebf510, 0x1cdebf518
        // 0x1cdecf38c

        // 0x1cdebf52c, 0x1cdebf57c
        // 0x1cdebf580, 0x1cdebf590
        // 0x1cdebf594, 0x1cdeb0b54, 0x1e790c000, 0x1ce211000
        // 0x1cdebf5a8, 0x1cdebf5e4
        // 0x1cdebf5e8
        let layoutTag = unread_1cdeb2e54(self.layout)   // 0x1cdeb2e54

        var phoneOrOther: UInt8
        if layoutTag == 4 || layoutTag > 1 {
            // 0x1cdebf674, 0x1cdebf698
            // 0x1cdeb0b54, 0x1d014c880
            phoneOrOther = self.regularConstraint.wrappedValue
        } else {
            // 0x1cdebf60c, 0x1cdebcc98
            let windowProps = self.windowProperties   // 0x1cdebcc98
            // 0x1cdebf620, 0x1cdebf628, 0x1ce211000, 0x1d013fd80
            // 0x1cdebf630, 0x1cdebf63c, 0x1e7911000
            // 0x1cdebf640-0x1cdebf650  0x1cdecfbd0 (UNREAD, address-only) -> ObservationRegistrar.access(keyPath:)  // 0x1d0143930
            observationAccess(keyPath: /* 0x1ce211000+0x818 */ kpWindowProps, on: windowProps)
            // 0x1cdebf658
            let flag = windowProps.flagAt0x48
            // 0x1cdebf664, 0x1cdebf670
            phoneOrOther = flag != 1 ? 2 : 1
        }

        // 0x1cdebf69c, 0x1cdebf6a4, 0x1ce211000
        // 0x1cdebf6ac, 0x1cdeb0b54, 0x1ce211000
        // UNREAD 0x1cdebf6c4, 0x1cdebf6d8
        // UNREAD 0x1cdebf6dc, 0x1cdebf6e8
        let resultBuffer = /* UNREAD witness blraa */ fillBuffer(content, into: resultBuffer)

        // 0x1cdebf700, 0x1cdebf708
        // 0x1cdebf708, 0x1cdebf70c
        storeOfValue(resultBuffer, keyPath: kpWidth, value: phoneOrOther)

        // UNREAD 0x1cdebf710, 0x1cdecf314
        // 0x1cdebf71c, 0x1cdebf734
        // 0x1d013fa40
        // 0x1cdeb0898
        let actionBox = unread_1cdeb0898(resultBuffer)   // 0x1cdeb0898

        // UNREAD 0x1cdebf74c, 0x1cdebf764, 0x1cdeef000
        // 0x1cdebf768, 0x1cdebf778, 0x1ce153000
        let action = Closure(fn: /* 0x1cdeef3ec */ nil, ctx: nil,
                             fn2: fn_1ce1530d4, ctx2: actionBox)   // 0x1ce1530d4

        // 0x1cdebf77c
        var ofValue = phoneOrOther

        // UNREAD 0x1cdebf780, 0x1cdecf314
        // 0x1cdebf78c, 0x1cdeb0898
        let secondBox = allocBox(size: 0x11, store: phoneOrOther)   // 0x1d013fa40
        // 0x1cdecfb18
        // UNREAD 0x1cdebf7c4, 0x1cdecfa88
        let ctxB = unread_1cdecfa88()   // 0x1cdecfa88
        // 0x1cdebf7cc, 0x1cdebf7e0, 0x1ee6b5000, 0x1ce153000
        // 0x1cdebf7e4, 0x1cdebf800
        // 0x1cdebf804, 0x1d014ba60
        return content.onChange(of: ofValue, initial: true) { _, _ in
            // UNREAD 0x1ce153000
        }
        // 0x1cdebf808, 0x1cdebf810, 0x1cdeb090c
        // 0x1cdebf814, 0x1cdebf830
    }
}

// 0x1ce153000, 0x1cdeef000
// 0x1cdecf38c, 0x1cdeb0b54, 0x1cdeb2e54, 0x1cdebcc98, 0x1cdecfbd0
// 0x1cdecf314, 0x1cdeb0898, 0x1cdecfb18, 0x1cdecfa88, 0x1cdeb090c
// 0x1cdec6c98
// 0x1cdec6cac
// 0x1cdec6d94
#endif

#if MCUI_UNREAD
// 0x1ce1865a8
// 0x1ce1852a4
// 0x1cdeb13fc
// 0x1ce186624, 0x1ce18578c, 0x1ce18663c, 0x1ce18586c
// 0x1cdec6c98

// 0x1ce186624
// 0x1ce186624, 0x1ce185000, 0x1ce18578c
// 0x1ce186634, 0x1ce186654
// 0x1ce18578c

// 0x1ce18663c
// 0x1ce18663c, 0x1ce185000, 0x1ce18586c
// 0x1ce18664c, 0x1ce186654
// 0x1ce18586c
// 0x1ce185930
// 0x1ce186814, 0x1ce1868a0
// 0x1ce186814
// 0x1ce186814, 0x1cdee01b4
// 0x1ce186840
// 0x1ce186864
// 0x1ce186870
// 0x1ce186880
// 0x1ce18689c, 0x1ce185930


// 0x1cdee01b4
// 0x1ce185930

// 0x1ce185930
extension ApplyingWidthConstraints {
    // 0x1ce1530d4
    func fn_1ce1530d4(_ newValue: NowPlayingMiniPlayerAccessoryLayout.WidthConstraint) {
        // 0x1ce1522b8
        __regularConstraint.wrappedValue = newValue
    }
}

#endif

#if MCUI_UNREAD
// 0x1ce18d59c, 0x1ce1bdac0
// 0x1ce18578c

// 0x1ce185790, 0x1ce1857a4
// 0x1ce1857a8, 0x1ce1857b0
// 0x1ce1857b4, 0x1ce1857b8, 0x1cdee01b4
// 0x1ce1857bc, 0x1ce1857c4
// UNREAD 0x1ce1857c4
// 0x1ce1857c8, 0x1ce1857d4, 0x1cded8670
// 0x1ce1857dc, 0x1ce1857f4, 0x1ce217000
// 0x1ce1857fc, 0x1ce185808, 0x1ce18d59c
// 0x1ce185810, 0x1ce185814, 0x1cdee1afc
// 0x1ce185818, 0x1ce185820, 0x1ee6b7000
// 0x1ce185824
// 0x1ce185828, 0x1ce185838, 0x1e790c000, 0x1ce215000, 0x1cdeb0b54
// 0x1ce18583c, 0x1ce185840
// UNREAD 0x1cdeb0b54
// 0x1ce185844, 0x1ce185850
// 0x1ce185854, 0x1ce185868

// 0x1cdee01b4, 0x1cded8670, 0x1ce18d59c, 0x1cdee1afc
// 0x1cdeb0b54, 0x1ce1bdac0
// UNREAD 0x1cdee1afc, 0x1cdeb0b54
// 0x1ce18d59c
// 0x1ce18586c
// 0x1cdee01b4
// 0x1cded8670
// 0x1ce18d59c
// 0x1ce185930
// 0x1ce185964
// 0x1ce185988
// 0x1ce1522b8
// 0x1ce1522e0
#endif

// 0x1ce18d59c
// 0x1ce18d5a4
