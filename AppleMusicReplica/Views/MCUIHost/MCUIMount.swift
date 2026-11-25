#if MCUI_LIVE
import SwiftUI
import UIKit

@MainActor final class MCUISession {
    static let shared = MCUISession()

    private var controller: BackroomController?
    private var installation: MCUI.NowPlayingInstallation<BackroomController>?
    private weak var tabBarController: UITabBarController?

    func attach(to tabBarController: UITabBarController, player: PlaybackCoordinator) {
        #if DEBUG
        TouchLog.log("mcui attach reached tabs=\(type(of: tabBarController)) same=\(self.tabBarController === tabBarController) accessory=\(tabBarController.bottomAccessory != nil)")
        #endif
        guard self.tabBarController !== tabBarController else { return }
        self.tabBarController = tabBarController
        let controller = BackroomController(player: player, feed: MCUIFeed(player: player))
        self.controller = controller
        installation = controller.install(in: tabBarController, configuration: MCUI.NowPlayingInstallationConfiguration(lifecycle: .init()))
        #if DEBUG
        TouchLog.log("mcui install done npvcParent=\(installation?.nowPlayingViewController.parent === tabBarController) phase=\(controller.viewModel.lifecycle.transitionPhase)")
        #endif
        installation?.showMiniPlayer(animated: false)
        #if DEBUG
        logAccessory("mcui showMiniPlayer")
        #endif
    }

    func setOpen(_ open: Bool) {
        controller?.fn_1ce12a50c(to: open ? .fullScreen : .mini, animated: true)
    }

    #if DEBUG
    func logAccessory(_ step: String) {
        let accessory = tabBarController?.bottomAccessory
        let installed = controller?.viewModel.presentation.isMiniPlayerInstalled ?? false
        TouchLog.log("\(step) accessory=\(accessory != nil) apple=\(accessory?.contentView is MCUI.MiniPlayerContainer) size=\(accessory?.contentView.bounds.size ?? .zero) installed=\(installed)")
    }
    #endif
}

struct MCUIMount: ViewModifier {
    let player: PlaybackCoordinator

    func body(content: Content) -> some View {
        content
            .tabViewBottomAccessory {
                TabBarControllerProbe { tabs in
                    MCUISession.shared.attach(to: tabs, player: player)
                }
            }
            #if DEBUG
            .onReceive(player.$currentTrack.map { $0?.id }.removeDuplicates()) { _ in
                MCUISession.shared.logAccessory("mcui track changed")
            }
            #endif
    }
}
#endif
