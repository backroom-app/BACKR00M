import Combine
import MediaPlayer
import UIKit

/// "Lyrics on the lock screen" (the spoti.pw feature): the current lyric
/// line takes the artwork's place on the lock screen, with the next line
/// underneath, updating as the song plays.
///
/// Implementation rides the app's existing lock-screen artwork slot: each
/// line change renders a still (current line large, next line dim) and the
/// next `updateNowPlayingInfo` heartbeat (0.2 s) publishes it as
/// `MPMediaItemPropertyArtwork`. The system swaps the lock-screen art
/// live — no unlock, no Live Activity needed. The upgrade path (true
/// word-level motion via `MPMediaItemAnimatedArtwork` clips or an ActivityKit
/// widget) is documented in GOAL.md as phase 2; this build ships the still.
///
/// Enabled by the Mod Settings switch; disabled = the regular artwork path
/// (byte-identical to today).
@MainActor
final class LyricLockScreenService {
    static let shared = LyricLockScreenService()

    private var trackID: String?
    private var lyrics: Lyrics?
    private var activeIndex: Int?
    private var loadTask: Task<Void, Never>?
    private var clockCancellable: AnyCancellable?
    /// Tracks whose lyrics answer came back without synced lines: the provider
    /// may only fall back to the plain cover once the answer is in and holds
    /// no synced lyrics.
    private var noSyncedLyricsIDs: Set<String> = []
    /// Tracks whose first lyric sheet was plain text but a provider held the
    /// timed sheet: the lock screen's answer for them, so the second play
    /// doesn't redo the candidates pass. Lock-screen-local on purpose — the
    /// shared cache keeps the first sheet for the pane, stars untouched.
    private var syncedMemo = LRUCache<String, Lyrics>(limit: 256)
    /// The item being monitored, and the last clock time seen: a large
    /// BACKWARD jump is a replay without a track change (no track hooks
    /// fire), which is the only path that never kicks a missing motion
    /// render — detected here so it can.
    private var trackedItem: MediaItem?
    private var lastTime: TimeInterval = 0

    private init() {}

    /// Wire to the playing track: fetch lyrics, watch the playback clock,
    /// render on line changes. Cheap to call repeatedly (track change guard).
    func startMonitoring(player: PlaybackCoordinator, track: MediaItem?) {
        guard ModSettings.shared.lockScreenLyrics else { return }
        guard track?.id != trackID else { return }
        stopMonitoring()
        guard let track else { return }
        trackID = track.id
        trackedItem = track
        lastTime = 0
        loadTask = Task { [weak self] in
            let resolved = await LyricsService.lyrics(for: track)
            guard let self, self.trackID == track.id else { return }
            // The cached sheet is the FIRST provider's answer, not the SYNCED
            // one: a track can resolve to plain text while another provider
            // holds the timed sheet the pane's refresh button would land on.
            // The lock screen needs synced lines, so on an unsynced first
            // answer it takes the same candidates pass — the sheet a refresh
            // tap would reach — and remembers it per track. The pane itself is
            // untouched: its default, its refresh order and its starred
            // override keep working exactly as before.
            var synced: Lyrics? = (resolved?.isSynced ?? false) ? resolved : nil
            if synced == nil, resolved != nil {
                synced = self.syncedMemo.value(for: track.id)
            }
            if synced == nil, resolved != nil,
               let first = await LyricsService.candidates(for: track).first(where: { $0.isSynced }) {
                synced = first
                // Bounded by the LRU itself (256): the evicted entry is the
                // stalest track, not the whole memo like the old clear-all.
                self.syncedMemo.set(first, for: track.id)
            }
            guard self.trackID == track.id else { return }
            self.lyrics = synced
            if self.lyrics == nil {
                if self.noSyncedLyricsIDs.count > 256 { self.noSyncedLyricsIDs.removeAll() }
                self.noSyncedLyricsIDs.insert(track.id)
            }
            self.activeIndex = nil
            // Render this song's lyric video NOW, with the cover as its
            // background. The animated cover's own asset arrives seconds later;
            // that render replaces this one and the words stay put. Waiting for
            // the motion asset would mean showing the old per-line thumbnail
            // for the first several seconds of every song.
            if let synced {
                let duration = track.duration ?? player.duration
                LyricVideoStore.shared.render(track: track,
                                              lyrics: synced,
                                              duration: duration,
                                              motion: nil)
                // The motion asset may already be local (prepare won the race
                // against the lyrics fetch). Same song, different file, no
                // conflict — and the moment the motion master lands it is
                // preferred, so the art starts moving under the words.
                if let motion = AnimatedArtworkService.shared.motionAssetURL(for: track) {
                    LyricVideoStore.shared.render(track: track,
                                                  lyrics: synced,
                                                  duration: duration,
                                                  motion: motion)
                }
            }
            // The clock drives line changes; the subscription lives until the
            // next track swap (pauses just stop the index from moving).
            self.clockCancellable = player.clock.$time
                .removeDuplicates { abs($0 - $1) < 0.15 }
                .sink { [weak self] time in self?.update(at: time) }
        }
    }

