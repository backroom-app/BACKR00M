import SwiftUI
import TipKit
import UIKit
import AVKit
import LNPopupUI // .popupTransitionTarget() — popup bar artwork handoff

@MainActor
enum MusicVideoScreen {
    private static weak var shown: AVPlayerViewController?

    static func open(_ player: AVPlayer) {
        guard shown == nil, let top = TopController.shown else { return }
        let screen = AVPlayerViewController()
        screen.player = player
        screen.updatesNowPlayingInfoCenter = false
        screen.allowsPictureInPicturePlayback = false
        screen.modalPresentationStyle = .fullScreen
        shown = screen
        top.present(screen, animated: true)
    }

    static func follow(_ player: AVPlayer?) {
        guard let screen = shown, screen.player !== player else { return }
        if let player {
            screen.player = player
        } else {
            screen.dismiss(animated: true)
        }
    }
}
