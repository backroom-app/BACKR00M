// Literal port of MediaCoreUI/NowPlayingController.swift (iOS 27.0.1, 24A446). PARTIAL: see UNREAD markers.
import SwiftUI
import UIKit
import Combine
import os

extension MCUI {
    // Global os.Logger at 0x1e79267a0 (once token 0x1e790d268, initializer 0x1cdee4458): Logger(subsystem: "com.apple.amp.MediaCoreUI", category: "NowPlaying").
    // Apple's global name is not recorded (no symbol): nowPlayingLogger is ours. Subsystem/category verified at 0x1cdee4494 / movk "NowPlaying".
    static let nowPlayingLogger = Logger(subsystem: "com.apple.amp.MediaCoreUI", category: "NowPlaying")
}

// Gate MCUI_NEEDS_MCUI: the requirements name types that no MCUI file declares yet (NowPlayingViewModel class, ViewProvider, ContentLookup,
// NowPlayingFooterLayout, NowPlayingMetadataAccessoryLayout, NowPlayingMiniPlayerAccessoryLayout).
#if MCUI_NEEDS_MCUI
extension MCUI {

    // protocol descriptor 0x1ce24897c (flags 0x30043: resilient, NOT class-bound); 6 requirements. associated type names (descriptor +0x14): "Storage Lookup"
    // requirement signature: Self.Lookup: SwiftUI.View (assoc conformance 0x1ce2489ac), Self.Storage: SwiftUI.View (0x1ce2489b4)
    // Conformers in MediaCoreUI: _ViewLookupTail 0x1ce248a24, _ViewLookupNode<A, B> 0x1ce248a40 (conformance descriptors 0x1ce20ffe8 / 0x1ce210004).
    protocol ViewLookup {
        associatedtype Storage: View                                                           // type 0x1ce2489bc
        associatedtype Lookup: View                                                            // type 0x1ce2489c4
        var storage: Storage { get }                                                           // 0x1ce2489cc
        func view(atIndex: Int) -> Lookup                                                      // 0x1ce2489d4 (dispatch thunk 0x1ce13f440)
    }

    // class descriptor 0x1ce23c4f8: generic over one param constrained to NowPlayingController (metadata accessor 0x1cded78b0 takes metadata + witness table);
    // conforms Observation.Observable (allconf); one stored field `wrapped` (type = generic param, object offset +0x10, read at 0x1cded7910).
    // Generic parameter name, `let`/`var`, and `final` UNREAD (descriptor flags 0x800000d0 not decoded).
    final class NowPlayingControllerContainer<A: NowPlayingController>: Observable {
        let wrapped: A                                                                         // field record `wrapped`

        init(wrapped: A) { self.wrapped = wrapped }                                            // UNREAD: Apple's init address not looked up (the app creates the container)
    }

    // struct descriptor 0x1ce23c554, conforms SwiftUI.DynamicProperty (update witness 0x1cdee6468 = default DynamicProperty.update).
    // One stored field `_controllerContainer`: SwiftUI.Environment<NowPlayingControllerContainer<A>> (underscore name = the backing store of
    // `@Environment(NowPlayingControllerContainer<A>.self) var controllerContainer`).
    // Views name their field `_controller: RootController<A>`, i.e. RootController is used as the property wrapper `@RootController var controller`.
    // init 0x1cdebdf88 (args: A metadata + witness table only) = Environment(NowPlayingControllerContainer<A>.self) (Observable init, symbol
    //   _$s7SwiftUI11EnvironmentVyACyxGxmcRlzC11Observation10ObservableRzlufC). wrappedValue getter 0x1cded78c8 = Environment.wrappedValue getter, then
    //   container.wrapped (object +0x10) returned retained.
    @propertyWrapper
    struct RootController<A: NowPlayingController>: DynamicProperty {
        @Environment(NowPlayingControllerContainer<A>.self) private var controllerContainer   // field `_controllerContainer`

        init() {}                                                                              // 0x1cdebdf88

        var wrappedValue: A { controllerContainer.wrapped }                                    // 0x1cded78c8
    }

#if MCUI_APPLE_INTERNAL
    // class descriptor 0x1ce246b58 (flags 0x80010050), conforms Combine.ObservableObject (allconf; objectWillChange 0x1ce10f1ac synthesized by @Published).
    // Field records (0x1ce258xxx): `_route` = Combine.Published<MPAVRoute?> (so `@Published var route: MPAVRoute?`; MPAVRoute is MediaPlayer-private, hence this gate),
    // `routeDidChange` = Combine.AnyCancellable? , `subscriptions` = Set<Combine.AnyCancellable>. No exported symbols: init, deinit, `final`, access levels and
    // the code that fills route / routeDidChange UNREAD. The mini bar reads only `route` (via keypaths 0x1ce1f0ab0 / 0x1ce1f0ad8).
    class NowPlayingRouteObserver: ObservableObject {
        @Published var route: MPAVRoute?                                                       // field `_route`
        var routeDidChange: AnyCancellable?                                                    // field 1
        var subscriptions: Set<AnyCancellable> = []                                            // field 2 (initial value UNREAD)

