import AVFoundation
import Combine
import Foundation
import MediaPlayer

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
    @Published private(set) var isPlaying = false
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0
    /// 0...1. Drives the Now Playing volume bar; setting it controls the real
    /// device output volume (falling back to the AVPlayer's own volume when
    /// the system slider is unavailable).
    @Published var volume: Float = 1
    @Published private(set) var repeatMode: RepeatMode = .off
    @Published private(set) var isShuffled = false
    @Published private(set) var queue: [MediaItem] = []
    @Published private(set) var queuePosition = 0

    private let scrobbles: ScrobbleService

    private var avPlayer: AVPlayer?
    private var avEndObserver: AnyCancellable?
    private var tickTimer: Timer?
    private var remoteCommandsWired = false
    private var lastReportedTime: TimeInterval = 0
    /// Non-nil while a scrub seek is still landing: the UI shows the seek
    /// target (never the pre-seek position) until the player actually gets
    /// there, so the bar doesn't yank back after you release.
    private var pendingSeekTarget: TimeInterval?
    private var seekIssuedAt: Date?
    /// How many consecutive seconds the device output has been muted while
    /// playing — past the threshold the player pauses so dead air never
    /// counts toward a scrobble.
    private var silentElapsed: TimeInterval = 0

    init(scrobbles: ScrobbleService) {
        self.scrobbles = scrobbles
    }

    func reset() {
        pause()
        currentTrack = nil
        isPlaying = false
        currentTime = 0
        duration = 0
        avPlayer = nil
        avEndObserver?.cancel()
        tickTimer?.invalidate()
        tickTimer = nil
    }

    // MARK: - Play

    /// Play a local `track`. `queue` replaces the play queue (and `position`
    /// points at `track` inside it) when provided.
    func play(_ track: MediaItem, queue newQueue: [MediaItem]? = nil) async throws {
        guard case .localFile = track.source else {
            throw PlaybackError(reason: "Only local files can be played.")
        }
        if let newQueue {
            queue = newQueue
            queuePosition = newQueue.firstIndex(where: { $0.id == track.id }) ?? 0
        } else if queue.isEmpty {
            queue = [track]
            queuePosition = 0
        }
        try await startEngine(for: track)
        wireRemoteCommandsIfNeeded()
        startTicker()
        scrobbles.playbackStarted(track: track)
    }

    private func startEngine(for track: MediaItem) async throws {
        pauseEngineOnly()
        currentTrack = track
        duration = track.duration ?? 0
        currentTime = 0
        lastReportedTime = 0

        guard case .localFile(let url) = track.source else {
            throw PlaybackError(reason: "Only local files can be played.")
        }
        try configureAudioSession()
        let item = AVPlayerItem(url: url)
        let player = AVPlayer(playerItem: item)
        avPlayer = player
        syncVolumeFromSystem()
        if SystemVolume.isAvailable {
            player.volume = 1 // device output volume handles it
        } else {
            player.volume = volume
        }
        avEndObserver = NotificationCenter.default
            .publisher(for: AVPlayerItem.didPlayToEndTimeNotification, object: item)
            .sink { [weak self] _ in self?.trackDidFinish() }
        // Real duration may be more accurate than the tag value.
        Task {
            let seconds = (try? await item.asset.load(.duration).seconds) ?? 0
            if seconds.isFinite, seconds > 0 { self.duration = seconds }
        }
        player.play()
        isPlaying = true
        updateNowPlayingInfo(rate: 1)
    }

    // MARK: - Transport controls

    func togglePlayPause() {
        guard let player = avPlayer else { return }
        if player.timeControlStatus == .playing {
            player.pause()
            isPlaying = false
            updateNowPlayingInfo(rate: 0)
        } else {
            player.play()
            isPlaying = true
            updateNowPlayingInfo(rate: 1)
        }
    }

    func pause() {
        guard isPlaying, let player = avPlayer else { return }
        if player.timeControlStatus == .playing {
            player.pause()
        }
        isPlaying = false
        updateNowPlayingInfo(rate: 0)
    }

    /// Seek to an exact time. Scrub UI passes whole-second values (the bar's
    /// 1-second snap); actual playback still accepts subsecond precision. The
    /// published time jumps to the target immediately so the bar lands on it,
    /// and `tick()` holds it there until the player catches up (see
    /// `pendingSeekTarget`).
    func seek(to time: TimeInterval) {
        guard let player = avPlayer else { return }
        let clamped = max(0, min(time, duration))
        player.seek(to: CMTime(seconds: clamped, preferredTimescale: 600))
        currentTime = clamped
        pendingSeekTarget = clamped
        seekIssuedAt = Date()
        updateNowPlayingInfo(rate: player.rate)
    }

    /// Real volume: drives the system output slider when available, else the
    /// AVPlayer's own 0...1 attenuation.
    func setVolume(_ newValue: Float) {
        let value = min(max(newValue, 0), 1)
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
    private func syncVolumeFromSystem() {
        guard SystemVolume.isAvailable else { return }
        let current = SystemVolume.current
        if current >= 0, abs(current - volume) > 0.005 {
            volume = current
        }
    }

    func skipToNext() {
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

    func skipToPrevious() {
        guard !queue.isEmpty else { return }
        scrobbles.playbackEnded(completed: false)
        queuePosition = (queuePosition - 1 + queue.count) % queue.count
        Task { try? await play(queue[queuePosition]) }
    }

    /// Jump to an entry of the play queue (popup-bar paging, queue pickers).
    func playAtQueueIndex(_ index: Int) {
        guard queue.indices.contains(index) else { return }
        scrobbles.playbackEnded(completed: false)
        queuePosition = index
        Task { try? await play(queue[index], queue: queue) }
    }

    // MARK: - Queue / shuffle / repeat

    func setQueue(_ tracks: [MediaItem], position: Int) {
        queue = tracks
        queuePosition = min(max(position, 0), max(tracks.count - 1, 0))
    }

    func toggleRepeat() {
        switch repeatMode {
        case .off: repeatMode = .all
        case .all: repeatMode = .one
        case .one: repeatMode = .off
        }
    }

    func toggleShuffle() {
        isShuffled.toggle()
    }

    private func trackDidFinish() {
        scrobbles.playbackEnded(completed: true)
        advance()
    }

    /// Move to the next queue entry honoring repeat/shuffle. Ends playback at
    /// the tail when repeat is `.off`.
    private func advance() {
        guard !queue.isEmpty else { return }
        let count = queue.count
        let nextIndex: Int?
        if repeatMode == .one, let track = currentTrack {
            Task { try? await play(track) }
            return
        }
        if isShuffled {
            var candidates = Set(0..<count)
            candidates.remove(queuePosition)
            nextIndex = candidates.randomElement() ?? 0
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
            currentTime = duration
            return
        }
        queuePosition = nextIndex
        Task { try? await play(queue[nextIndex]) }
    }

    // MARK: - Tick (progress, lock-screen, scrobbling)

    /// 0.2s cadence — smooth enough for the scrub bar to feel continuous.
    private func startTicker() {
        tickTimer?.invalidate()
        tickTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    private func tick() {
        guard let player = avPlayer, currentTrack != nil else { return }
        // Buffering / seeking briefly reports `.waitingToPlayAtSpecifiedRate`
        // right after a track change — treat it as PLAYING so the UI (art
        // zoom, bar glyph) doesn't flicker to paused then back on every skip.
        switch player.timeControlStatus {
        case .playing, .waitingToPlayAtSpecifiedRate:
            isPlaying = true
        case .paused:
            isPlaying = false
        @unknown default:
            isPlaying = player.timeControlStatus == .playing
        }

        // Reflect hardware volume-button changes into the Now Playing bar
        // while something is loaded (value-guarded so equal assignments don't
        // spam publishes every 0.2s).
        if SystemVolume.isAvailable {
            let sysVolume = SystemVolume.current
            if sysVolume >= 0, abs(sysVolume - volume) > 0.005 {
                volume = sysVolume
            }
        }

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

        currentTime = player.currentTime().seconds
        if isPlaying {
            updateNowPlayingInfo(rate: player.rate)
        }

        // Feed continuous (playing) seconds to the scrobble tracker. Seeking
        // backwards produces a negative delta and is ignored.
        if isPlaying {
            let delta = currentTime - lastReportedTime
            if delta >= 0, delta < 20 {
                scrobbles.playbackProgress(secondsPlayed: delta)
            }
        }
        lastReportedTime = currentTime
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

    private func updateNowPlayingInfo(rate: Float) {
        guard let track = currentTrack else { return }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: track.artistName,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: rate,
        ]
        if let album = track.albumTitle { info[MPMediaItemPropertyAlbumTitle] = album }
        if let artworkURL = track.artworkURL,
           let image = UIImage(contentsOfFile: artworkURL.path) {
            info[MPMediaItemPropertyArtwork] = NowPlayingArtwork.artwork(for: image)
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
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
