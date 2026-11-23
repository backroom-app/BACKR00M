import SwiftUI
import UIKit
import Combine
import os

extension MCUI {
    // 0x1e79267a0, 0x1e790d268, 0x1cdee4458
    // 0x1cdee4494
    static let nowPlayingLogger = Logger(subsystem: "com.apple.amp.MediaCoreUI", category: "NowPlaying")
}

#if MCUI_NEEDS_MCUI
extension MCUI {

    // 0x1ce24897c
    // 0x1ce2489ac, 0x1ce2489b4
    // 0x1ce248a24, 0x1ce248a40, 0x1ce20ffe8, 0x1ce210004
    protocol ViewLookup {
        associatedtype Storage: View   // 0x1ce2489bc
        associatedtype Lookup: View   // 0x1ce2489c4
        var storage: Storage { get }                                                           // 0x1ce2489cc
        func view(atIndex: Int) -> Lookup   // 0x1ce2489d4, 0x1ce13f440
    }

    // 0x1cded78b0

    // 0x1ce23c4f8, 0x1cded78b0
    // 0x1cded7910
    // UNREAD 0x800000d0
    final class NowPlayingControllerContainer<A: NowPlayingController>: Observable {
        let wrapped: A

        init(wrapped: A) { self.wrapped = wrapped }
    }

    // 0x1ce23c554, 0x1cdee6468
    // 0x1cdebdf88
    // 0x1cded78c8
    @propertyWrapper
    struct RootController<A: NowPlayingController>: DynamicProperty {
        @Environment(NowPlayingControllerContainer<A>.self) private var controllerContainer

        init() {}                                                                              // 0x1cdebdf88

        var wrappedValue: A { controllerContainer.wrapped }                                    // 0x1cded78c8
    }

#if MCUI_APPLE_INTERNAL
    // 0x1ce246b58, 0x80010050, 0x1ce10f1ac
    // 0x1ce258
    // 0x1ce1f0ab0
    // UNREAD 0x1ce1f0ad8
    class NowPlayingRouteObserver: ObservableObject {
        @Published var route: MPAVRoute?
        var routeDidChange: AnyCancellable?
        var subscriptions: Set<AnyCancellable> = []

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
            guard unread_weakLoad_1cdecee2c(unread_field_1cdecee0c()) != nil else { return }   // 0x1cdecee2c
            let resolved: MPAVRoute?
            if let route {
                if let endpointRoute = unread_cast_MPAVEndpointRoute(route), unread_msgSend_connectionType(unread_msgSend_endpointObject(endpointRoute)!) == 7 {   // 0x1cdecee54
                    resolved = unread_msgSend_systemRoute()                                    // 0x1cdecee90
                } else {
                    resolved = route
                }
            } else {
                resolved = unread_msgSend_systemRoute()                                        // 0x1cdeceed8
            }
            let oldRoute = self.route
            self.route = resolved
            fn_1cdece5fc(oldRoute)                                                         // 0x1cdecef70
        }

        // 0x1cdecee0c
        private func unread_field_1cdecee0c() -> AnyObject { fatalError("UNREAD 0x1cdecee0c") }
        private func unread_weakLoad_1cdecee2c(_ box: AnyObject) -> AnyObject? { fatalError("UNREAD 0x1cdecee2c") }
        private func unread_msgSend_getActiveRouteWithCompletion(_ completion: @escaping (MPAVRoute?) -> Void) { fatalError("UNREAD 0x1d00e4f80") }
        private func unread_msgSend_systemRoute() -> MPAVRoute? { fatalError("UNREAD 0x1d00e5460") }
        private func unread_cast_MPAVEndpointRoute(_ route: MPAVRoute) -> MPAVEndpointRoute? { fatalError("UNREAD 0x1cdecee54") }
        // 0x1d00e4f20
        private func unread_msgSend_endpointObject(_ endpointRoute: MPAVEndpointRoute) -> AnyObject? { fatalError("UNREAD 0x1d00e4f20") }
        private func unread_msgSend_connectionType(_ endpointObject: AnyObject) -> Int { fatalError("UNREAD 0x1d0075210") }
        private func fn_1cdece5fc(_ oldRoute: MPAVRoute?) {                                    // 0x1cdece5fc
            if route == oldRoute { return }                                                    // 0x1cdece7f8
            routeDidChange = NotificationCenter.default                                        // 0x1cdece7fc
                .publisher(for: unread_name_1cdece818(), object: route)                        // 0x1cdece878
                .receive(on: DispatchQueue.main, options: nil)                                 // 0x1cdece940
                .sink { [weak self] _ in self?.objectWillChange.send() }                       // 0x1ce10f55c, 0x1ce10eec4
            let dataSource = unread_msgSend_initWithGroupRoute_outputDeviceRoute(route, nil)   // 0x1cdecea54
            unread_msgSend_setActiveDataSource(unread_msgSend_sharedController(), dataSource)  // 0x1cdecea80
        }
        private func unread_name_1cdece818() -> NSNotification.Name { fatalError("UNREAD 0x1cdece818") }
        private func unread_msgSend_initWithGroupRoute_outputDeviceRoute(_ groupRoute: MPAVRoute?, _ outputDeviceRoute: MPAVRoute?) -> AnyObject { fatalError("UNREAD 0x1d00e4ff0") }
        private func unread_msgSend_sharedController() -> AnyObject { fatalError("UNREAD 0x1d00ba910") }
        private func unread_msgSend_setActiveDataSource(_ controller: AnyObject, _ dataSource: AnyObject) { fatalError("UNREAD 0x1d00e5210") }
    }
