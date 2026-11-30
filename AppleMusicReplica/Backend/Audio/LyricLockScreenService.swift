import Combine
import Foundation

@MainActor
final class LyricLockScreenService {
    static let shared = LyricLockScreenService()

    private var trackID: String?
    private var lyrics: Lyrics?
    private var activeIndex: Int?
    private var loadTask: Task<Void, Never>?
    private var clockCancellable: AnyCancellable?
    private var noSyncedLyricsIDs: Set<String> = []
    private var trackedItem: MediaItem?
    private var lastTime: TimeInterval = 0
    private var switchCancellable: AnyCancellable?

    private init() {}

    func follow(_ player: PlaybackCoordinator) {
        switchCancellable = ModSettings.shared.$lockScreenLyrics
            .dropFirst()
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self, weak player] on in
                guard let self, let player else { return }
                if on, let track = player.currentTrack {
                    self.startMonitoring(player: player, track: track)
                } else if !on {
                    self.stopMonitoring()
                }
                player.republishNowPlaying()
            }
    }

    func startMonitoring(player: PlaybackCoordinator, track: MediaItem) {
        guard ModSettings.shared.lockScreenLyrics else {
            stopMonitoring()
            return
        }
        guard track.id != trackID else { return }
        stopMonitoring()
        trackID = track.id
        trackedItem = track
        lastTime = 0
        loadTask = Task { [weak self] in
            let resolved = await LyricsService.lyrics(for: track)
            guard self?.trackID == track.id else { return }
            let synced = await LyricsService.syncedLyrics(for: track, first: resolved)
            guard let self, self.trackID == track.id else { return }
            self.lyrics = synced
            if synced == nil {
                if self.noSyncedLyricsIDs.count > 256 { self.noSyncedLyricsIDs.removeAll() }
                self.noSyncedLyricsIDs.insert(track.id)
            } else {
                self.noSyncedLyricsIDs.remove(track.id)
            }
            if let synced {
                let duration = track.duration ?? player.duration
                LyricVideoStore.shared.renderUnlessReady(track: track,
                                                         lyrics: synced,
                                                         duration: duration,
                                                         motion: nil)
                if let motion = AnimatedArtworkService.shared.motionAssetURL(for: track) {
                    LyricVideoStore.shared.renderUnlessReady(track: track,
                                                             lyrics: synced,
                                                             duration: duration,
                                                             motion: motion)
                }
            }
            self.clockCancellable = player.clock.$time
                .removeDuplicates { abs($0 - $1) < 0.15 }
                .sink { [weak self] time in self?.update(at: time) }
        }
    }

    private var lastProviderNote = ""
    func noteProvider(_ msg: String) {
        guard msg != lastProviderNote else { return }
        lastProviderNote = msg
        ArtworkDiary.note("anim provider: " + msg)
    }

    func isLyricsIntended(for track: MediaItem) -> Bool {
        ModSettings.shared.lockScreenLyrics && track.id == trackID && !noSyncedLyricsIDs.contains(track.id)
    }

    private func stopMonitoring() {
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

    func syncedLyrics(for track: MediaItem) -> Lyrics? {
        guard track.id == trackID, let lyrics, lyrics.isSynced else { return nil }
        return lyrics
    }

    private func update(at time: TimeInterval) {
        guard let lyrics, lyrics.isSynced else { return }
        let jumpedBack = time < lastTime - 5
        lastTime = time
        if jumpedBack, let item = trackedItem, item.id == trackID,
           let duration = item.duration, duration > 1 {
            LyricVideoStore.shared.renderUnlessReady(track: item,
                                                     lyrics: lyrics,
                                                     duration: duration,
                                                     motion: AnimatedArtworkService.shared.motionAssetURL(for: item))
        }
        let offset = trackID.map { LyricsService.timingOffset(for: $0) } ?? 0
        let newIndex = Self.activeLineIndex(in: lyrics, at: time + offset)
        if newIndex != activeIndex {
            activeIndex = newIndex
            MusicBackend.shared.player.republishNowPlaying()
        }
    }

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
