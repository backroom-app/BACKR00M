#if MCUI_LIVE
import SwiftUI
import UIKit

@MainActor final class MCUISession {
    static let shared = MCUISession()

    private var controller: BackroomController?
    private var installation: MCUI.NowPlayingInstallation<BackroomController>?
    private weak var tabBarController: UITabBarController?

    func attach(to tabBarController: UITabBarController, player: PlaybackCoordinator) {
        guard self.tabBarController !== tabBarController else { return }
        self.tabBarController = tabBarController
        let controller = BackroomController(player: player, feed: MCUIFeed(player: player))
        self.controller = controller
        installation = controller.install(in: tabBarController, configuration: MCUI.NowPlayingInstallationConfiguration(lifecycle: .init()))
    }
}

struct TabBarControllerProbe: UIViewRepresentable {
    let found: @MainActor (UITabBarController) -> Void

    func makeUIView(context: Context) -> ProbeView {
        let view = ProbeView()
        view.found = found
        return view
    }

    func updateUIView(_ uiView: ProbeView, context: Context) {}

    final class ProbeView: UIView {
        var found: (@MainActor (UITabBarController) -> Void)?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard window != nil else { return }
            var responder: UIResponder? = self
            while let next = responder?.next {
                if let tabs = next as? UITabBarController {
                    let callback = found
                    MainActor.assumeIsolated { callback?(tabs) }
                    return
                }
                responder = next
            }
        }
    }
}

struct MCUIMount: ViewModifier {
    let player: PlaybackCoordinator

    func body(content: Content) -> some View {
        content.background(TabBarControllerProbe { tabs in
            MCUISession.shared.attach(to: tabs, player: player)
        })
    }
}
#endif
