import SwiftUI
import TipKit
import UIKit
import AVKit
import LNPopupUI // .popupTransitionTarget() — popup bar artwork handoff

extension NowPlayingView {
    var songComments: SongComments { SongComments.shared }
    var commentsKey: String { "\(incomingKey)|\(duration.isFinite ? Int(duration) : 0)" }
    var commentsOpen: Bool { showQueue && queueTab == .comments }
    var lyricsOpen: Bool { showQueue && queueTab == .lyrics }
    var lyricsDrop: CGFloat { max(volumeRowHeight - Design.NowPlaying.volumeRowTop + Design.NowPlaying.controlRowTop, 0) }

    // MARK: - Bottom row pane buttons (queue ⇄ lyrics)

    /// The two bottom-row glyphs are panes, not toggles: tapping the one that's
    /// already showing closes the overlay, tapping the other switches straight
    /// across. Either way the highlight lands on the pane being shown.
    func showPane(_ pane: QueueTab) {
        if showQueue && queueTab == pane {
            showQueue = false
        } else {
            queueTab = pane
            showQueue = true
        }
    }

    func openComment(_ id: String) {
        songComments.show(id)
        queueTab = .comments
        showQueue = true
    }

    /// Whether the current track has lyrics, as far as the warmed cache knows:
    /// `true` / `false` once resolved, `nil` while still looking. The button
    /// reads this instead of polling, so it never dims a track that has lyrics
    /// just because the lookup hasn't finished.
    private var lyricsAvailable: Bool? {
        currentTrack.flatMap { LyricsService.cachedHasLyrics(for: $0) }
    }

    /// Ghost (0.1) is the "this track has no lyrics" look; anything unresolved
    /// sits in between so the control never blinks out on a track change.
    var lyricsOpacity: Double {
        switch lyricsAvailable {
        case true: 0.45
        case false: 0.1
        case nil: 0.35
        }
    }

    /// Resolve lyrics for the playing track and the ones either side of it, so
    /// the button's state is correct before the user reaches for it — and stays
    /// correct when the player advances on its own.
    func prefetchLyrics() {
        // Read the coordinator directly instead of observing it: this view is
        // deliberately insulated from the player's 0.2s tick.
        let player = MusicBackend.shared.player
        var tracks: [MediaItem] = []
        if let current = currentTrack { tracks.append(current) }
        let state = LibraryState.shared
        let position = state.queuePosition
        if state.queue.indices.contains(position + 1), let next = state.song(state.queue[position + 1]) { tracks.append(next) }
        if state.queue.indices.contains(position - 1), let previous = state.song(state.queue[position - 1]) { tracks.append(previous) }
        LyricsService.prefetch(tracks)
    }
}