        init() {                                                                               // 0x1cded5a74
            _route = Published(initialValue: nil)                                              // 0x1cded5c94
            routeDidChange = nil                                                               // 0x1cded5cbc
            subscriptions = []                                                                 // 0x1cded5cd8
            fn_1ce10efdc()                                                                     // 0x1cded5d8c
            NotificationCenter.default.publisher(for: NSNotification.Name("MPAVRoutingControllerActiveSystemRouteDidChangeNotification"), object: nil)   // 0x1cded5dc8
                .receive(on: DispatchQueue.main, options: nil)                                 // 0x1cded5e78
                .sink { [weak self] _ in self?.fn_1ce10efdc() }                                // 0x1ce10f1ec
                .store(in: &subscriptions)                                                     // 0x1cded5f9c
            NotificationCenter.default.publisher(for: NSNotification.Name("UIApplicationDidBecomeActiveNotification"), object: nil)                             // 0x1cded5fd8
                .receive(on: DispatchQueue.main, options: nil)                                 // 0x1cded6034
                .sink { [weak self] _ in self?.fn_1ce10efdc() }                                // 0x1ce10f224
                .store(in: &subscriptions)                                                     // 0x1cded60fc
        }

        private func fn_1ce10efdc() {                                                          // 0x1ce10efdc
            unread_msgSend_getActiveRouteWithCompletion { [weak self] route in                 // 0x1ce10f0b8
                Task { @MainActor in self?.fn_1cdecedd8(route) }                               // 0x1cdeceab8
            }
        }

        @MainActor
        private func fn_1cdecedd8(_ route: MPAVRoute?) {                                       // 0x1cdecedd8
            let resolved: MPAVRoute?
            if let route {
                if unread_cast_MPAVEndpointRoute(route), unread_msgSend_endpointConnectionType(route) == 7 {   // 0x1cdecee54
                    resolved = unread_msgSend_systemRoute()                                    // 0x1cdecee90
                } else {
                    resolved = route
                }
            } else {
                resolved = unread_msgSend_systemRoute()                                        // 0x1cdeceed8
            }
            let oldRoute = self.route
            self.route = resolved
            unread_1cdece5fc(oldRoute)                                                         // 0x1cdecef70
        }

        private func unread_msgSend_getActiveRouteWithCompletion(_ completion: @escaping (MPAVRoute?) -> Void) {}   // 0x1d00e4f80
        private func unread_msgSend_systemRoute() -> MPAVRoute? { nil }                       // 0x1d00e5460
        private func unread_cast_MPAVEndpointRoute(_ route: MPAVRoute) -> Bool { false }      // 0x1cdecee54
        private func unread_msgSend_endpointConnectionType(_ route: MPAVRoute) -> Int { 0 }   // 0x1d00e4f20
        private func unread_1cdece5fc(_ oldRoute: MPAVRoute?) {}                              // 0x1cdece5fc
    }
#endif

    // protocol descriptor 0x1ce247dbc (flags 0x20043: resilient, class-bound); 20 requirements, in descriptor order below.
    // requirement signature: Self: AnyObject, Self.Lookup: MCUI.ViewLookup (0x1ce24897c), Self.HostedContent: SwiftUI.View
    // associated type names (descriptor +0x14): "Lookup HostedContent"
    protocol NowPlayingController: AnyObject {
        associatedtype Lookup: ViewLookup                                                      // req 1 conformance 0x1ce247e00, req 2 type 0x1ce247e08
        associatedtype HostedContent: View                                                     // req 0 conformance 0x1ce247df8, req 3 type 0x1ce247e10

        var viewModel: NPVM.NowPlayingViewModel { get }                                        // req 4  0x1ce247e18 (getter, no default)
        var viewProvider: ViewProvider<NowPlayingLookupID, Lookup> { get }                     // req 5  0x1ce247e20 (getter, no default; 0x1ce12b054 is a separate opaque-return extension overload)
        var hostedContent: ContentLookup<NPVM.NowPlayingHostedContentID, HostedContent> { get } // req 6 0x1ce247e28 (getter, no default)
        var footerButtonLayout: NowPlayingFooterLayout { get }                                 // req 7  0x1ce247e30 (default impl 0x1ce12abd8)

