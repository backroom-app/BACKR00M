import SwiftUI
import UIKit

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce2447f8
    struct NowPlayingHostedViewControllerRepresentable<A: MCUI.NPVM.NowPlayingHostedViewController>: UIViewControllerRepresentable {
        let hostedContentID: MCUI.NPVM.NowPlayingHostedContentID
        let options: MCUI.NowPlayingHostedContentResolvedOptions
        @EnvironmentObject var viewModel: MCUI.NPVM.NowPlayingViewModel
        @Environment(\.mcuiContentActiveTransition) var activeTransition
        @Environment(MCUI.NPVM.WindowProperties.self) var windowProperties
        let makeViewController: (MCUI.NPVM.NowPlayingHostedContentSession) -> A

        // 0x1ce0bea20
        init(hostedContentID: MCUI.NPVM.NowPlayingHostedContentID, options: MCUI.NowPlayingHostedContentResolvedOptions, makeViewController: @escaping (MCUI.NPVM.NowPlayingHostedContentSession) -> A) {
            self.hostedContentID = hostedContentID   // 0x1ce0bea44
            self.options = options   // 0x1ce0bea48, 0x1ce0bea4c
            _viewModel = EnvironmentObject()   // 0x1cdeb13d8, 0x1ce0c06c4, 0x1d0148f80
            _activeTransition = Environment(\.mcuiContentActiveTransition)   // 0x1ce2086c8, 0x1d013fd80
            _windowProperties = Environment(MCUI.NPVM.WindowProperties.self)   // 0x1cdeb0e54, 0x1d0148150
            self.makeViewController = makeViewController   // 0x1ce0beb14
        }

        // 0x1ce244834
        struct Coordinator {
            var hostedContentID: MCUI.NPVM.NowPlayingHostedContentID?
        }

        // 0x1ce0beb70, 0x1cdf6e2e4
        func makeCoordinator() -> Coordinator {
            Coordinator(hostedContentID: hostedContentID)   // 0x1cdf6e2e8
        }

        // 0x1ce0beb54, 0x1ce0c066c, 0x1ce0c0310
        func makeUIViewController(context: Context) -> A {
            let session = MCUI.NPVM.NowPlayingHostedContentSession(viewModel: viewModel)   // 0x1ce0c0358, 0x1ce0bfbe0, 0x1d013fa40, 0x1ce0bfedc, 0x1ce0c0598, 0x1d0148f60
            MCUI.NPVM.NowPlayingHostedContentSession.global_1e63785c8[hostedContentID.id] = session   // 0x1ce0c0390, 0x1ce0c0590, 0x1ce0c03dc, 0x1ce0c03f4, 0x1ce0bd29c
            let viewController = makeViewController(session)   // 0x1ce0c0418
            session.viewController = viewController   // 0x1ce0c0424, 0x1ce0c0430
            viewController.additionalSafeAreaInsets.bottom = options.bottomFadeHeight ?? 0   // 0x1ce0c0434, 0x1ce0c043c, 0x1ce0c0448, 0x1ce0c0454
            viewController.willPresentHostedContent()   // 0x1ce0c047c
            if activeTransition == nil {   // 0x1ce0c0488, 0x1ce0c0498
                viewController.didPresentHostedContent()   // 0x1ce0c04f4
            }
            return viewController   // 0x1ce0c0550
        }

        // 0x1ce0beb5c, 0x1ce0c06c0, 0x1ce0c05f0
        func updateUIViewController(_ uiViewController: A, context: Context) {
            uiViewController.view.backgroundColor = .clear   // 0x1ce0c0604, 0x1ce0c0610, 0x1ce0c0624, 0x1ce0c063c
        }

        // 0x1ce0beb64, 0x1ce0beb28, 0x1ce0be920
        static func dismantleUIViewController(_ uiViewController: A, coordinator: Coordinator) {
            uiViewController.didDismissHostedContent()   // 0x1ce0be970
            let hostedContentID = coordinator.hostedContentID!   // 0x1ce0be974, 0x1ce0bea1c
            MCUI.NPVM.NowPlayingHostedContentSession.global_1e63785c8.removeValue(forKey: hostedContentID.id)   // 0x1ce0be984, 0x1ce0bea14, 0x1ce0be9b0, 0x1ce0be9bc, 0x1ce0be9c8
        }
    }
}
#endif
