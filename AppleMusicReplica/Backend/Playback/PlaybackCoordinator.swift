import AVFoundation
import Combine
import Foundation
import MediaPlayer
import MusicKit

/// Owns "what's playing right now" for the whole app.
///
/// Routes each `MediaItem` to the engine it needs:
/// - `.localFile` → `AVPlayer` (we own the audio session, lock-screen info,
///   remote commands and interruption handling);
/// - `.appleMusic` → `ApplicationMusicPlayer` (MusicKit; requires the app's
///   MusicKit capability + an Apple Music subscription; the system owns the
///   lock-screen session for catalog content).
///
/// Playback events feed `ScrobbleService` so Last.fm sees every listen.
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
    /// 0...1. Settable — drives the volume bar in Now Playing. Only the
    /// local AVPlayer engine honours it (MusicKit owns its own volume).
    @Published var volume: Float = 1
    @Published private(set) var repeatMode: RepeatMode = .off
    @Published private(set) var isShuffled = false
    @Published private(set) var queue: [MediaItem] = []
    @Published private(set) var queuePosition = 0

    let session: MusicSession
    private let scrobbles: ScrobbleService

    private var avPlayer: AVPlayer?
    private var avEndObserver: AnyCancellable?
    private var tickTimer: Timer?
    private var remoteCommandsWired = false
    private var lastReportedTime: TimeInterval = 0

    init(session: MusicSession, scrobbles: ScrobbleService) {
        self.session = session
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

    /// Play `track`. `queue` replaces the play queue (and `position` points at
    /// `track` inside it) when provided.
    func play(_ track: MediaItem, queue newQueue: [MediaItem]? = nil) async throws {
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

        switch track.source {
        case .localFile(let url):
            try configureAudioSession()
            let item = AVPlayerItem(url: url)
            let player = AVPlayer(playerItem: item)
            player.volume = volume
            avPlayer = player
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

        case .appleMusic(let catalogID):
            await session.requestAccessIfNeeded()
            guard session.state == .authorized else {
                throw PlaybackError(reason: "Apple Music access was not granted.")
            }
            guard session.canPlayCatalogContent else {
                throw PlaybackError(reason: "An Apple Music subscription is required to play catalog music.")
            }
            let song = try await CatalogService.song(withID: catalogID)
            let player = ApplicationMusicPlayer.shared
            player.queue = [song]
            try await player.play()
            isPlaying = true
            // MusicKit owns the lock-screen session for catalog content.
        }
    }

    // MARK: - Transport controls

    func togglePlayPause() {
        if let track = currentTrack {
            switch track.source {
            case .localFile:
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
            case .appleMusic:
                let player = ApplicationMusicPlayer.shared
                if player.state.playbackStatus == .playing {
                    player.pause()
                    isPlaying = false
                } else {
                    Task { try? await player.play() }
                    isPlaying = true
                }
            }
        }
    }

    func pause() {
        guard isPlaying else { return }
        if let player = avPlayer, player.timeControlStatus == .playing {
            player.pause()
        } else if currentTrack?.source.isAppleMusic == true {
            ApplicationMusicPlayer.shared.pause()
        }
        isPlaying = false
        updateNowPlayingInfo(rate: 0)
    }

    func seek(to time: TimeInterval) {
        guard case .localFile = currentTrack?.source, let player = avPlayer else { return }
        player.seek(to: CMTime(seconds: time, preferredTimescale: 600))
        currentTime = time
        updateNowPlayingInfo(rate: player.rate)
    }

    func setVolume(_ newValue: Float) {
        volume = min(max(newValue, 0), 1)
        avPlayer?.volume = volume
        updateNowPlayingInfo(rate: avPlayer?.rate ?? 1)
    }

    func skipToNext() {
        scrobbles.playbackEnded(completed: false)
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
        guard let track = currentTrack, !queue.isEmpty else { return }

        if repeatMode == .one {
            Task { try? await play(track) }
            return
        }

        let count = queue.count
        let nextIndex: Int?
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

    private func startTicker() {
        tickTimer?.invalidate()
        tickTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    private func tick() {
        guard let track = currentTrack else { return }

        switch track.source {
        case .localFile:
            guard let player = avPlayer else { return }
            isPlaying = player.timeControlStatus == .playing
            currentTime = player.currentTime().seconds
            if isPlaying {
                updateNowPlayingInfo(rate: player.rate)
            }
        case .appleMusic:
            let player = ApplicationMusicPlayer.shared
            isPlaying = player.state.playbackStatus == .playing
            currentTime = player.playbackTime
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

    // MARK: - Audio session + interruptions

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

    // MARK: - Lock screen / remote commands (local playback only)

    private func updateNowPlayingInfo(rate: Float) {
        guard case .localFile = currentTrack?.source, let track = currentTrack else { return }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: track.artistName,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: rate,
        ]
        if let album = track.albumTitle { info[MPMediaItemPropertyAlbumTitle] = album }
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
