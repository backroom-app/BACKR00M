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
    @MainActor protocol ViewLookup {
        associatedtype Storage: View   // 0x1ce2489bc
        associatedtype Lookup: View   // 0x1ce2489c4
        var storage: Storage { get }                                                           // 0x1ce2489cc
        func view(atIndex: Int) -> Lookup   // 0x1ce2489d4, 0x1ce13f440
    }

    // 0x1cded78b0

    // 0x1ce23c4f8, 0x1cded78b0
    // 0x1cded7910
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
    // 0x1ce1f0ad8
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
            MPAVRoutingController.getActiveRoute { [weak self] route in                 // 0x1ce10f0b8
                nonisolated(unsafe) let activeRoute = route
                nonisolated(unsafe) let owner = self
                Task { @MainActor in owner?.fn_1cdecedd8(activeRoute) }                             // 0x1cdeceab8
            }
        }

        @MainActor
        private func fn_1cdecedd8(_ route: MPAVRoute?) {                                       // 0x1cdecedd8
            // 0x1cdecee0c, 0x1cdecee2c
            let resolved: MPAVRoute?
            if let route {
                if let endpointRoute = route as? MPAVEndpointRoute, fn_1d0075210(fn_1d00e4f20(endpointRoute)!) == 7 {   // 0x1cdecee54
                    resolved = fn_1d00e5460()                                                  // 0x1cdecee90
                } else {
                    resolved = route
                }
            } else {
                resolved = fn_1d00e5460()                                                      // 0x1cdeceed8
            }
            let oldRoute = self.route
            self.route = resolved
            fn_1cdece5fc(oldRoute)                                                         // 0x1cdecef70
        }

        // 0x1cdecee0c
        private func fn_1d00e5460() -> MPAVRoute? {                                            // 0x1d00e5460
            MPAVRoutingController.systemRoute()                                                // 0x1d00e5460
        }
        // 0x1d00e4f20
        private func fn_1d00e4f20(_ endpointRoute: MPAVEndpointRoute) -> AnyObject? {          // 0x1d00e4f20
            endpointRoute.endpointObject                                                       // 0x1d00e4f20
        }
        private func fn_1d0075210(_ endpointObject: AnyObject) -> Int { (endpointObject as! NSObject).connectionType }   // 0x1d0075210
        private func fn_1cdece5fc(_ oldRoute: MPAVRoute?) {                                    // 0x1cdece5fc
            if route == oldRoute { return }                                                    // 0x1cdece7f8
            routeDidChange = NotificationCenter.default                                        // 0x1cdece7fc
                .publisher(for: NSNotification.Name("MPAVRouteDidChangeNotification"), object: route)   // 0x1cdece818, 0x1e00f89a0, 0x1cdece878
                .receive(on: DispatchQueue.main, options: nil)                                 // 0x1cdece940
                .sink { [weak self] _ in self?.objectWillChange.send() }                       // 0x1ce10f55c, 0x1ce10eec4
            let dataSource = MPVolumeControllerRouteDataSource(groupRoute: route, outputDeviceRoute: nil)   // 0x1cdecea54
            MPVolumeHardwareButtonController.shared().setActiveDataSource(dataSource)  // 0x1cdecea80
        }
    }
