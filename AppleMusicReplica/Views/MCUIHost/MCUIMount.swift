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
        installation?.showMiniPlayer(animated: false)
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

        private var hasReported = false

        override func didMoveToWindow() {
            super.didMoveToWindow()
            reportTabBarController()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            reportTabBarController()
        }

        private func reportTabBarController() {
            guard !hasReported, let root = window?.rootViewController, let tabs = Self.tabBarController(in: root) else { return }
            hasReported = true
            let callback = found
            MainActor.assumeIsolated { callback?(tabs) }
        }

        private static func tabBarController(in controller: UIViewController) -> UITabBarController? {
            if let tabs = controller as? UITabBarController { return tabs }
            for child in controller.children {
                if let tabs = tabBarController(in: child) { return tabs }
            }
            if let presented = controller.presentedViewController { return tabBarController(in: presented) }
            return nil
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
