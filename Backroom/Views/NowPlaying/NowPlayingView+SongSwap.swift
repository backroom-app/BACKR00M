import SwiftUI
import TipKit
import UIKit
import AVKit
import LNPopupUI // .popupTransitionTarget() — popup bar artwork handoff

extension NowPlayingView {
    /// Drag layers replace the crossfade block while any drag activity lives.
    var dragMode: Bool {
        skipGate.dragging || skipGate.dragDirection != nil || commitInFlight || retreating
    }

    /// Unique id of the text the player is telling us to show (drives the
    /// swap when it changes).
    var incomingKey: String {
        songID ?? "\(song.title)|\(artists)"
    }

    /// Identity of the text currently rendered — bumping it inside an
    /// animation is what triggers the crossfade/slide.
    var shownTextKey: String {
        "\(shownTitle)|\(shownArtists)"
    }

    // MARK: - Art swipe → text swap

    /// Swap the mirrored text inside an animation so the old block slides out
    /// and the new one slides in (matching the popup bar's text animation).
    var barSlide: CGFloat {
        guard dragMode else { return 0 }
        return SongSwipeBar.slide(textSlide: oldSlide, textSpan: Self.textWindowWidth + Self.swipeTextGap, barWidth: barRowWidth)
    }

    var barFade: Double {
        guard dragMode else { return 1 }
        return SongSwipeBar.outgoingOpacity(textSlide: oldSlide, textSpan: Self.textWindowWidth + Self.swipeTextGap)
    }

    @ViewBuilder var incomingBar: some View {
        if dragMode, barRowWidth > 0,
           let dir = skipGate.dragDirection ?? skipGate.lastArmedDirection,
           let next = commitInFlight ? commitPreview : (dir == .next ? swipeNext : swipePrevious) {
            PlaybackBarRow(clock: restClock, duration: 0, isPlaying: false, onScrub: { _ in },
                           songKey: "\(next.title)|\(next.artists)")
                .opacity(SongSwipeBar.incomingOpacity(textSlide: oldSlide, textSpan: Self.textWindowWidth + Self.swipeTextGap))
                .offset(x: SongSwipeBar.incomingOffset(toNext: dir == .next, textSpan: Self.textWindowWidth + Self.swipeTextGap,
                                                       barWidth: barRowWidth))
                .allowsHitTesting(false)
        }
    }

    func dropCommitPose() {
        poseWaitsForLoad = false
        commitInFlight = false
        commitPreview = nil
        skipGate.dragDirection = nil
        skipGate.dragging = false
        skipGate.dragX = 0
    }

    func performTextSwap() {
        let newTitle = song.title
        let newArtists = artists
        withAnimation(.easeOut(duration: 0.28)) {
            shownTitle = newTitle
            shownArtists = newArtists
        }
    }
}
