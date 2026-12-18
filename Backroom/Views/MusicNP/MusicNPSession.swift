import UIKit

@MainActor final class MusicNPBottomAccessoryContainerView: UIView {
    var contentView: UIView?
    var isLayoutFrozen = false
    var useGlass = true

    // 0x1005ed8f8
    init(contentView: UIView) {
        self.contentView = contentView
        super.init(frame: .zero)
        addSubview(contentView)
        contentView.preservesSuperviewLayoutMargins = false
        contentView.insetsLayoutMarginsFromSafeArea = false
    }

    required init?(coder: NSCoder) { nil }

    // 0x10004aee0
    override func layoutSubviews() {
        super.layoutSubviews()
        guard let contentView, !isLayoutFrozen else { return }
        if contentView.superview !== self {
            addSubview(contentView)
        }
        contentView.frame = bounds
        contentView.layoutIfNeeded()
    }

    // 0x1005ed81c
    override func sizeThatFits(_ size: CGSize) -> CGSize {
        guard let contentView else { return size }
        return contentView.sizeThatFits(size)
    }
}

@MainActor final class MusicNPSession {
    static let shared = MusicNPSession()

    private(set) var player: PlaybackCoordinator?
    private(set) var bottomPlayerViewController: MusicNPBottomPlayerViewController?
    private(set) var bottomAccessoryContainerView: MusicNPBottomAccessoryContainerView?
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
        // 0x100073c48
        let container = MusicNPBottomAccessoryContainerView(contentView: bottomPlayer.view)
        bottomAccessoryContainerView = container
        MiniBarFrame.shared.bar = container
        tabBarController.bottomAccessory = UITabAccessory(contentView: container)
        bottomPlayer.view.translatesAutoresizingMaskIntoConstraints = true
        bottomPlayer.didMove(toParent: tabBarController)
        #if DEBUG
        TouchLog.log("musicnp attach tabs=\(type(of: tabBarController)) accessory=\(tabBarController.bottomAccessory != nil)")
        #endif
    }

    // 0x10085822c
    func freezeBottomPlayer() {
        if let view = bottomPlayerViewController?.view {
            view.traitOverrides.preferredContentSizeCategory = view.traitCollection.preferredContentSizeCategory
            view.traitOverrides.userInterfaceStyle = view.traitCollection.userInterfaceStyle
            view.traitOverrides.horizontalSizeClass = view.traitCollection.horizontalSizeClass
        }
        if let container = bottomAccessoryContainerView {
            container.isLayoutFrozen = true
            container.useGlass = false
        }
    }

    // 0x10085847c
    func restoreBottomPlayer(_ view: UIView) {
        view.translatesAutoresizingMaskIntoConstraints = true
        if let bottomView = bottomPlayerViewController?.view {
            bottomView.traitOverrides.remove(UITraitPreferredContentSizeCategory.self)
            bottomView.traitOverrides.remove(UITraitUserInterfaceStyle.self)
            bottomView.traitOverrides.remove(UITraitHorizontalSizeClass.self)
        }
        if let container = bottomAccessoryContainerView {
            container.useGlass = true
            if container.isLayoutFrozen {
                container.isLayoutFrozen = false
                container.setNeedsLayout()
                container.layoutIfNeeded()
            }
        }
    }

    func setOpen(_ open: Bool) {
        guard let tabBarController else { return }
        if open {
            if nowPlayingViewController == nil {
                FileDefaults.shared.set(0, forKey: MusicNPLyricsPanelHooks.panelKey) // guess
            }
            let nowPlaying = nowPlayingViewController ?? MusicNPNowPlayingViewController()
            nowPlayingViewController = nowPlaying
            guard nowPlaying.presentingViewController == nil else { return }
            nowPlaying.motionArtworkManager = bottomPlayerViewController?.motionArtworkManager // 0x10085d6ec
            nowPlaying.wireMotionObservers()
            if let manager = nowPlaying.motionArtworkManager { MusicNPMotionArtworkHooks.defaultSource.adopt(manager) } // guess
            nowPlaying.loadViewIfNeeded()
            nowPlaying.controlsViewController?.artworkView?.beginPaletteArtworkHandoff(tallMotion: false, keyframeSnapshot: nil)
            MusicNPPalettePresentation.shared.present(nowPlaying, from: tabBarController, sourceView: bottomPlayerViewController?.view)
        } else {
            guard let nowPlaying = nowPlayingViewController, nowPlaying.presentingViewController != nil else { return }
            nowPlaying.dismiss(animated: true)
        }
    }
}
