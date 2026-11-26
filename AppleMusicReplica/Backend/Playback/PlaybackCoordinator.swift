import TrackerKit
import AVFoundation
import Combine
import Foundation
import MediaPlayer
import os
import SwiftUI
import UIKit

/// Owns "what's playing right now" for the whole app.
///
/// Every track is a local file played through AVPlayer (Apple Music catalog
/// streaming was scrapped). The coordinator owns the audio session, lock
/// screen info, remote commands and interruption handling, and feeds
/// `ScrobbleService` so Last.fm sees every listen.
@MainActor
final class PlaybackCoordinator: ObservableObject {
    enum RepeatMode: Equatable { case off, all, one }

    struct PlaybackError: Error, Equatable {
        let reason: String
    }

    @Published private(set) var currentTrack: MediaItem?

    /// The live engine **when it is playing a video**, for the now-playing art
    /// slot to draw frames into. Nil for every audio track, so the traced cover
    /// path is untouched.
    var videoPlayer: AVPlayer? { currentTrack?.isMusicVideo == true ? avPlayer : nil }
    @Published private(set) var isPlaying = false
    /// High-frequency position, published on its OWN object (`clock`) so a
    /// 0.2s tick invalidates only the scrub row — never `ContentView` and the
    /// whole popup tree. Reads stay source-compatible via this accessor.
    let clock = PlaybackClock()
    var currentTime: TimeInterval { clock.time }
    @Published private(set) var duration: TimeInterval = 0
    /// 0...1. Drives the Now Playing volume bar; setting it controls the real
    /// device output volume (falling back to the AVPlayer's own volume when
    /// the system slider is unavailable).
    @Published var volume: Float = 1
    @Published private(set) var repeatMode: RepeatMode = .off
    @Published private(set) var isShuffled = false
    /// Crossfade on track change (5s overlapping handoff at track end,
    /// 1.2s overlap on manual skips — see MARK Crossfade). Persisted user
    /// preference, toggled from the queue pills.
    @Published private(set) var isCrossfadeEnabled: Bool =
        FileDefaults.shared.bool(forKey: "AMRCrossfadeEnabled")
    /// Playback speed multiplier (0.5x ... 2.0x). Default 1.0x.
    @Published private(set) var playbackRate: Float = 1.0
    /// True = `.varispeed` (pitch shifts naturally with speed: slowed/nightcore).
    /// False = `.spectral` (speed changes while original pitch is preserved).
    @Published private(set) var pitchFollowsSpeed: Bool = true

    enum SleepTimerMode: Equatable {
        case off
        case untilDate(Date)
        case endOfCurrentTrack
    }
    @Published private(set) var sleepTimerMode: SleepTimerMode = .off
    @Published private(set) var sleepTimerRemainingSeconds: TimeInterval? = nil

    /// Real seconds listened on the currently loaded track (feeds stats.fm history).
    private var currentTrackListenedSeconds: TimeInterval = 0
    /// Serializes play(): every play() takes a generation number; a play
    /// that was superseded (slower resolve losing to a newer skip, a stale
    /// end-observer firing mid-swap) aborts instead of clobbering the engine
    /// — the old "swipe near the end skips two songs" double-advance.
    private var playGeneration = 0
    private var resolvingPlayGeneration: Int?
    private var endHeldDuringResolve: AVPlayerItem?
    /// The crossfade tick's OWN generation + in-flight flag — never the
    /// shared playGeneration. The tick used to bump the user-play counter,
    /// so a tap in the last five seconds failed its generation check and
    /// was silently dropped; and every 0.2s tick superseded the previous
    /// resolve, bursting requests for stream tracks. A user play() bumps
    /// overlapGeneration to cancel a pending overlap resolve.
    private var overlapGeneration = 0
    private var overlapResolving = false
    /// The item the end-observer belongs to. A track end only advances when
    /// its item is still the current one — a swapped-away engine reaching
    /// its end afterwards is ignored instead of advancing twice.
    private var currentPlayerItem: AVPlayerItem?
    /// Pre-picked next index under shuffle. Shuffle order is stable (built
    /// once when shuffle turns on); the next pick is drawn ahead of time so
    /// the swipe preview, the queue pills, the crossfade starter, and
    /// advance() always agree. Nil = linear rules apply / no next known yet.
    private var shuffleNext: Int?
    /// Live overlap handoff (nil when not overlapping). The outgoing engine
    /// keeps playing while the incoming starts early at volume 0; tick()
    /// ramps both and completion swaps them. See MARK Crossfade.
    private struct OverlapState {
        var incoming: AVPlayer
        var incomingItem: AVPlayerItem
        var track: MediaItem
        var index: Int
        var elapsed: TimeInterval
        var window: TimeInterval
        var oldBaseVolume: Float
        var newTargetVolume: Float
    }
    private var overlap: OverlapState?
    private var overlapEndObserver: AnyCancellable?
    /// Track id whose overlap resolve already failed (don't retry every
    /// tick — fall back to a clean cut at the boundary instead).
    private var overlapExhaustedTrackID: String?
    /// Resolved URL + loaded asset for the previous/next track (see MARK
    /// Neighbor preload). Never holds more than those two.
    private struct Preloaded { let url: URL; let asset: AVURLAsset?; let at: Date }
    private var preloaded: [String: Preloaded] = [:]
    private var preloadTask: Task<Void, Never>?
    private var preloadIDs: [String] = []
    private var diskPreloadEnabled = false
    private var cacheWanted: [MediaItem] = []
    private var cacheTasks: [String: Task<Void, Never>] = [:]
    private var cacheTokens: [String: UUID] = [:]
    private static let cacheConcurrency = 3
    /// Ids not to retry this session (failed, range-gated, already offline);
    /// cleared on foreground.
    private var cacheSkip: Set<String> = []
    private var cacheAttempts: [String: Int] = [:]
    private var envelopeWarmedID: String?
    /// Ids that have been inside the window this session (most recent first).
    private var keptThisSession: [String] = []
    private var settingsBag = Set<AnyCancellable>()
    private static let sessionCap = 60
    @Published private(set) var queue: [MediaItem] = []
    @Published private(set) var queuePosition = 0

    private let scrobbles: ScrobbleService
    /// Recently listened tracks (the queue overlay's History list).
    private let playHistory = PlayHistoryStore.shared

    /// Turns a module-backed MediaItem into a playable stream URL right before
    /// playback starts. Set by MusicBackend to the ModuleRegistry's resolver.
    /// Local files never consult it.
    var streamResolver: (@MainActor (MediaItem) async throws -> URL)?

    /// iOS 26 animated lock-screen artwork (an `MPMediaItemAnimatedArtwork`
    /// cached by AnimatedArtworkService). Asked on EVERY now-playing push so a
    /// system strip is re-injected within a tick.
    var animatedArtworkProvider: (@MainActor (MediaItem) -> MPMediaItemAnimatedArtwork?)?

    /// Fired when a track actually starts (local or module). MusicBackend uses
    /// it to kick the async animated-artwork resolution, then republish.
    var onPlaybackStarted: (@MainActor (MediaItem) -> Void)?

    private var avPlayer: AVPlayer?
    private var avEndObserver: AnyCancellable?
    private var tickTimer: Timer?
    private var remoteCommandsWired = false
    private var lastReportedTime: TimeInterval = 0
    /// When the session was last written (see the throttled save in `tick`).
    private var lastSessionSaveAt = Date.distantPast
    /// Fingerprint of the queue at the last save: re-encoding ~1000 rows
    /// of JSON on the main actor every 5s hitched the UI, so unchanged
    /// queues only re-save on a 60s heartbeat (kill-restore lands within
    /// a minute of the true position — plenty for music).
    private var lastSessionFingerprint = ""
    /// Non-nil while a scrub seek is still landing: the UI shows the seek
    /// target (never the pre-seek position) until the player actually gets
    /// there, so the bar doesn't yank back after you release.
    private var pendingSeekTarget: TimeInterval?
    private var seekIssuedAt: Date?
    /// How many consecutive seconds the device output has been muted while
    /// playing — past the threshold the player pauses so dead air never
    /// counts toward a scrobble.
    private var silentElapsed: TimeInterval = 0
    /// Lock-screen artwork is built and cached by `NowPlayingArtworkStore`
    /// (local covers decode once per track; remote covers are fetched and
    /// cached on disk) — see the lookup in `updateNowPlayingInfo`.

