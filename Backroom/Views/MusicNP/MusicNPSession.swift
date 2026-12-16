import UIKit

@MainActor final class MusicNPSession {
    static let shared = MusicNPSession()

    private(set) var player: PlaybackCoordinator?
    private(set) var bottomPlayerViewController: MusicNPBottomPlayerViewController?
    private(set) var nowPlayingViewController: MusicNPNowPlayingViewController?
    private weak var tabBarController: UITabBarController?

    private init() {}

    func attach(to tabBarController: UITabBarController, player: PlaybackCoordinator) {
        self.player = player
        guard self.tabBarController !== tabBarController else { return }
        self.tabBarController = tabBarController
        let bottomPlayer = bottomPlayerViewController ?? MusicNPBottomPlayerViewController()
        bottomPlayerViewController = bottomPlayer
        if bottomPlayer.parent !== tabBarController {
            bottomPlayer.willMove(toParent: nil)
            bottomPlayer.removeFromParent()
            tabBarController.addChild(bottomPlayer)
        }
        tabBarController.setBottomAccessory(UITabAccessory(contentView: bottomPlayer.view), animated: false)
        bottomPlayer.didMove(toParent: tabBarController)
        MiniBarFrame.shared.bar = bottomPlayer.view
        #if DEBUG
        TouchLog.log("musicnp attach tabs=\(type(of: tabBarController)) accessory=\(tabBarController.bottomAccessory != nil)")
        #endif
    }

    func setOpen(_ open: Bool) {
        guard let tabBarController else { return }
        if open {
            let nowPlaying = nowPlayingViewController ?? MusicNPNowPlayingViewController()
            nowPlayingViewController = nowPlaying
            guard nowPlaying.presentingViewController == nil else { return }
            nowPlaying.loadViewIfNeeded()
            nowPlaying.controlsViewController?.artworkView?.beginPaletteArtworkHandoff(tallMotion: false, keyframeSnapshot: nil) // guess
            MusicNPPalettePresentation.shared.present(nowPlaying, from: tabBarController, sourceView: bottomPlayerViewController?.view)
        } else {
            guard let nowPlaying = nowPlayingViewController, nowPlaying.presentingViewController != nil else { return }
            nowPlaying.dismiss(animated: true)
        }
    }
}
