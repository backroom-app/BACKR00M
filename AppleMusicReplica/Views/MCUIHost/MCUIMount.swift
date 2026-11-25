#if MCUI_LIVE
import SwiftUI
import UIKit

@MainActor final class MCUISession {
    static let shared = MCUISession()

    private var controller: BackroomController?
    private var swipe: MCUIMiniSwipe?
    private var installation: MCUI.NowPlayingInstallation<BackroomController>?
    private weak var tabBarController: UITabBarController?

    func attach(to tabBarController: UITabBarController, player: PlaybackCoordinator) {
        #if DEBUG
        TouchLog.log("mcui attach reached tabs=\(type(of: tabBarController)) same=\(self.tabBarController === tabBarController) accessory=\(tabBarController.bottomAccessory != nil)")
        #endif
        defer { installSwipe(on: tabBarController, player: player) }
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

    private func installSwipe(on tabBarController: UITabBarController, player: PlaybackCoordinator) {
        guard let view = tabBarController.bottomAccessory?.contentView else { return }
        let swipe = self.swipe ?? MCUIMiniSwipe(player: player)
        self.swipe = swipe
        swipe.install(on: view)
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

@MainActor final class MCUIMiniSwipe: NSObject, UIGestureRecognizerDelegate {
    enum Direction: CustomStringConvertible {
        case previous
        case next

        var description: String {
            switch self {
            case .previous: "previous"
            case .next: "next"
            }
        }
    }

    private let player: PlaybackCoordinator
    private let pan: UIPanGestureRecognizer
    private var direction: Direction?
    private var progress: CGFloat = 0

    init(player: PlaybackCoordinator) {
        self.player = player
        self.pan = UIPanGestureRecognizer()
        super.init()
        pan.addTarget(self, action: #selector(handle(_:)))
        pan.delegate = self
    }

    func install(on view: UIView) {
        guard pan.view !== view else { return }
        pan.view?.removeGestureRecognizer(pan)
        view.addGestureRecognizer(pan)
        #if DEBUG
        TouchLog.log("mcui swipe installed on=\(type(of: view)) size=\(view.bounds.size)")
        #endif
    }

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard gestureRecognizer === pan, let view = pan.view else { return true }
        let velocity = pan.velocity(in: view)
        guard abs(velocity.y) < abs(velocity.x) else {
            #if DEBUG
            TouchLog.log("mcui swipe ignored velocity=\(velocity)")
            #endif
            return false
        }
        return true
    }

    @objc private func handle(_ pan: UIPanGestureRecognizer) {
        guard let view = pan.view else { return }
        let moved = pan.translation(in: view)
        let velocity = pan.velocity(in: view)
        let width = view.bounds.width
        switch pan.state {
        case .began:
            let candidate: Direction = moved.x >= 0 ? .previous : .next
            let allowed = candidate == .next ? player.canSkipNext() : player.canSkipPrevious()
            direction = allowed ? candidate : nil
            progress = 0
            #if DEBUG
            TouchLog.log("mcui swipe began direction=\(candidate) allowed=\(allowed)")
            #endif
        case .changed:
            guard width > 0 else { return }
            progress = abs(moved.x) / width
        case .ended:
            defer { direction = nil }
            guard let direction else { return }
            guard abs(velocity.x) > width * 0.5 || progress >= 0.5 else {
                #if DEBUG
                TouchLog.log("mcui swipe cancelled thresholds progress=\(progress) velocity=\(velocity.x)")
                #endif
                return
            }
            let sign: CGFloat = direction == .next ? -1 : 1
            let opposite = moved.x * sign < 0 || (velocity.x * sign < 0 && abs(velocity.x) > width * 0.5)
            guard !opposite else {
                #if DEBUG
                TouchLog.log("mcui swipe cancelled opposite direction=\(direction) moved=\(moved.x)")
                #endif
                return
            }
            #if DEBUG
            TouchLog.log("mcui swipe ended direction=\(direction) progress=\(progress) velocity=\(velocity.x)")
            #endif
            switch direction {
            case .previous: player.skipToPrevious()
            case .next: player.skipToNext()
            }
        case .cancelled, .failed:
            direction = nil
            #if DEBUG
            TouchLog.log("mcui swipe cancelled state=\(pan.state.rawValue)")
            #endif
        default:
            break
        }
    }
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