        func play()                                                                            // req 8  0x1ce247e38
        func stop()                                                                            // req 9  0x1ce247e40
        func performLeadingTransportAction(_ action: NPVM.TransportButtonAction)               // req 10 0x1ce247e48
        func performTrailingTransportAction(_ action: NPVM.TransportButtonAction)              // req 11 0x1ce247e50
        func performTimeControlAction(_ action: NPVM.TimeControlAction)                        // req 12 0x1ce247e58 (default 0x1cdecfed8)
        func performPlayheadControlAction(_ action: NPVM.PlayheadControlAction)                // req 13 0x1ce247e60 (default 0x1cdecfed8)
        func performVolumeControlAction(_ action: NPVM.VolumeControlAction)                    // req 14 0x1ce247e68 (default 0x1cdecfed8); Apple type is NowPlayingViewModel.VolumeControl.Action
        func metadataButtonAction()                                                            // req 15 0x1ce247e70 (default 0x1cdecfed8)
        func performMetadataButtonAction(_ action: NPVM.MetadataButtonAction)                  // req 16 0x1ce247e78 (default 0x1cdecfed8)

        var miniPlayerContextInteractionDelegate: UIContextMenuInteractionDelegate? { get }    // req 17 0x1ce247e80 (getter, no default)
        var metadataAccessoryLayout: NowPlayingMetadataAccessoryLayout { get }                 // req 18 0x1ce247e88 (default impl 0x1ce12ac90)
        var miniPlayerAccessoryLayout: NowPlayingMiniPlayerAccessoryLayout { get }             // req 19 0x1ce247e90 (default impl 0x1ce12acc0)
    }
}

// Protocol-extension member with no exported symbol (internal), reached from the mini bar's play/pause button.
// `isPlaying` must be a settable member of NPVM.NowPlayingViewModel (that class is declared in no MCUI file yet; byte +0xc1).
extension MCUI.NowPlayingController {
    // Default witnesses 0x1ce247e58..0x1ce247e78 target 0x1cdecfed8 (ret).
    // Exported extension bodies 0x1ce12ac7c/80/84/88/8c also each contain only ret.
    func performTimeControlAction(_ action: MCUI.NPVM.TimeControlAction) {}
    func performPlayheadControlAction(_ action: MCUI.NPVM.PlayheadControlAction) {}
    func performVolumeControlAction(_ action: MCUI.NPVM.VolumeControlAction) {}
    func metadataButtonAction() {}
    func performMetadataButtonAction(_ action: MCUI.NPVM.MetadataButtonAction) {}

    // 0x1ce12a8ec: os_log default "NowPlayingController.togglePlayback() called, old value = %{bool}d" (viewModel.isPlaying),
    // then viewModel.isPlaying = !isPlaying (setter 0x1cdedc900), then re-read isPlaying ? play() [witness +0x48] : stop() [witness +0x50].
    func togglePlayback() {
        MCUI.nowPlayingLogger.log("NowPlayingController.togglePlayback() called, old value = \(self.viewModel.isPlaying)")
        viewModel.isPlaying = !viewModel.isPlaying
        if viewModel.isPlaying { play() } else { stop() }
    }

    // 0x1ce12a50c
    func fn_1ce12a50c(to style: MCUI.NPVM.PlayerStyle, animated: Bool) {
        let current = fn_1ce12ad6c()
        MCUI.nowPlayingLogger.log("NowPlayingController requested transition to player style \(String(describing: style), privacy: .public). Animated = \(animated, privacy: .public), current style = \(String(describing: current))")
        var flags: Int32 = animated ? 1 : 0
        if style == .mini {
            flags |= -0x80
        } else {
            fn_1ce12a7a0(viewModel.presentation)
        }
        fn_1ce12ae34(flags)
    }

    // 0x1ce12ad6c
    func fn_1ce12ad6c() -> MCUI.NPVM.PlayerStyle {
        viewModel.presentation.playerStyle
    }

    // 0x1ce12a7a0
    func fn_1ce12a7a0(_ presentation: MCUI.NPVM.Presentation) {
        if !presentation.hasBeenPresented {
            presentation.hasBeenPresented = true
        }
    }

    // 0x1ce12ae34
    func fn_1ce12ae34(_ flags: Int32) {
        viewModel.pendingTransition.send(unread_1ce12ae34_destination(UInt8(truncatingIfNeeded: flags)))
    }
}

// UNREAD 0x1ce12ae34
func unread_1ce12ae34_destination(_ raw: UInt8) -> MCUI.NPVM.TransitionDestination? { fatalError("UNREAD 0x1ce12ae34") }
#endif

// UNREAD 0x1ce12abd8/0x1ce12ac90/0x1ce12acc0 layout default implementations; 0x1ce12b054 separate opaque-return viewProvider overload.
// The five no-op action defaults at 0x1cdecfed8 are implemented above.
// UNREAD 0x1ce12a47c headerLayout, 0x1ce1343e8 sharedViews, 0x1ce12ad6c playerStyle, 0x1ce12a50c transition(to:animated:), 0x1ce12aea0 isDebugEnabled, 0x1cded4664 install(in:configuration:), 0x1ce0b847c makeMiniPlayer (partly in +Installation file): extension members the mini bar does not use
