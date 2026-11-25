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

    func setOpen(_ open: Bool) {
        controller?.fn_1ce12a50c(to: open ? .fullScreen : .mini, animated: true)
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