    init(scrobbles: ScrobbleService) {
        self.scrobbles = scrobbles
        // Launch before first paint: the bar + albums must already show on
        // open, not pop in a second later when ContentView's .task fires.
        // Sync, cheap (one JSON blob + stat calls), never plays audio.
        _ = restoreLastSession()
        LibraryState.shared.watch(.refreshed) { [weak self] in
            guard let self else { return false }
            self.revalidateCurrentTrack()
            return true
        }
        // Back in the foreground: finish any neighbour preload the background
        // cut short (a still-running one is left alone, see schedulePreload).
        NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.cacheSkip.removeAll()
                self?.cacheAttempts.removeAll()
                self?.schedulePreload()
                // The bar must open at the device's real volume, not the
                // initial 1.0: attach the hidden slider now (a window exists
                // by this point), then read it once it has synced.
                _ = SystemVolume.isAvailable
                self?.startVolumeWatch()
                try? await Task.sleep(nanoseconds: 300_000_000)
                self?.syncVolumeFromSystem()
            }
        }
        NotificationCenter.default.addObserver(
            forName: UIApplication.willResignActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in Task { @MainActor [weak self] in self?.stopVolumeWatch() } }
        if UIApplication.shared.applicationState == .active { startVolumeWatch() }
        // Preload settings and the metered-network flag change what should be cached.
        NetworkPath.start()
        ModSettings.shared.$preloadWindow.dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.schedulePreload() }
            .store(in: &settingsBag)
        ModSettings.shared.$preloadWifiOnly.dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.pumpCache() }
            .store(in: &settingsBag)
        NotificationCenter.default.publisher(for: .AMRNetworkPathChanged)
            .sink { [weak self] _ in self?.pumpCache() }
            .store(in: &settingsBag)
    }

    /// True when the current track's audio is gone (local file deleted /\
    /// archived). Views show the missing-song fallback: placeholder art,\
    /// no artist, title "Now Playing". Recurring: re-checked on every\
    /// track change + every library refresh, so ANY path that strands a\
    /// song (restore, delete, archive, Files-app wipe) lands here.
    @Published private(set) var currentTrackMissing = false

    /// File-exists check for one track. Stream rows never go missing —
    /// they re-resolve online and don't depend on the folder.
    func isTrackMissing(_ track: MediaItem) -> Bool {
        guard case .localFile(let url) = track.source else { return false }
        return !FileManager.default.fileExists(atPath: url.path)
    }

    static func libraryTwin(for track: MediaItem, in library: [MediaItem]) -> MediaItem? {
        guard let name = track.localFileURL?.lastPathComponent else { return nil }
        return library.first { candidate in
            guard let url = candidate.localFileURL else { return false }
            return url.lastPathComponent == name && FileManager.default.fileExists(atPath: url.path)
        }
    }

    /// Re-run the missing check for the current track. Called on every
    /// track change (didSet below) + every library refresh.
    private func revalidateCurrentTrack() {
        currentTrackMissing = currentTrack.map(isTrackMissing) ?? false
    }

    /// Display fallbacks for a track that may be missing. Use these
    /// everywhere a song surfaces (bar, Now Playing) — never raw metadata.
    func displayTitle(for track: MediaItem) -> String {
        isTrackMissing(track) ? "Now Playing" : track.title
    }
    func displayArtist(for track: MediaItem) -> String {
        if isTrackMissing(track) { return "" }
        if !track.artistName.isEmpty { return track.artistName }
        if let albumArtist = track.albumArtistName, !albumArtist.isEmpty { return albumArtist }
        return track.albumTitle ?? ""
    }
    func displayArtworkURL(for track: MediaItem) -> URL? {
        isTrackMissing(track) ? nil : track.artworkURL
    }

    func reset() {
        cancelOverlap()
        pause()
        currentTrack = nil
        currentTrackMissing = false
        isPlaying = false
        clock.time = 0
        duration = 0
        avPlayer = nil
        currentPlayerItem = nil
        avEndObserver?.cancel()
        tickTimer?.invalidate()
        tickTimer = nil
        // Nothing is playing anymore: drop the saved session too, or the next
        // launch would restore a track the user has just cleared.
        persistSession()
    }

    // MARK: - Session restore (don't lose the song on restart)

    /// Write the current state out. Called on every track start and on pause,
    /// and (throttled) from the ticker so the position survives a kill too.
    func persistSession() {
        guard let track = currentTrack else {
            // Nothing playing: clear the blob rather than restoring a stale
            // session that the user has since moved away from (a "clear
            // library"-style reset, or the queue being emptied).
            PlaybackSessionStore.shared.clear()
            return
        }
        PlaybackSessionStore.shared.save(
            SavedPlaybackSession(track: track,
                                 queue: queue.isEmpty ? [track] : queue,
                                 queuePosition: queue.isEmpty ? 0 : queuePosition,
                                 elapsed: clock.time,
                                 queueDuration: duration > 0 ? duration : nil,
                                 wasPlaying: isPlaying)
        )
    }

    /// Restore the last session into the UI: the bar shows the track, paused,
    /// positioned where it stopped. Returns false when there was nothing to
    /// restore (or the blob is too corrupt to use).
    ///
    /// No engine starts here and no audio plays. The restore deliberately
    /// lands PAUSED even when the session was saved mid-playback —
    /// auto-resuming audio from a cold launch is both surprising and (for a
    /// media app) an interruption the user never asked for. The user taps
    /// play; the position is where they left it.
    /// Rows whose local file is gone (folder wiped, Files-app delete) can
    /// never play — drop them so the queue, the restored bar, and skip
    /// can't strand on corpses. Stream rows stay: they re-resolve online
    /// and don't depend on the folder.
    private static func pruningMissingFiles(_ items: [MediaItem]) -> [MediaItem] {
        items.filter {
            guard case .localFile(let url) = $0.source else { return true }
            return FileManager.default.fileExists(atPath: url.path)
        }
    }

    @discardableResult
    func restoreLastSession() -> Bool {
        // Never clobber a live session (e.g. warmUp racing an early play).
        guard currentTrack == nil, queue.isEmpty else { return false }
        guard let saved = PlaybackSessionStore.shared.load() else { return false }

        let restored = saved.queue.isEmpty ? [saved.track] : saved.queue
        // Dead local rows stay in the restored queue ON PURPOSE: the bar
        // + Now Playing show the missing-song fallback (placeholder art,
        // no artist, "Now Playing") instead of a blank bar. Tapping play
        // on one fails loud in play(); skips move past them.
        guard !restored.isEmpty else { return false }
        queue = restored
        // A stale blob can carry a position past the queue's end (a queue
        // that shrank after the save). Clamp rather than trust it.
        queuePosition = min(max(saved.queuePosition, 0), queue.count - 1)
        currentTrack = queue[queuePosition]
        revalidateCurrentTrack()
        // Clamp the position into the track's real duration: a stale blob can
        // claim a spot past the end, and AVPlayer would then refuse to show a
        // scrubber at all.
        let knownDuration = saved.queueDuration ?? currentTrack?.duration ?? 0
        let elapsed = min(max(saved.elapsed, 0), max(knownDuration - 0.5, 0))
        clock.time = elapsed
        duration = knownDuration
        isPlaying = false
        lastReportedTime = elapsed
        wireRemoteCommandsIfNeeded()
        // Paint the lock screen too, not just the in-app bar: Apple Music
        // shows the last track on relaunch, and the remote play command now
        // resumes it (rate 0 = paused, which is exactly what we restored).
        republishNowPlaying()
        return true
    }

    /// Start the restored track at the position it was saved at. Separate
    /// from `togglePlayPause` because `play` is async: the transport action
    /// must return immediately and the engine is built a moment later.
    private func resumeRestoredTrack() {
        guard let track = currentTrack else { return }
        // `clock.time` holds the restored position; capture it before `play`,
        // which reprograms the clock.
        let resumeAt = clock.time
        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                try await self.play(track, startAt: resumeAt)
            } catch {
                // A failed resume leaves the restored bar exactly as it was:
                // the track is still shown, and the button can be tapped again.
                NSLog("[AMR] resume of restored session failed: \(error)")
            }
        }
    }

    // MARK: - Play

    /// Play a `track` — a local file or a module track whose stream URL the
    /// resolver fetches first. `queue` replaces the play queue (and `position`
    /// points at `track` inside it) when provided.
    /// `startAt` resumes a track at a position other than 0 — used only by
    /// `resumeRestoredTrack`, so a restored session plays from where it was
    /// left instead of starting over.
    func play(_ track: MediaItem, queue newQueue: [MediaItem]? = nil,
              startAt: TimeInterval = 0) async throws {
        let signpost = LaunchProbe.signposter.beginInterval("Play start", id: LaunchProbe.signposter.makeSignpostID())
        defer { LaunchProbe.signposter.endInterval("Play start", signpost) }
        // Now Playing reads the row's artwork: swap in the album's saved cover.
        amrCoverLog("SKIP play() start \(track.title)")
        guard AlbumFocus.shared.allows(track) else {
            AlbumFocus.shared.refuse()
            throw PlaybackError(reason: "Album focus is on.")
        }
        var track = AlbumFactsStore.resolved(track)
        let newQueue = newQueue.map { AlbumFocus.shared.allowed(AlbumFactsStore.resolved($0)) }
        playGeneration += 1
        overlapGeneration += 1 // a tap cancels a pending overlap resolve
        let myGen = playGeneration
        resolvingPlayGeneration = myGen
        cancelOverlap()
        defer { finishResolving(myGen) }
        if let newQueue {
            queue = newQueue
            queuePosition = newQueue.firstIndex(where: { $0.id == track.id }) ?? 0
        } else if queue.isEmpty {
            queue = [track]
            queuePosition = 0
        }
        if case .localFile(let url) = track.source,
           !FileManager.default.fileExists(atPath: url.path) {
            if let twin = Self.libraryTwin(for: track, in: LocalSearchIndex.shared.songs) {
                queue = queue.map { $0.id == track.id ? twin : $0 }
                track = twin
            } else {
                queue.removeAll { $0.id == track.id && $0.source.isLocalFile }
                throw PlaybackError(reason: "Audio file was deleted.")
            }
        }
        // NOTE: no reshuffle here (a shuffle used to rebuild the whole order
        // on EVERY play, so swipe previews, the up-next list, and the actual
        // next never agreed — the "shows a wrong song then corrects" bug).
        // Shuffle order is built once in toggleShuffle() and stays stable;
        // the next pick is drawn ahead into shuffleNext (see ensureShuffleNext).
        let tapAt = CFAbsoluteTimeGetCurrent()
        let url = try await playbackURL(for: track)
        amrCoverLog("SKIP url ready local=\(url.isFileURL)")
        amrTimingLog("\"\(track.title)\" url in \(Int((CFAbsoluteTimeGetCurrent() - tapAt) * 1000))ms (local=\(url.isFileURL ? 1 : 0))")
        guard myGen == playGeneration else { return }
        // Crossfade ON + switching tracks mid-playback: overlap instead of
        // cutting (auto handoffs use the tick-driven 5s window; manual skips
        // overlap 1.2s — see MARK Crossfade). Same-track replays cut.
        // Crossfade is only the natural end-of-song handoff (crossfadeTick); every play() — a
        // swipe, a skip button, a tap — cuts straight to the new track.
        cancelOverlap()
        try await startEngine(for: track, url: url, startAt: startAt)
        amrCoverLog("SKIP engine started")
        amrTimingLog("\"\(track.title)\" engine started at \(Int((CFAbsoluteTimeGetCurrent() - tapAt) * 1000))ms")
        timingTapAt = tapAt
        guard myGen == playGeneration else { return }
        ensureShuffleNext()
        wireRemoteCommandsIfNeeded()
        startTicker()
        scrobbles.playbackStarted(track: track)
        onPlaybackStarted?(track)
        // Remember the session: without this, a relaunch comes back with an
        // empty bar and the song you were on is gone. Saved after the engine
        // is up, so a failed play never overwrites a good session.
        persistSession()
    }

    private func finishResolving(_ gen: Int) {
        guard resolvingPlayGeneration == gen else { return }
        resolvingPlayGeneration = nil
        guard let held = endHeldDuringResolve else { return }
        endHeldDuringResolve = nil
        guard held === currentPlayerItem else { return }
        Self.log.info("Replaying a track end held while a new song was loading")
        Task { @MainActor in self.trackDidFinish(item: held) }
    }

    // MARK: - Crossfade (overlapping handoff)
    //
    // Spec: in the outgoing track's last 5s, the next track starts early at
    // volume 0 while the old fades out — both audible at once. At 0s the UI
    // switches and the new track continues from ~5s in (it does NOT restart).
    // Manual skips overlap 1.2s the same way. One AVPlayer can't do this, so
    // the handoff runs a second engine (overlap.incoming) beside the current
    // one; tick() ramps both and completion swaps them. Everything is gated
    // on isCrossfadeEnabled — flag off = the old cut path, untouched.

    /// Build the incoming engine and start the overlap. Synchronous after
    /// resolve, so it either installs fully or throws with the old engine
    /// untouched and still playing — a failed skip never leaves silence.
    private func beginOverlap(track: MediaItem, index: Int, url: URL, window: TimeInterval, consumePeek: Bool) throws {
        guard let old = avPlayer else { throw PlaybackError(reason: "No current engine") }
        cancelOverlap()
        if consumePeek { shuffleNext = nil }
        try configureAudioSession()
        let item = makePlayerItem(for: url)
        item.audioTimePitchAlgorithm = pitchFollowsSpeed ? .varispeed : .spectral
        let player = AVPlayer(playerItem: item)
        // FIX(airplay): with external playback allowed, routing to a Mac opens
        // a video-style session — QuickTime with a bare audio placeholder —
        // instead of a plain AirPlay audio stream like Apple Music's.
        player.allowsExternalPlayback = false
        player.usesExternalPlaybackWhileExternalScreenIsActive = false
        player.volume = 0
        overlapEndObserver = NotificationCenter.default
            .publisher(for: AVPlayerItem.didPlayToEndTimeNotification, object: item)
            .sink { [weak self, item] _ in
                // didPlayToEndTime is posted from AVFoundation's internal queue,
                // not the main thread. The sink closure only *infers* main-actor
                // isolation from its non-Sendable parameter type — Combine makes
                // no delivery-thread promise — so hop to the actor explicitly
                // instead of trusting whichever thread the notification rode in on.
                Task { @MainActor in self?.trackDidFinish(item: item) }
            }
        overlap = OverlapState(
            incoming: player, incomingItem: item, track: track, index: index,
            elapsed: 0, window: window,
            oldBaseVolume: old.volume,
            newTargetVolume: SystemVolume.isAvailable ? 1 : volume
        )
        player.playImmediately(atRate: playbackRate)
    }

    /// Drop a live overlap: freeze the incoming, restore the outgoing to
    /// full. Used by pause-paths, seeks, superseding skips, and teardown.
    private func cancelOverlap() {
        guard let st = overlap else { return }
        overlap = nil
        overlapEndObserver = nil
        st.incoming.pause()
        // Restore the outgoing only if it's still ours (a newer engine may
        // already own the slot — never touch that).
        if avPlayer !== st.incoming {
            avPlayer?.volume = SystemVolume.isAvailable ? 1 : volume
        }
    }

    /// Finish the handoff: the incoming owns the slot from its current
    /// position (it started early, so it continues from ~window in — never
    /// restarts). Bookkeeping mirrors trackDidFinish + advance-landing.
    private func completeOverlap() {
        guard let st = overlap else { return }
        overlap = nil
        overlapEndObserver = nil
        // The consumed peek pointed at this track; draw the following one.
        shuffleNext = nil
        if let prev = currentTrack, prev.id != st.track.id {
            playHistory.record(prev,
                               secondsListened: max(currentTrackListenedSeconds, clock.time),
                               completed: true)
        }
        currentTrackListenedSeconds = 0
        scrobbles.playbackEnded(completed: true)
        avPlayer?.pause()
        avPlayer = st.incoming
        currentPlayerItem = st.incomingItem
        currentTrack = st.track
        revalidateCurrentTrack()
        queuePosition = st.index
        duration = st.track.duration ?? 0
        clock.time = st.incoming.currentTime().seconds
        lastReportedTime = currentTime
        pendingSeekTarget = nil
        seekIssuedAt = nil
        ensureShuffleNext()
        // Live volume read (not the captured target): a volume change
        // mid-overlap applies from here on.
        st.incoming.volume = SystemVolume.isAvailable ? 1 : volume
        avEndObserver?.cancel()
        avEndObserver = NotificationCenter.default
            .publisher(for: AVPlayerItem.didPlayToEndTimeNotification, object: st.incomingItem)
            .sink { [weak self, item = st.incomingItem] _ in
                // Same off-main delivery as the other end observers — hop
                // explicitly (see the note in beginOverlap).
                Task { @MainActor in self?.trackDidFinish(item: item) }
            }
        Task {
            let seconds = (try? await st.incomingItem.asset.load(.duration).seconds) ?? 0
            if seconds.isFinite, seconds > 0 { self.duration = seconds }
        }
        isPlaying = true
        updateNowPlayingInfo(rate: 1)
        scrobbles.playbackStarted(track: st.track)
        onPlaybackStarted?(st.track)
    }

    /// Tick-side driver: start the auto overlap in the last 5s, progress a
    /// live one. Frozen while paused (progress advances only when playing).
    private func crossfadeTick() {
        if var st = overlap {
            guard isPlaying else { return }
            st.elapsed += 0.2
            let t = min(1.0, st.elapsed / max(0.01, st.window))
            avPlayer?.volume = st.oldBaseVolume * Float(1.0 - t)
            st.incoming.volume = st.newTargetVolume * Float(t)
            overlap = st
            if t >= 1.0 { completeOverlap() }
            return
        }
        guard resolvingPlayGeneration == nil,
              isCrossfadeEnabled, isPlaying, repeatMode != .one,
              sleepTimerMode != .endOfCurrentTrack,
              let track = currentTrack, duration > 0,
              overlapExhaustedTrackID != track.id else { return }
        guard let idx = upcomingIndex(), queue.indices.contains(idx) else { return }
        let window = min(5.0, max(1.5, duration - 1.0))
        let remaining = duration - currentTime
        guard remaining <= window, remaining > 0.3 else { return }
        guard !overlapResolving else { return }
        let target = queue[idx]
        overlapGeneration += 1
        let gen = overlapGeneration
        overlapResolving = true
        Task {
            defer { overlapResolving = false }
            do {
                let url = try await playbackURL(for: target)
                guard gen == overlapGeneration, overlap == nil, avPlayer != nil else { return }
                try beginOverlap(track: target, index: idx, url: url, window: window, consumePeek: true)
            } catch {
                // Resolve/build failed: don't retry every tick — the natural
                // end falls back to a clean cut via advance().
                overlapExhaustedTrackID = track.id
            }
        }
    }

    /// The audio URL for a track: the file itself for local rows, or the
    /// module's resolved stream for module rows. Expose publicly so the
    /// 1-Tap Offline Downloader can resolve any catalog/module/Tracker
    /// track to a downloadable stream URL.
    func resolveStreamURL(for track: MediaItem) async throws -> URL {
        try await playbackURL(for: track, bypassPreload: true)
    }

    private func playbackURL(for track: MediaItem, bypassPreload: Bool = false) async throws -> URL {
        // Offline-first: a previously downloaded remote track plays its local file.
        if case .catalogTrack(_, let trackID, _) = track.source {
            if let local = OfflineDownloadManager.localURL(forRemoteID: trackID)
                ?? OfflineDownloadManager.localURL(forRemoteID: track.id) {
                return local
            }
            // Downloads made before the remote->local index existed have no
            // mapping: fall back to a title+artist match over scanned local
            // files (and record the hit so the next play is exact).
            // Recorded as a MATCH, not a download: it's the owner's own file.
            if let local = OfflineDownloadManager.fallbackMatchURL(forRemoteID: trackID)
                ?? OfflineDownloadManager.fallbackMatchURL(forRemoteID: track.id) {
                return local
            }
            if let local = await OfflineDownloadManager.localFallback(for: track) {
                OfflineDownloadManager.recordFallbackMatch(remoteID: trackID, localURL: local)
                OfflineDownloadManager.recordFallbackMatch(remoteID: track.id, localURL: local)
                return local
            }
        } else if let local = OfflineDownloadManager.localURL(forRemoteID: track.id) {
            return local
        } else if track.source.isModuleTrack,
                  let local = OfflineDownloadManager.fallbackMatchURL(forRemoteID: track.id) {
            return local
        } else if track.source.isModuleTrack,
                  let local = await OfflineDownloadManager.localFallback(for: track) {
            OfflineDownloadManager.recordFallbackMatch(remoteID: track.id, localURL: local)
            return local
        }
        // Streams: the persisted disk copy first (no TTL, survives relaunch), then
        // a fresh preloaded link. The downloader and the preloader themselves
        // bypass both, they need the real stream.
        if !bypassPreload, !track.source.isLocalFile {
            if let file = await PreloadStore.fileURLInBackground(for: track.id) {
                NSLog("[AMR][preload] DISK HIT for \"%@\"", track.title)
                return file
            }
            if let hit = freshPreload(track.id) {
                NSLog("[AMR][preload] USED resolved link for \"%@\"", track.title)
                return hit.url
            }
        }
        switch track.source {
        case .localFile(let url):
            return url
        case .moduleTrack:
            guard let resolver = streamResolver else {
                throw PlaybackError(reason: "No module stream resolver is set.")
            }
            return try await resolver(track)
        case .createTrack(let trackID):
            return try await CreateService.shared.playURL(trackID: trackID)
        case .catalogTrack(let provider, _, let streamURL):
            // A music video plays as-is. Apple's lookup hands out the whole m4v
            // from its video CDN (never a 30 s preview), and the full-length
            // resolver below hunts *audio* — it would cheerfully swap a video
            // for the studio track and leave the user listening to a song they
            // did not pick.
            if track.isMusicVideo { return streamURL }
            // Same for Tracker: the tracker row was resolved to a
            // full-length direct audio URL (pillows/R2/…) at tap time.
            // The mainstream catalog providers (Apple/Deezer) only license a
            // 30-second preview, and a preview is not playback — those rows go
            // through the resolver to be matched to a full-length source.
            if MediaItem.isTrackerProvider(provider) { return streamURL }
            guard let resolver = streamResolver else {
                throw PlaybackError(reason: "No full-length source resolver is set.")
            }
            return try await resolver(track)
        }
    }

    private func makePlayerItem(for url: URL) -> AVPlayerItem {
        if let asset = preloaded.values.first(where: { $0.url == url })?.asset {
            NSLog("[AMR][preload] USED loaded asset %@", url.lastPathComponent)
            return AVPlayerItem(asset: asset)
        }
        guard let local = StreamAssetLoader.localURL(for: url) else {
            return AVPlayerItem(url: url)
        }
        let asset = AVURLAsset(url: local)
        asset.resourceLoader.setDelegate(StreamAssetLoader.shared,
                                         queue: StreamAssetLoader.queue)
        return AVPlayerItem(asset: asset)
    }

    // MARK: - Neighbor preload
    //
    // The active song plus 5 ahead and 5 behind (11 songs) stay ready.
    //
    // Streamed songs are kept ON DISK (PreloadStore, in Caches) so they survive
    // a relaunch, downloaded up to 3 at a time, nearest first. Every song that
    // has been inside the window this session stays cached, behind or ahead,
    // so jumping around an album or playlist never re-downloads or purges
    // anything; the first prune after the next launch trims back to the
    // window. Capped (sessionCap) so a marathon can't fill the disk.
    //   - a skip / jump -> the window moves; only songs never seen are fetched
    //   - Play Next, repeat wraps, shuffle picks -> only the slot that changed
    // Local-file songs are not stored (they already play instantly); they only
    // get their cover and loudness envelope warmed in memory.
    //
    // Re-armed from ensureShuffleNext(), which every path that can change the
    // neighbours already calls, plus playNext/playAfter, foreground and launch.
    // shortcut: repeat-mode toggles don't re-arm (they only move the
    // neighbours at the queue ends); the next track change catches up.
    // shortcut: range-gated hosts that cap a link to its first MiB can't be
    // fetched whole; those stay stream-only (logged, not cached).

    private func freshPreload(_ id: String) -> Preloaded? {
        guard let hit = preloaded[id] else { return nil }
        // A file entry lives as long as the file; a resolved stream URL
        // expires, so it only counts for 5 min.
        if hit.url.isFileURL { return FileManager.default.fileExists(atPath: hit.url.path) ? hit : nil }
        return Date().timeIntervalSince(hit.at) < 300 ? hit : nil
    }

    /// Up to `windowSize` songs ahead and behind the active one, in queue order
    /// (wrapping under repeat-all, none ahead under repeat-one). shortcut: under
    /// shuffle only the next pick is known, so just that one is ahead; the
    /// rest of the shuffle isn't decided yet.
    private func windowTracks() -> (ahead: [MediaItem], behind: [MediaItem]) {
        guard queue.indices.contains(queuePosition) else { return ([], []) }
        let size = ModSettings.shared.preloadWindow
        guard size > 0 else { return ([], []) }
        let n = queue.count
        let wrap = repeatMode == .all
        var seen: Set<String> = [queue[queuePosition].id]
        func take(_ track: MediaItem, into list: inout [MediaItem]) {
            if seen.insert(track.id).inserted { list.append(track) }
        }
        var ahead: [MediaItem] = []
        if repeatMode != .one {
            if isShuffled {
                if let next = previewNext() { take(next, into: &ahead) }
            } else {
                for k in 1...size {
                    let i = queuePosition + k
                    if i < n { take(queue[i], into: &ahead) }
                    else if wrap { take(queue[i % n], into: &ahead) }
                    else { break }
                }
            }
        }
        var behind: [MediaItem] = []
        for k in 1...size {
            let i = queuePosition - k
            if i >= 0 { take(queue[i], into: &behind) }
            else if wrap { take(queue[((i % n) + n) % n], into: &behind) }
            else { break }
        }
        return (ahead, behind)
    }

    /// Everything that has been inside the window this session stays cached,
    /// whichever side it is on, so jumping around an album or playlist never
    /// re-downloads. Nothing outside the window is purged until the next
    /// launch (the list starts empty then, so the first prune cleans up).
    /// Most recently needed first; the cap bounds disk use on a long session.
    private func updateKept(windowIDs: [String]) {
        let window = Set(windowIDs)
        keptThisSession = Array((windowIDs + keptThisSession.filter { !window.contains($0) })
            .prefix(Self.sessionCap))
    }

    /// Streamed songs that are worth a disk copy.
    private func isCacheable(_ track: MediaItem) -> Bool {
        guard !track.source.isLocalFile, !track.isMusicVideo, !isTrackMissing(track),
              OfflineDownloadManager.localURL(forRemoteID: track.id) == nil else { return false }
        // Already being downloaded for good (manual or Auto Download): don't fetch it twice.
        if let job = OfflineDownloadManager.shared.state(for: track.id), !job.isCompleted, job.error == nil {
            return false
        }
        return true
    }

    /// Called once the resolver and modules are ready (MusicBackend.warmUp):
    /// before that every stream resolve would fail and be written off.
    func warmPreloads() {
        diskPreloadEnabled = true
        schedulePreload()
    }

    private func schedulePreload() {
        guard let current = currentTrack else { return }
        let (ahead, behind) = windowTracks()
        // Light in-memory warm-up (covers, envelope) only for the immediate
        // neighbours; the disk slots cover the whole window.
        let neighbours = [ahead.first, behind.first].compactMap { $0 }
        let ids = neighbours.map(\.id)
        updateKept(windowIDs: [current.id] + (ahead + behind).map(\.id))
        if diskPreloadEnabled { syncDiskSlots(active: current, ahead: ahead, behind: behind) }
        // Restored but idle: warm the active song's envelope (the fallback backdrop's pulse).
        if avPlayer == nil, envelopeWarmedID != current.id {
            envelopeWarmedID = current.id
            Task { await warmEnvelope(for: current) }
        }
        // Same neighbours and a pass still running: let it finish (a restart
        // would cancel an in-flight cover fetch and begin it again).
        if preloadTask != nil, ids == preloadIDs { return }
        preloadTask?.cancel()
        preloadIDs = ids
        let keep = Set(keptThisSession)
        preloaded = preloaded.filter { keep.contains($0.key) }
        preloadTask = Task { [weak self] in
            for track in neighbours {
                guard let self, !Task.isCancelled else { return }
                await self.preload(track)
            }
            // Only the pass that is still current clears the slot.
            if let self, !Task.isCancelled { self.preloadTask = nil }
        }
    }

    /// Cheap in-memory warm-up for a neighbour: covers (Now Playing backdrop +
    /// lock screen) and, once an engine exists, the audio envelope.
    private func preload(_ track: MediaItem) async {
        let t0 = Date()
        let name = "\"\(track.title)\""
        let art = await ArtworkLoader.uiImage(from: track.artworkURL)
        let cover = await NowPlayingArtworkStore.shared.prepare(for: track)
        NSLog("[AMR][preload] %@ art=%@ lockCover=%@ +%dms", name,
              art != nil ? "ok" : "none", cover ? "fetched" : "cached/none",
              Int(Date().timeIntervalSince(t0) * 1000))
        guard !Task.isCancelled, !isTrackMissing(track), avPlayer != nil else { return }
        await warmEnvelope(for: track)
    }

    /// The non-native backdrop's pulse source; skipped when the native backdrop is up.
    private func warmEnvelope(for track: MediaItem) async {
        guard !NativeBackdrop.available else { return }
        let url: URL?
        if case .localFile(let local) = track.source { url = local } else { url = await PreloadStore.fileURLInBackground(for: track.id) }
        guard let url else { return }
        let t0 = Date()
        let env = await AudioEnvelope.load(url: url)
        NSLog("[AMR][preload] \"%@\" envelope %@ +%dms", track.title, env != nil ? "ready" : "failed",
              Int(Date().timeIntervalSince(t0) * 1000))
    }

    // MARK: Disk slots

    private func syncDiskSlots(active: MediaItem, ahead: [MediaItem], behind: [MediaItem]) {
        // Nearest first on both sides. While playing, the active song is already
        // audible so it goes last; while idle (restored) it is the one they tap.
        var ordered: [MediaItem] = []
        for k in 0..<max(ahead.count, behind.count) {
            if k < ahead.count { ordered.append(ahead[k]) }
            if k < behind.count { ordered.append(behind[k]) }
        }
        ordered = isPlaying ? ordered + [active] : [active] + ordered
        // Off: no disk preload at all, and anything already cached goes.
        if ModSettings.shared.preloadWindow == 0 { ordered = []; keptThisSession = [] }
        cacheWanted = ordered.filter(isCacheable)
        // Downloads target the window; everything the window has covered this
        // session is kept until the next launch (or the cap pushes it out).
        // A song that now has a permanent download doesn't need the cache copy.
        let keepIDs = Set(cacheWanted.map(\.id)).union(keptThisSession)
            .filter { OfflineDownloadManager.localURL(forRemoteID: $0) == nil }
        // A download for a song that left the window is wasted bandwidth.
        let wanted = Set(cacheWanted.map(\.id))
        for (id, task) in cacheTasks where !wanted.contains(id) {
            task.cancel()
            cacheTasks[id] = nil
            cacheTokens[id] = nil
        }
        let inUse = filesInUse()
        Task { [weak self] in
            let removed = await Work.background(.utility) {
                PreloadStore.prune(keeping: keepIDs, protecting: inUse)
            }
            if removed > 0 { NSLog("[AMR][preload] evicted %d cached file(s) not in this session's window", removed) }
            self?.pumpCache()
        }
    }

    /// Cached files the player may still have open (never delete those).
    private func filesInUse() -> Set<String> {
        var paths = Set<String>()
        for item in [currentPlayerItem, overlap?.incomingItem] {
            if let url = (item?.asset as? AVURLAsset)?.url, url.isFileURL { paths.insert(url.path) }
        }
        return paths
    }

    /// Up to `cacheConcurrency` songs download at once, nearest first. Re-run
    /// whenever one finishes or the window changes, so a slide keeps downloads
    /// that are still wanted.
    private func pumpCache() {
        if ModSettings.shared.preloadWifiOnly, NetworkPath.isExpensive { return }
        let ids = cacheWanted.map(\.id)
        Task { [weak self] in
            let have = await PreloadStore.idsWithFiles(among: ids)
            self?.startCacheDownloads(checked: Set(ids), have: have)
        }
    }

    private func startCacheDownloads(checked: Set<String>, have: Set<String>) {
        if ModSettings.shared.preloadWifiOnly, NetworkPath.isExpensive { return }
        while cacheTasks.count < Self.cacheConcurrency,
              let next = cacheWanted.first(where: {
                  cacheTasks[$0.id] == nil && !cacheSkip.contains($0.id)
                      && checked.contains($0.id) && !have.contains($0.id)
              }) {
            let id = next.id
            let token = UUID()
            cacheTokens[id] = token
            cacheTasks[id] = Task { [weak self] in
                guard let self else { return }
                switch await self.cacheAudio(next) {
                case .done:
                    self.cacheAttempts[id] = nil
                case .skip:
                    self.cacheSkip.insert(id)
                case .retry:
                    // Transient (dropped connection after backgrounding, resolver
                    // not ready yet): a few spaced attempts, then give up until
                    // the next foreground.
                    let n = self.cacheAttempts[id, default: 0] + 1
                    self.cacheAttempts[id] = n
                    if n >= 3 { self.cacheSkip.insert(id) }
                    else { try? await Task.sleep(nanoseconds: UInt64(n) * 2_000_000_000) }
                case .cancelled:
                    break
                }
                // A cancelled-and-restarted download for the same id owns the slot now.
                if self.cacheTokens[id] == token {
                    self.cacheTasks[id] = nil
                    self.cacheTokens[id] = nil
                }
                if !Task.isCancelled { self.pumpCache() }
            }
        }
    }

    private enum CacheOutcome { case done, skip, retry, cancelled }

    private func cacheAudio(_ track: MediaItem) async -> CacheOutcome {
        let name = track.title
        let t0 = Date()
        do {
            let url = try await playbackURL(for: track, bypassPreload: true)
            guard !Task.isCancelled else { return .cancelled }
            if url.isFileURL { return .skip } // already offline
            // A skip before the file lands can still start from this resolved link.
            preloaded[track.id] = Preloaded(url: url, asset: nil, at: Date())
            // googlevideo only serves closed byte ranges (itag 140 = AAC in MP4);
            // everything else is a plain GET.
            let gated = StreamAssetLoader.localURL(for: url) != nil
            let dest = PreloadStore.destination(
                for: track.id, ext: gated ? "m4a" : TrackDownloader.fileExtension(for: url))
            let saved = gated
                ? try await RangedDownload.download(from: url, to: dest)
                : try await TrackDownloader.download(from: url, to: dest)
            // The window may have moved while this was downloading.
            guard cacheWanted.contains(where: { $0.id == track.id }) else {
                PreloadStore.remove(saved)
                return .cancelled
            }
            // A file AVFoundation can't open (wrong extension for the container,
            // an error page) would be a DISK HIT forever: verify, else drop it.
            let asset = AVURLAsset(url: saved)
            let playable = (try? await asset.load(.isPlayable)) ?? false
            let seconds = (try? await asset.load(.duration).seconds) ?? 0
            guard playable, seconds.isFinite, seconds > 0 else {
                NSLog("[AMR][preload] \"%@\" downloaded file is not playable; discarded", name)
                PreloadStore.remove(saved)
                return .skip
            }
            preloaded[track.id] = Preloaded(url: saved, asset: asset, at: Date())
            let bytes = (try? saved.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            NSLog("[AMR][preload] \"%@\" cached to disk (%.1f MB) +%dms", name, Double(bytes) / 1_000_000,
                  Int(Date().timeIntervalSince(t0) * 1000))
            await warmEnvelope(for: track)
            return .done
        } catch {
            if Task.isCancelled || error is CancellationError || (error as? URLError)?.code == .cancelled {
                return .cancelled
            }
            NSLog("[AMR][preload] \"%@\" disk cache failed: %@", name, String(describing: error))
            return .retry
        }
    }

    private func startEngine(for track: MediaItem, url: URL,
                             startAt: TimeInterval = 0) async throws {
        // Whichever track was playing just ended for real (auto-advance, skip,
        // queue jump, replacement queue) — that's a listened track, recorded
        // once the NEW engine actually starts. Consecutive duplicates are
        // collapsed inside the store, so a natural end + auto-advance pair
        // only ever produces one entry.
        let previous = currentTrack
        let prevListened = max(currentTrackListenedSeconds, clock.time)
        pauseEngineOnly()
        if let previous, previous.id != track.id, prevListened >= 3 {
            playHistory.record(previous,
                               secondsListened: prevListened,
                               completed: prevListened >= (previous.duration ?? 180) * 0.5)
        }
        currentTrackListenedSeconds = 0
        currentTrack = track
        amrCoverLog("SKIP currentTrack set")
        revalidateCurrentTrack()
        duration = track.duration ?? 0
        // Seed the resumed position into the clock HERE, not by seeking after
        // `play()` returns: the engine is built at 0, so the UI would show
        // (and briefly hear) 0:00 before the seek landed.
        let start = max(0, startAt)
        clock.time = start
        lastReportedTime = start

        try configureAudioSession()
        let item = makePlayerItem(for: url)
        item.audioTimePitchAlgorithm = pitchFollowsSpeed ? .varispeed : .spectral
        let player = AVPlayer(playerItem: item)
        // FIX(airplay): audio-only route. External playback (allowed by
        // default) makes picking a Mac open QuickTime with an audio
        // placeholder instead of streaming plain AirPlay audio.
        player.allowsExternalPlayback = false
        player.usesExternalPlaybackWhileExternalScreenIsActive = false
        // Start on the first playable audio instead of AVFoundation's ~2s
        // "evaluating buffering rate" wait on every stream (measured).
        player.automaticallyWaitsToMinimizeStalling = false
        avPlayer = player
        currentPlayerItem = item
        overlapExhaustedTrackID = nil
        syncVolumeFromSystem()
        if SystemVolume.isAvailable {
            player.volume = 1 // device output volume handles it
        } else {
            player.volume = volume
        }
        // The finished item travels with the callback: a swapped-away engine
        // reaching its end afterwards is stale and must not advance again.
        avEndObserver = NotificationCenter.default
            .publisher(for: AVPlayerItem.didPlayToEndTimeNotification, object: item)
            .sink { [weak self, item] _ in
                // didPlayToEndTime is posted from AVFoundation's internal queue,
                // not the main thread. The sink closure only *infers* main-actor
                // isolation from its non-Sendable parameter type — Combine makes
                // no delivery-thread promise — so hop to the actor explicitly
                // instead of trusting whichever thread the notification rode in on.
                Task { @MainActor in self?.trackDidFinish(item: item) }
            }
        // Real duration may be more accurate than the tag value.
        Task {
            let seconds = (try? await item.asset.load(.duration).seconds) ?? 0
            if seconds.isFinite, seconds > 0 { self.duration = seconds }
        }
        // A resumed session starts *at* the position it was left at. The
        // seek is issued on the fresh item before `play()` so it is honoured
        // as the item becomes ready, and so it cannot be clamped to 0 by a
        // `duration` that has not loaded yet (the usual `seek(to:)` clamp).
        if start > 0 {
            // A resumed session starts *at* the position it was left at. This
            // awaits the reposition before `play()`, so there is no audible
            // (or visible) window at 0:00. The bare/tolerance `seek` overloads
            // are the async ones in this SDK; the synchronous form is only the
            // completion-handler variant, which this avoids needing.
            _ = await player.seek(to: CMTime(seconds: start, preferredTimescale: 600),
                                  toleranceBefore: CMTime(seconds: 0.5, preferredTimescale: 600),
                                  toleranceAfter: CMTime(seconds: 0.5, preferredTimescale: 600))
        }
        player.playImmediately(atRate: playbackRate)
        isPlaying = true
        updateNowPlayingInfo(rate: playbackRate)
    }

    // MARK: - Transport controls

    func togglePlayPause() {
        // Placeholder state (audio gone): transport is inert everywhere — bar,
        // Now Playing, lock screen. Acting here pruned the queue to empty and
        // took the whole bar down.
        guard !currentTrackMissing else { return }
        guard let player = avPlayer else {
            // No engine: this is a session restored from disk and not yet
            // started. Start it at the restored position — without this the
            // restored bar's play button (and the lock-screen play command)
            // is a silent no-op, and a plain `play()` would restart at 0.
            resumeRestoredTrack()
            return
        }
        if player.timeControlStatus == .playing {
            player.pause()
            // A live overlap freezes as a pair (tick stops progressing it).
            overlap?.incoming.pause()
            isPlaying = false
            updateNowPlayingInfo(rate: 0)
        } else {
            if let track = currentTrack, !AlbumFocus.shared.allows(track) {
                return AlbumFocus.shared.refuse()
            }
            currentPlayerItem?.audioTimePitchAlgorithm = pitchFollowsSpeed ? .varispeed : .spectral
            player.playImmediately(atRate: playbackRate)
            overlap?.incoming.playImmediately(atRate: playbackRate)
            isPlaying = true
            updateNowPlayingInfo(rate: playbackRate)
        }
    }

    func pause() {
        guard isPlaying, let player = avPlayer else { return }
        if player.timeControlStatus == .playing {
            player.pause()
        }
        overlap?.incoming.pause()
        isPlaying = false
        updateNowPlayingInfo(rate: 0)
        // Persist on pause: this is the most common way a session ends, and
        // it is also the last chance to record the position the user chose.
        persistSession()
    }

    /// Seek to an exact time. Scrub UI passes whole-second values (the bar's
    /// 1-second snap); actual playback still accepts subsecond precision. The
    /// published time jumps to the target immediately so the bar lands on it,
    /// and `tick()` holds it there until the player catches up (see
    /// `pendingSeekTarget`).
    func seek(to time: TimeInterval) {
        guard let player = avPlayer else {
            // No engine yet (a restored session): there is nothing to seek,
            // but the scrubber must not be dead before the first play. Move
            // the restored position so the next play resumes from there.
            let ceiling = duration > 0 ? duration : time
            clock.time = max(0, min(time, ceiling))
            persistSession()
            return
        }
        // Seeking during an overlap abandons it (the seek target belongs to
        // the outgoing track's timeline) — the outgoing engine is restored
        // to full and continues alone.
        cancelOverlap()
        let clamped = max(0, min(time, duration))
        player.seek(to: CMTime(seconds: clamped, preferredTimescale: 600))
        clock.time = clamped
        pendingSeekTarget = clamped
        seekIssuedAt = Date()
        updateNowPlayingInfo(rate: player.rate)
    }

    /// Real volume: drives the system output slider when available, else the
    /// AVPlayer's own 0...1 attenuation.
    func setVolume(_ newValue: Float) {
        let value = min(max(newValue, 0), 1)
        lastUserVolumeAt = Date()
        volume = value
        if SystemVolume.isAvailable {
            avPlayer?.volume = 1
            SystemVolume.set(value)
        } else {
            avPlayer?.volume = value
        }
    }

    /// Adopt the device's CURRENT output volume so the Now Playing volume bar
    /// opens where the volume actually is — never assumes 100%.
    private func syncVolumeFromSystem(reported: Float? = nil) {
        guard SystemVolume.isAvailable else { return }
        let current = reported ?? SystemVolume.current
        // Not while the user is dragging: the slider lags their finger and
        // would pull the bar back. Elsewhere (hardware buttons, Control
        // Center) the bar glides to the new level instead of jumping.
        guard current >= 0, abs(current - volume) > 0.005,
              Date().timeIntervalSince(lastUserVolumeAt) > 0.5 else { return }
        NSLog("[AMR][volume] bar %.3f -> device %.3f", volume, current)
        withAnimation(.easeOut(duration: 0.3)) { volume = current }
    }
    private var lastUserVolumeAt = Date.distantPast

    private var volumeWatch: NSKeyValueObservation?
    private func startVolumeWatch() {
        guard volumeWatch == nil else { return }
        volumeWatch = AVAudioSession.sharedInstance().observe(\.outputVolume, options: [.new]) { [weak self] _, change in
            Task { @MainActor [weak self] in self?.syncVolumeFromSystem(reported: change.newValue) }
        }
    }
    private func stopVolumeWatch() {
        volumeWatch = nil
    }

    func skipToNext() {
        guard !currentTrackMissing else { return } // see togglePlayPause
        scrobbles.playbackEnded(completed: false)
        guard !queue.isEmpty else { return }
        // Manual skip on the LAST track of a repeat-off queue (no shuffle, or
        // a one-track queue): Apple Music restarts that same song from the
        // top and pauses — it doesn't park at the very end of the file.
        let isLast = repeatMode == .off && (queue.count == 1
            || (!isShuffled && queuePosition >= queue.count - 1))
        if isLast {
            seek(to: 0)
            pause()
            return
        }
        advance()
    }

    /// Apple Music behavior: if the current track has played less than
    /// ~2 seconds, the previous button restarts it from 0 instead of
    /// skipping to the previous track in the queue.
    func skipToPrevious() {
        guard !currentTrackMissing else { return } // see togglePlayPause
        guard !queue.isEmpty else { return }
        // Apple behavior: well into the song (>3s), back restarts it;
        // near the start it goes to the previous track.
        if currentTime > 3.0 && queuePosition < queue.count {
            seek(to: 0)
            scrobbles.playbackEnded(completed: false)
            return
        }
        scrobbles.playbackEnded(completed: false)
        let oldPosition = queuePosition
        // Wrap only with repeat-all (matches previewPrevious): on track 1
        // with repeat off, Previous restarts the track — never jumps to
        // the tail of the queue.
        let target: Int
        if queuePosition > 0 {
            target = queuePosition - 1
        } else if repeatMode == .all, !queue.isEmpty {
            target = queue.count - 1
        } else {
            target = 0
        }
        playQueueEntry(at: target, rollbackTo: oldPosition)
    }

    /// Jump to an entry of the play queue (popup-bar paging, queue pickers).
    func playAtQueueIndex(_ index: Int) {
        guard queue.indices.contains(index) else {
            Self.log.error("Queue jump to \(index) ignored: queue holds \(self.queue.count) entries")
            return
        }
        scrobbles.playbackEnded(completed: false)
        playQueueEntry(at: index, rollbackTo: queuePosition)
    }

    private static let log = Logger(subsystem: "backroom", category: "Playback")

    private func playQueueEntry(at index: Int, rollbackTo oldPosition: Int) {
        let item = queue[index]
        queuePosition = index
        Task {
            do {
                try await play(item)
            } catch {
                Self.log.error("Queue entry \(index) \"\(item.title, privacy: .public)\" failed to play: \(String(describing: error), privacy: .public)")
                if queuePosition == index {
                    queuePosition = oldPosition
                }
            }
        }
    }

    /// "Play Next": insert item(s) directly after the playing track. With no
    /// queue loaded it just starts playing the item. Shuffle order is a
    /// pre-picked sequence, so an insertion lands in the LINEAR queue — under
    /// shuffle the item may not be the immediate next pick until the order is
    /// rebuilt (acceptable: Apple's own shuffle treats Play Next loosely).
    func playNext(_ items: [MediaItem]) {
        let items = AlbumFocus.shared.allowed(AlbumFactsStore.resolved(items))
        guard !items.isEmpty else { return AlbumFocus.shared.refuse() }
        guard currentTrack != nil, !queue.isEmpty else {
            Task { try? await play(items[0], queue: items) }
            return
        }
        let at = min(queuePosition + 1, queue.count)
        queue.insert(contentsOf: items, at: at)
        schedulePreload()
    }

    /// "Play After": append item(s) to the END of the queue — Apple's Play
    /// After adds the album behind everything already queued, unlike Play
    /// Next's insert directly after the playing track. With nothing playing
    /// it just starts.
    func playAfter(_ items: [MediaItem]) {
        let items = AlbumFocus.shared.allowed(AlbumFactsStore.resolved(items))
        guard !items.isEmpty else { return AlbumFocus.shared.refuse() }
        guard currentTrack != nil, !queue.isEmpty else {
            Task { try? await play(items[0], queue: items) }
            return
        }
        queue.append(contentsOf: items)
        cancelOverlap()
        shuffleNext = nil
        ensureShuffleNext()
        persistSession()
    }

    /// Reorder the upcoming portion of the queue (`upNext`, indices > `queuePosition`).
    /// `fromOffsets` and `toOffset` are 0-based relative to `upNext`.
    func moveUpNext(fromOffsets: IndexSet, toOffset: Int) {
        let nextStart = queuePosition + 1
        guard queue.indices.contains(nextStart) else { return }
        var upcoming = Array(queue[nextStart...])
        upcoming.move(fromOffsets: fromOffsets, toOffset: toOffset)
        queue.replaceSubrange(nextStart..<queue.count, with: upcoming)
        cancelOverlap()
        shuffleNext = nil
        ensureShuffleNext()
        persistSession()
    }

    /// Swap two entries in `upNext` by their 0-based `upNext` indices.
    func swapUpNext(from sourceIndex: Int, to destIndex: Int) {
        let nextStart = queuePosition + 1
        let a = nextStart + sourceIndex
        let b = nextStart + destIndex
        guard a != b, queue.indices.contains(a), queue.indices.contains(b) else { return }
        let item = queue.remove(at: a)
        queue.insert(item, at: b)
        cancelOverlap()
        shuffleNext = nil
        ensureShuffleNext()
        persistSession()
    }

    /// Move one entry inside `upNext` (0-based `upNext` indices) — a true
    /// remove+insert, so repeated drag steps compose into the order the
    /// finger describes instead of ping-ponging like chained swaps.
    func moveUpNext(from sourceIndex: Int, to destIndex: Int) {
        let nextStart = queuePosition + 1
        let a = nextStart + sourceIndex
        let b = nextStart + destIndex
        guard a != b, queue.indices.contains(a), queue.indices.contains(b) else { return }
        let item = queue.remove(at: a)
        queue.insert(item, at: b)
        cancelOverlap()
        shuffleNext = nil
        ensureShuffleNext()
        persistSession()
    }

    /// Remove a single item from `upNext` (0-based relative to `upNext`).
    func removeFromUpNext(at upNextOffset: Int) {
        let idx = queuePosition + 1 + upNextOffset
        guard queue.indices.contains(idx) else { return }
        queue.remove(at: idx)
        cancelOverlap()
        shuffleNext = nil
        ensureShuffleNext()
        persistSession()
    }

    // MARK: - Playback Speed, Pitch & Sleep Timer

    func setPlaybackRate(_ newRate: Float) {
        let clamped = min(max((newRate * 20).rounded() / 20, 0.5), 2.0)
        playbackRate = clamped
        currentPlayerItem?.audioTimePitchAlgorithm = pitchFollowsSpeed ? .varispeed : .spectral
        if isPlaying {
            avPlayer?.rate = clamped
            overlap?.incoming.rate = clamped
        }
        updateNowPlayingInfo(rate: isPlaying ? clamped : 0)
    }

    func setPitchFollowsSpeed(_ follows: Bool) {
        pitchFollowsSpeed = follows
        let algo: AVAudioTimePitchAlgorithm = follows ? .varispeed : .spectral
        currentPlayerItem?.audioTimePitchAlgorithm = algo
        overlap?.incomingItem.audioTimePitchAlgorithm = algo
    }

    func setSleepTimer(minutes: Int?) {
        if let minutes, minutes > 0 {
            let target = Date().addingTimeInterval(TimeInterval(minutes * 60))
            sleepTimerMode = .untilDate(target)
            sleepTimerRemainingSeconds = TimeInterval(minutes * 60)
        } else {
            sleepTimerMode = .off
            sleepTimerRemainingSeconds = nil
            // Restore normal player volume if we were mid-fade
            if overlap == nil {
                avPlayer?.volume = SystemVolume.isAvailable ? 1 : volume
            }
        }
    }

    func setSleepTimerEndOfTrack() {
        sleepTimerMode = .endOfCurrentTrack
        sleepTimerRemainingSeconds = max(0, duration - currentTime)
        cancelOverlap()
    }

    /// "Play Last": append item(s) at the END of the queue. With no queue
    /// loaded it just starts playing the item (same fallback as Play Next).
    /// Under shuffle the LINEAR queue is what gets appended — the tail plays
    /// through the shuffled order like the rest (Apple's Play Last is likewise
    /// loose under shuffle).
    func playLast(_ items: [MediaItem]) {
        let items = AlbumFocus.shared.allowed(items)
        guard !items.isEmpty else { return AlbumFocus.shared.refuse() }
        guard currentTrack != nil, !queue.isEmpty else {
            Task { try? await play(items[0], queue: items) }
            return
        }
        queue.append(contentsOf: items)
        schedulePreload()
    }

    // MARK: - Queue / shuffle / repeat

    /// Fill the shuffled peek (the actual next under shuffle) when empty or
    /// stale. Previews, the crossfade starter, and advance() all read the
    /// same peek, so the card, the handoff, and the track always agree —
    /// nothing is ever drawn twice from a fresh random.
    private func ensureShuffleNext() {
        defer { schedulePreload() }
        if !isShuffled { shuffleNext = nil; return }
        if validatedShuffleNext() != nil { return }
        shuffleNext = nil
        guard queue.count > 1 else { return }
        var candidates = Set(queue.indices)
        candidates.remove(queuePosition)
        shuffleNext = candidates.randomElement()
    }

    private func validatedShuffleNext() -> Int? {
        guard let s = shuffleNext, queue.indices.contains(s), s != queuePosition else { return nil }
        return s
    }

    /// The index advance() would move to, without moving. Previews, pills,
    /// and the crossfade starter share it so nothing ever disagrees. Nil =
    /// repeat-one (replays), end of queue with repeat off, or empty queue.
    func upcomingIndex() -> Int? {
        guard !queue.isEmpty else { return nil }
        if repeatMode == .one { return nil }
        if isShuffled { return validatedShuffleNext() }
        let candidate = queuePosition + 1
        if candidate < queue.count { return candidate }
        return repeatMode == .all ? 0 : nil
    }

    /// Preview item for the swipe/skip UI (nil = no card). Under repeat-one
    /// there is no card (next replays the current track).
    func previewNext() -> MediaItem? {
        guard let idx = upcomingIndex(), queue.indices.contains(idx) else { return nil }
        return queue[idx]
    }

    /// Preview item for the previous direction (linear, matching
    /// skipToPrevious; wraps to the tail under repeat-all).
    func previewPrevious() -> MediaItem? {
        guard !queue.isEmpty else { return nil }
        if queuePosition > 0 { return queue[queuePosition - 1] }
        return repeatMode == .all ? queue.last : nil
    }

    /// Whether the next direction can engage (arms the swipe, enables the
    /// button). True under repeat-one (it replays) even with no card.
    func canSkipNext() -> Bool {
        guard !queue.isEmpty else { return false }
        if repeatMode == .one { return true }
        return upcomingIndex() != nil
    }

    /// Previous always engages on a non-empty queue (restarts under 2s,
    /// wraps under repeat-all — same rules as skipToPrevious).
    func canSkipPrevious() -> Bool {
        !queue.isEmpty
    }

    func setQueue(_ tracks: [MediaItem], position: Int) {
        let keptID = tracks.indices.contains(position) ? tracks[position].id : nil
        let tracks = AlbumFocus.shared.allowed(tracks)
        let position = keptID.flatMap { id in tracks.firstIndex { $0.id == id } } ?? position
        queue = tracks
        queuePosition = min(max(position, 0), max(tracks.count - 1, 0))
        shuffleNext = nil
        ensureShuffleNext()
    }

    func toggleRepeat() {
        switch repeatMode {
        case .off: repeatMode = .all
        case .all: repeatMode = .one
        case .one: repeatMode = .off
        }
        schedulePreload()
    }

    /// Shuffle is a STABLE order, built once here — never rebuilt per play.
    /// Turning on shuffles the queue around the current track and pre-picks
    /// the next; turning off keeps the order and drops the peek.
    func toggleShuffle() {
        isShuffled.toggle()
        if isShuffled, let track = currentTrack {
            queue.shuffle()
            queuePosition = queue.firstIndex(where: { $0.id == track.id }) ?? 0
        }
        shuffleNext = nil
        ensureShuffleNext()
    }

    /// Binding-compatible play/pause setter for the Now Playing screen.
    func setPlaying(_ playing: Bool) {
        if playing != isPlaying { togglePlayPause() }
    }

    func toggleCrossfade() {
        isCrossfadeEnabled.toggle()
        FileDefaults.shared.set(isCrossfadeEnabled, forKey: "AMRCrossfadeEnabled")
    }

    /// Discrete repeat targets for the queue's two repeat pills (repeat-all
    /// and repeat-one are separate buttons, not a single cycler).
    func setRepeatMode(_ mode: RepeatMode) {
        repeatMode = mode
        schedulePreload()
    }

    private func trackDidFinish(item: AVPlayerItem? = nil) {
        // Overlap in flight: the OUTGOING end completes the handoff. An end
        // from the incoming item means that track is shorter than the
        // overlap window — it already finished, so land on it and advance
        // past it instead of handing a dead player to the slot (which
        // stalled the queue: the new end observer never fires again).
        if let st = overlap {
            if let item, item === st.incomingItem {
                completeOverlap()
                scrobbles.playbackEnded(completed: true)
                advance()
                return
            }
            completeOverlap()
            return
        }
        // Stale end: the engine already swapped (skipped near the boundary)
        // and the abandoned item is reaching its end afterwards — ignoring it
        // instead of advancing a second time (the old "+2 songs" jump).
        if let item, let current = currentPlayerItem, item !== current { return }
        if resolvingPlayGeneration != nil {
            Self.log.info("Track end held: a new song is still loading")
            endHeldDuringResolve = currentPlayerItem
            return
        }
        if let track = currentTrack {
            playHistory.record(track,
                               secondsListened: max(currentTrackListenedSeconds, duration),
                               completed: true)
        }
        currentTrackListenedSeconds = 0
        scrobbles.playbackEnded(completed: true)
        if sleepTimerMode == .endOfCurrentTrack {
            sleepTimerMode = .off
            sleepTimerRemainingSeconds = nil
            pause()
            return
        }
        advance()
    }

    /// Move to the next queue entry honoring repeat/shuffle. Ends playback at
    /// the tail when repeat is `.off`.
    private func advance() {
        guard !queue.isEmpty else { return }
        // Drop rows whose file died before picking: a corpse at or before
        // the position would otherwise block the skip (play throws, the
        // position rolls back, the user is stuck watching dead rows).
        let pruned = Self.pruningMissingFiles(queue)
        if pruned.count != queue.count {
            let currentID = currentTrack?.id
            queue = pruned
            if let id = currentID, let i = queue.firstIndex(where: { $0.id == id }) {
                queuePosition = i
            } else {
                queuePosition = min(queuePosition, max(queue.count - 1, 0))
            }
            guard !queue.isEmpty else { currentTrack = nil; currentTrackMissing = false; pause(); return }
        }
        let count = queue.count
        let nextIndex: Int?
        if repeatMode == .one, let track = currentTrack {
            Task { try? await play(track) }
            return
        }
        if isShuffled {
            // Consume the shared peek (previews/crossfade read the same one)
            // so the handoff, the card, and the track always agree; fall back
            // to a fresh draw only when nothing was pre-picked.
            if let peeked = validatedShuffleNext() {
                nextIndex = peeked
            } else {
                var candidates = Set(0..<count)
                candidates.remove(queuePosition)
                nextIndex = candidates.randomElement() ?? 0
            }
            shuffleNext = nil
        } else {
            let candidate = queuePosition + 1
            if candidate < count {
                nextIndex = candidate
            } else if repeatMode == .all {
                nextIndex = 0
            } else {
                nextIndex = nil
            }
        }

        guard let nextIndex else {
            // End of queue with repeat off: land at end of the last track.
            pause()
            clock.time = duration
            return
        }
        playQueueEntry(at: nextIndex, rollbackTo: queuePosition)
    }

    // MARK: - Tick (progress, lock-screen, scrobbling)

    /// 0.2s cadence — smooth enough for the scrub bar to feel continuous.
    private func startTicker() {
        tickTimer?.invalidate()
        tickTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    private var timingTapAt: CFAbsoluteTime?

    private func tick() {
        guard currentTrack != nil else { return }
        guard let player = avPlayer else { return }
        // Buffering / seeking briefly reports `.waitingToPlayAtSpecifiedRate`
        // right after a track change — treat it as PLAYING so the UI (art
        // zoom, bar glyph) doesn't flicker to paused then back on every skip.
        // Guarded: a @Published setter fires objectWillChange even for an
        // equal assignment, and an unguarded write here re-evaluated every
        // observing view 5x a second for no change at all.
        let playing: Bool
        switch player.timeControlStatus {
        case .playing, .waitingToPlayAtSpecifiedRate:
            playing = true
        case .paused:
            playing = false
        @unknown default:
            playing = player.timeControlStatus == .playing
        }
        if playing != isPlaying { isPlaying = playing }
        // Tap -> audible, logged once per play (timing the search-result delay).
        if let tapAt = timingTapAt, player.timeControlStatus != .playing {
            amrTimingLog("tick \(Int((CFAbsoluteTimeGetCurrent() - tapAt) * 1000))ms waiting: \(player.reasonForWaitingToPlay?.rawValue ?? "paused")")
        }
        if let tapAt = timingTapAt, player.timeControlStatus == .playing {
            timingTapAt = nil
            amrTimingLog("audible at \(Int((CFAbsoluteTimeGetCurrent() - tapAt) * 1000))ms")
        }

        // Reflect hardware volume-button changes into the Now Playing bar
        // while something is loaded (value-guarded so equal assignments don't
        // spam publishes every 0.2s).
        syncVolumeFromSystem()

        // Muted-output guard: after 15s of zero device volume while playing,
        // pause — otherwise silent playback keeps counting toward a Last.fm
        // scrobble for something nobody actually listened to.
        if isPlaying {
            if volume <= 0.001 {
                silentElapsed += 0.2
                if silentElapsed >= 15 {
                    silentElapsed = 0
                    pause()
                }
            } else {
                silentElapsed = 0
            }
        } else {
            silentElapsed = 0
        }

        // While a scrub seek is still landing, hold the published time at the
        // target: the player's position lags it for a few frames, and reading
        // the real time early would snap the bar backward off the grid line.
        if let target = pendingSeekTarget {
            let real = player.currentTime().seconds
            let stalled = Date().timeIntervalSince(seekIssuedAt ?? .distantPast) > 1.0
            if real >= target - 0.2 || stalled {
                pendingSeekTarget = nil
                seekIssuedAt = nil
            } else {
                return // keep showing the target until the player arrives
            }
        }

        clock.time = player.currentTime().seconds
        // Per-tick push: the animated-artwork key the system "occasionally
        // drops" needs this fast heartbeat to stay alive on the lock screen.
        // (Elapsed-time accuracy alone would need ~5s, not 0.2s.)
        if isPlaying {
            updateNowPlayingInfo(rate: player.rate)
        }

        // Feed continuous (playing) seconds to the scrobble tracker. Seeking
        // backwards produces a negative delta and is ignored.
        if isPlaying {
            let delta = currentTime - lastReportedTime
            if delta >= 0, delta < 20 {
                scrobbles.playbackProgress(secondsPlayed: delta)
                currentTrackListenedSeconds += delta
            }
        }
        lastReportedTime = currentTime

        // Sleep timer countdown + smooth 5-second volume fade-out.
        switch sleepTimerMode {
        case .off:
            break
        case .endOfCurrentTrack:
            sleepTimerRemainingSeconds = max(0, duration - currentTime)
        case .untilDate(let target):
            let rem = target.timeIntervalSinceNow
            sleepTimerRemainingSeconds = max(0, rem)
            if rem <= 0 {
                sleepTimerMode = .off
                sleepTimerRemainingSeconds = nil
                pause()
                avPlayer?.volume = SystemVolume.isAvailable ? 1 : volume
            } else if rem <= 5.0, overlap == nil {
                let base: Float = SystemVolume.isAvailable ? 1 : volume
                avPlayer?.volume = base * Float(rem / 5.0)
            }
        }

        // Session save, throttled: a 0.2s tick writing UserDefaults every
        // Throttled + fingerprinted: a 0.2s tick writing UserDefaults every
        // fire is 5 encodes a second for no benefit, and even every 5s the
        // full-queue JSON encode on the main actor hitched with big queues.
        // Unchanged queues re-save on a 60s heartbeat; anything real (track
        // change, reorder, pause) changes the fingerprint and saves at once.
        // Pause/track-start paths call persistSession() directly, so a kill
        // while paused still restores exactly.
        if isPlaying {
            let fingerprint = "\(queue.count):\(queue.first?.id ?? "-"):\(queue.last?.id ?? "-"):\(queuePosition):\(currentTrack?.id ?? "-")"
            let now = Date()
            if fingerprint != lastSessionFingerprint || now.timeIntervalSince(lastSessionSaveAt) >= 60 {
                lastSessionSaveAt = now
                lastSessionFingerprint = fingerprint
                persistSession()
            }
        }

        // Crossfade overlap driver: begins the 5s handoff in the outgoing
        // track's last seconds and ramps a live one. Frozen while paused or
        // landing a seek (progress advances only when playing).
        if isCrossfadeEnabled {
            crossfadeTick()
        }
    }

    // MARK: - Audio session

    private func configureAudioSession() throws {
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playback, mode: .default)
        try audioSession.setActive(true)
    }

    private func pauseEngineOnly() {
        pause()
        avEndObserver?.cancel()
        avEndObserver = nil
    }

    // MARK: - Lock screen / remote commands

    /// Rebuild + republish now-playing info right now (used after animated
    /// artwork finishes preparing).
    /// The animated artwork object the last push actually wrote, and when.
    /// The animated key is touched ONLY on change (plus a slow heartbeat): every
    /// Change-only lock-screen diary: the provider and both slots report on
    /// every push, so only a CHANGE is logged — one line per state, not one
    /// per tick.
    private var lastCoNote = ""
    private func noteLockScreen(_ msg: String) {
        guard msg != lastCoNote else { return }
        lastCoNote = msg
        ArtworkDiary.note(msg)
    }

    func republishNowPlaying() {
        guard currentTrack != nil else { return }
        // Artwork just landed: the push key (track/second/rate) hasn't
        // changed, so arm the push explicitly or the throttle skips it.
        lastNPushSecond = -1
        updateNowPlayingInfo(rate: avPlayer?.rate ?? 0)
    }

    /// Last lock-screen push key: the 5Hz tick calls updateNowPlayingInfo,
    /// but the elapsed-time readout only needs 1Hz and the artwork lookups
    /// are wasted when nothing changed. Explicit pushes (republishNowPlaying
    /// after artwork lands) always run — they change the key's artwork arm.
    private var lastNPushSecond = -1
    private var lastNPushTrackID: String?
    private var lastNPushRate: Float = -1

    private func updateNowPlayingInfo(rate: Float) {
        guard let track = currentTrack else { return }
        let second = Int(currentTime)
        if track.id == lastNPushTrackID, second == lastNPushSecond, rate == lastNPushRate { return }
        lastNPushSecond = second
        lastNPushTrackID = track.id
        lastNPushRate = rate
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: track.artistName,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: rate,
        ]
        if let album = track.albumTitle { info[MPMediaItemPropertyAlbumTitle] = album }
        // Lock-screen / Dynamic Island art. NO static lyric art here: the
        // words live only in the animated video, never baked over a still
        // cover. This slot is a frame of that video when there is one — the
        // same picture the animation plays — otherwise the regular cover.
        // Streaming rows carry remote cover URLs while only local library
        // files have file:// URLs, so the store fetches and caches remote
        // covers instead of skipping them. The lookup is synchronous and
        // never blocks on the network.
        let syncedLyrics = LyricLockScreenService.shared.syncedLyrics(for: track)
        let still = LyricVideoStore.shared.stillArtwork(for: track,
                                                        at: currentTime,
                                                        lyrics: syncedLyrics)
        if let still {
            info[MPMediaItemPropertyArtwork] = still
        } else if let artwork = NowPlayingArtworkStore.shared.artwork(for: track) {
            info[MPMediaItemPropertyArtwork] = artwork
        }
        noteLockScreen("static \(still != nil ? "still" : "store") \(track.id)")
        // iOS 26 animated artwork: the key is written on EVERY push with the
        // same memoized object per id — omitting it is what made the video
        // flash and vanish, because setting nowPlayingInfo WITHOUT the key
        // drops the artwork instead of keeping it. (The old resets came from
        // building a FRESH object per push; re-writing the same instance is
        // a no-op to the system. The provider still runs each push so the
        // drift anchor stays fresh.)
        if let provider = animatedArtworkProvider,
           let animated = provider(track),
           let key = Self.preferredAnimatedArtworkKey {
            info[key] = animated
            noteLockScreen("animated yes \(track.id)")
        } else {
            noteLockScreen("animated nil \(track.id)")
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    /// The iOS 26 now-playing key that takes animated artwork. Discovered at
    /// runtime (`supportedAnimatedArtworkKeys`) — 3:4 preferred, 1:1 fallback.
    static let animated3x4Key = "MPNowPlayingInfoProperty3x4AnimatedArtwork"
    static let animated1x1Key = "MPNowPlayingInfoProperty1x1AnimatedArtwork"

    static var preferredAnimatedArtworkKey: String? {
        // (The gray QuickTime window on AirPlay was NOT this — it was the
        // players' default external playback, now disabled. The loop stays.)
        let center = MPNowPlayingInfoCenter.self
        let selector = Selector(("supportedAnimatedArtworkKeys"))
        guard center.responds(to: selector) else { return nil }
        guard let raw = center.perform(selector) else { return nil }
        guard let keys = raw.takeUnretainedValue() as? [String] else { return nil }
        if keys.contains(animated3x4Key) { return animated3x4Key }
        if keys.contains(animated1x1Key) { return animated1x1Key }
        return keys.first
    }

    private func wireRemoteCommandsIfNeeded() {
        guard !remoteCommandsWired else { return }
        remoteCommandsWired = true
        let center = MPRemoteCommandCenter.shared()

        // MPRemoteCommand handlers are invoked on the main thread, so
        // assumeIsolated is safe here.
        center.playCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            MainActor.assumeIsolated { self.togglePlayPause() }
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            MainActor.assumeIsolated { self.pause() }
            return .success
        }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            MainActor.assumeIsolated { self.togglePlayPause() }
            return .success
        }
        center.nextTrackCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            MainActor.assumeIsolated { self.skipToNext() }
            return .success
        }
        center.previousTrackCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            MainActor.assumeIsolated { self.skipToPrevious() }
            return .success
        }
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let self,
                  let event = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }
            MainActor.assumeIsolated { self.seek(to: event.positionTime) }
            return .success
        }
    }
}