#endif

    // 0x1ce247dbc
    // 0x1ce24897c
    @MainActor protocol NowPlayingController: AnyObject {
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

    // 0x1ce12b054, 0x1ce247ebc, 0x1ce248a24
    func fn_1ce12b054() -> MCUI.ViewProvider<MCUI.NowPlayingLookupID, MCUI._ViewLookupTail> {
        MCUI.ViewProvider(ids: [], lookup: MCUI._ViewLookupTail())
    }

    // 0x1ce12aea0
    var isDebugEnabled: Bool {
        viewModel.debug.isEnabled
    }

    // 0x1ce0b847c
    func makeMiniPlayer(configuration: MCUI.NowPlayingStandaloneMiniPlayerConfiguration) -> UIViewController {
        fatalError("makeMiniPlayer(configuration:) is not available on this platform.", file: "MediaCoreUI/NowPlayingController+Installation.swift", line: 88)
    }

    // 0x1ce12acc0, 0x1ce12acd8, 0x1e6369118, 0x1e63786f0
    func fn_1ce12acc0() -> MCUI.NowPlayingMiniPlayerAccessoryLayout {
        MCUI.NowPlayingMiniPlayerAccessoryLayout.global_1e63786f0
    }

    // 0x1ce12ac90
    func fn_1ce12ac90() -> MCUI.NowPlayingMetadataAccessoryLayout {
        fn_1ce12aca8()
    }

    // 0x1ce12aca8
    func fn_1ce12aca8() -> MCUI.NowPlayingMetadataAccessoryLayout {
        MCUI.NowPlayingMetadataAccessoryLayout(layout: Self.fn_1cdfcad18)
    }

    // 0x1cdfcad18, 0x1ee6a34a8, 0x1ce1c706c
    static func fn_1cdfcad18(_ environment: EnvironmentValues) -> MCUI.NowPlayingLayoutBuilder.Component<MCUI.NowPlayingMetadataAccessoryID> {
        MCUI.NowPlayingLayoutBuilder.fn_1ce1c7208([
            MCUI.NowPlayingLayoutBuilder.Component(values: [
                .single(MCUI.NowPlayingMetadataAccessoryID(
                    lookupID: MCUI.NowPlayingLookupID(id: .internal("ContextMenuButton")),
                    sizingBehavior: MCUI.NowPlayingMetadataAccessoryID.SizingBehavior(value: .square)))
            ])
        ])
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

extension MCUI.NowPlayingLayoutBuilder {
    // 0x1ce1c7208, 0x1ce0e6a90, 0x1cdeb0b54
    static func fn_1ce1c7208<A>(_ components: [Component<A>]) -> Component<A> {
        var values: [Component<A>.Value] = []
        for component in components {
            values.append(contentsOf: component.values)
        }
        return Component(values: values)
    }
}

extension MCUI.NowPlayingMiniPlayerAccessoryLayout {
    // 0x1ce1c7680, 0x1ce1c7990
    nonisolated(unsafe) static let global_1e63786f0 = MCUI.NowPlayingMiniPlayerAccessoryLayout(
        standard: Standard(trailing: fn_1cdf1fcc4),
        large: Large(leading: fn_1cdf1fcc4, metadata: Large.Metadata.global_1e79267d0, trailing: fn_1cdf1fcc4))

    // 0x1cdf1fcc4, 0x1e0169448, 0x1ce0e78f4
    static func fn_1cdf1fcc4(_ environment: EnvironmentValues) -> MCUI.NowPlayingLayoutBuilder.Component<MCUI.NowPlayingMiniPlayerAccessoryID> {
        MCUI.NowPlayingLayoutBuilder.fn_1ce1c7208([])
    }
}

extension MCUI.NowPlayingMiniPlayerAccessoryLayout.Large.Metadata {
    // 0x1e790dc00, 0x1ce1c7750
    nonisolated(unsafe) static let global_1e79267d0 = MCUI.NowPlayingMiniPlayerAccessoryLayout.Large.Metadata(
        trailing: MCUI.NowPlayingMiniPlayerAccessoryLayout.fn_1cdf1fcc4,
        titleSuffix: MCUI.NowPlayingMiniPlayerAccessoryLayout.fn_1cdf1fcc4)
}
#endif

// 0x1ce12abd8
// 0x1ce12ac90
// 0x1ce12acc0, 0x1ce12b054
// 0x1cdecfed8
// 0x1ce12a47c
// 0x1ce1343e8
// 0x1ce12ad6c, 0x1ce12a50c, 0x1ce12aea0, 0x1cded4664, 0x1ce0b847c