#endif

    // 0x1ce247dbc
    // 0x1ce24897c
    protocol NowPlayingController: AnyObject {
        associatedtype Lookup: ViewLookup   // 0x1ce247e00, 0x1ce247e08
        associatedtype HostedContent: View   // 0x1ce247df8, 0x1ce247e10

        var viewModel: NPVM.NowPlayingViewModel { get }   // 0x1ce247e18
        var viewProvider: ViewProvider<NowPlayingLookupID, Lookup> { get }   // 0x1ce247e20, 0x1ce12b054
        var hostedContent: ContentLookup<NPVM.NowPlayingHostedContentID, HostedContent> { get }   // 0x1ce247e28
        var footerButtonLayout: NowPlayingFooterLayout { get }   // 0x1ce247e30, 0x1ce12abd8

        func play()   // 0x1ce247e38
        func stop()   // 0x1ce247e40
        func performLeadingTransportAction(_ action: NPVM.TransportButtonAction)   // 0x1ce247e48
        func performTrailingTransportAction(_ action: NPVM.TransportButtonAction)   // 0x1ce247e50
        func performTimeControlAction(_ action: NPVM.TimeControlAction)   // 0x1ce247e58, 0x1cdecfed8
        func performPlayheadControlAction(_ action: NPVM.PlayheadControlAction)   // 0x1ce247e60, 0x1cdecfed8
        func performVolumeControlAction(_ action: NPVM.VolumeControlAction)   // 0x1ce247e68, 0x1cdecfed8
        func metadataButtonAction()   // 0x1ce247e70, 0x1cdecfed8
        func performMetadataButtonAction(_ action: NPVM.MetadataButtonAction)   // 0x1ce247e78, 0x1cdecfed8

        var miniPlayerContextInteractionDelegate: UIContextMenuInteractionDelegate? { get }   // 0x1ce247e80
        var metadataAccessoryLayout: MCUI.NowPlayingMetadataAccessoryLayout { get }   // 0x1ce247e88, 0x1ce12ac90
        var miniPlayerAccessoryLayout: NowPlayingMiniPlayerAccessoryLayout { get }   // 0x1ce247e90, 0x1ce12acc0
    }
}

extension MCUI.NowPlayingController {
    // 0x1ce247e58, 0x1ce247e78, 0x1cdecfed8
    // 0x1ce12ac7c
    func performTimeControlAction(_ action: MCUI.NPVM.TimeControlAction) {}
    func performPlayheadControlAction(_ action: MCUI.NPVM.PlayheadControlAction) {}
    func performVolumeControlAction(_ action: MCUI.NPVM.VolumeControlAction) {}
    func metadataButtonAction() {}
    func performMetadataButtonAction(_ action: MCUI.NPVM.MetadataButtonAction) {}

    // 0x1ce12ac90
    func fn_1ce12ac90() -> MCUI.NowPlayingMetadataAccessoryLayout {
        fn_1ce12aca8()
    }

    // 0x1ce12aca8
    func fn_1ce12aca8() -> MCUI.NowPlayingMetadataAccessoryLayout {
        MCUI.NowPlayingMetadataAccessoryLayout(layout: Self.unread_1cdfcad18)
    }

    // UNREAD 0x1cdfcad18
    static func unread_1cdfcad18(_ environment: EnvironmentValues) -> MCUI.NowPlayingLayoutBuilder.Component<MCUI.NowPlayingMetadataAccessoryID> {
        fatalError("UNREAD 0x1cdfcad18")
    }

    // 0x1ce12a8ec
    // 0x1cdedc900
    func togglePlayback() {
        MCUI.nowPlayingLogger.log("NowPlayingController.togglePlayback() called, old value = \(self.viewModel.isPlaying)")
        viewModel.isPlaying = !viewModel.isPlaying
        if viewModel.isPlaying { play() } else { stop() }
    }

    // 0x1ce12a50c
    func fn_1ce12a50c(to style: MCUI.NPVM.PlayerStyle, animated: Bool) {
        let current = fn_1ce12ad6c()
        MCUI.nowPlayingLogger.log("NowPlayingController requested transition to player style \(String(describing: style), privacy: .public). Animated = \(animated, privacy: .public), current style = \(String(describing: current))")
        let destination: MCUI.NPVM.TransitionDestination
        if style == .mini {
            destination = .miniPlayer(animated: animated)
        } else {
            fn_1ce12a7a0(viewModel.presentation)
            destination = .fullScreenPlayer(animated: animated)
        }
        fn_1ce12ae34(destination)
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
    func fn_1ce12ae34(_ destination: MCUI.NPVM.TransitionDestination) {
        viewModel.pendingTransition.send(destination)
    }
}
#endif

// 0x1ce12abd8
// UNREAD 0x1ce12ac90, 0x1ce12acc0, 0x1ce12b054
// 0x1cdecfed8
// 0x1ce12a47c
// UNREAD 0x1ce1343e8, 0x1ce12ad6c, 0x1ce12a50c, 0x1ce12aea0, 0x1cded4664, 0x1ce0b847c
