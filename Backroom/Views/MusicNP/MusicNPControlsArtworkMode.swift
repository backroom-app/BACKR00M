import UIKit

@MainActor
extension MusicNPMusicNowPlayingControlsViewController {
    // 0x1001b3a10
    func updateArtworkMode(_ contentView: MusicNPNowPlayingContentView) {
        contentView.setArtwork((nowPlaying ?? MusicNPSession.shared.player)?.currentTrack?.artworkURL) // guess
        if contentView.mode.kind == 0 {
            if artworkView == nil || artworkView?.alpha != 1 {
                UIView.animate(withDuration: 0.15) { [weak self] in
                    self?.artworkView?.alpha = 1 // 0x1001d0810
                }
            }
            contentView.musicNP_showArtworkIfNeeded()
        }
        if deferArtworkModeUpdates { return }

        if (1...2).contains(mode) || (mode == 3 && shouldUseCollapsedModeInCompactExtended) {
            let old = contentView.mode.rawValue
            contentView.mode = MusicNPNowPlayingContentViewMode(rawValue: 0x8000)
            if old == 0x8000 { return }
            contentView.updateCornerConfiguration() // 0x10004716c
            contentView.musicNP_showArtworkIfNeeded()
            contentView.setNeedsLayout()
            return
        }

        let playing: Bool
        if let coordinator = nowPlaying ?? MusicNPSession.shared.player { // guess: Backroom's player when controls.nowPlaying is unset
            playing = coordinator.isPlaying
        } else if let path = nowPlayingPath as? NSObject {
            playing = !(path.responds(to: NSSelectorFromString("isSystemMusicPath")) && (path.value(forKey: "isSystemMusicPath") as? Bool) == true) // 0x1010205c0
        } else {
            playing = false
        }
        contentView.musicNP_updateSquareMotionMode(playing: playing, flag8: playingItemHasVideo(), nowPlayingShouldShowMotionBackground: nowPlayingShouldShowMotionBackground) // 0x1001d0804
    }
}