    /// True while this track's lyrics have not answered yet (feature on).
    /// The animated slot belongs to the lyrics — not the wordless cover — for
    /// this track: monitoring started and the answer wasn't definitively
    /// unsynced. While true the provider holds the slot (nil) instead of
    /// publishing the plain cover, which is what parked a lyric-less 3:4 box
    /// on the lock screen ahead of (and instead of) the words.
    /// Change-only provider diary: the provider reports on every push, so
    /// only a CHANGE is logged — one line per state, not one per tick.
    private var lastProviderNote = ""
    func noteProvider(_ msg: String) {
        guard msg != lastProviderNote else { return }
        lastProviderNote = msg
        ArtworkDiary.note("anim provider: " + msg)
    }

    func isLyricsIntended(for track: MediaItem) -> Bool {
        ModSettings.shared.lockScreenLyrics && track.id == trackID && !noSyncedLyricsIDs.contains(track.id)
    }

    func stopMonitoring() {
        loadTask?.cancel()
        loadTask = nil
        clockCancellable?.cancel()
        clockCancellable = nil
        trackID = nil
        lyrics = nil
        activeIndex = nil
        trackedItem = nil
        lastTime = 0
    }

    /// The synced lyrics already resolved for `track`, if they are this
    /// track's — the input the lyric video renderer bakes into frames.
    func syncedLyrics(for track: MediaItem) -> Lyrics? {
        guard track.id == trackID, let lyrics, lyrics.isSynced else { return nil }
        return lyrics
    }

    /// Clock tick → active line (the LyricsPane rule: the LAST line whose
    /// timestamp has passed, tolerant of interleaved/overlapping lines).
    private func update(at time: TimeInterval) {
        guard let lyrics, lyrics.isSynced else { return }
        let jumpedBack = time < lastTime - 5
        lastTime = time
        if jumpedBack, let item = trackedItem, item.id == trackID,
           let duration = item.duration, duration > 1 {
            // Jumped back to (near) the start: a replay without a track
            // change, which fires none of the track hooks — so if the motion
            // master is missing, nothing would ever build it. Finished masters
            // make this a no-op; the drift rule re-cuts the serving slice.
            LyricVideoStore.shared.renderUnlessReady(track: item,
                                                     lyrics: lyrics,
                                                     duration: duration,
                                                     motion: AnimatedArtworkService.shared.motionAssetURL(for: item))
        }
        let offset = trackID.map { LyricsService.timingOffset(for: $0) } ?? 0
        let newIndex = Self.activeLineIndex(in: lyrics, at: time + offset)
        if newIndex != activeIndex {
            activeIndex = newIndex
            // Heartbeat republish picks the new render up within 0.2 s.
            MusicBackend.shared.player.republishNowPlaying()
        }
    }

    /// Pure active-line selection (extracted for unit tests): the last line
    /// whose timestamp has passed at `time + 0.08`, scanning the whole list
    /// rather than stopping at the first future line — multilingual and
    /// duet tracks interleave overlapping or out-of-order lines.
    nonisolated static func activeLineIndex(in lyrics: Lyrics, at time: TimeInterval) -> Int? {
        guard lyrics.isSynced else { return nil }
        let now = time + 0.08
        var best: (index: Int, time: TimeInterval)?
        for (index, line) in lyrics.lines.enumerated() {
            guard let lineTime = line.time, lineTime <= now else { continue }
            if best == nil || lineTime >= best!.time { best = (index, lineTime) }
        }
        return best?.index
    }
}
