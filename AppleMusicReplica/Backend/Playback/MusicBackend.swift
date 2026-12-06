import Foundation
import MediaPlayer

@MainActor
final class MusicBackend {
    static let shared = MusicBackend()

    let scrobbleService: ScrobbleService
    let search = SearchService.shared
    let player: PlaybackCoordinator

    private init() {
        let scrobbles = ScrobbleService()
        scrobbleService = scrobbles
        player = PlaybackCoordinator(scrobbles: scrobbles)
        player.streamResolver = Self.resolveStream
        player.streamGaveUp = { PlaybackResolver.shared.streamFailed($0) }
        player.animatedArtworkProvider = Self.lockScreenArtwork
        player.onPlaybackStarted = Self.playbackStarted
        LibraryMirrors.watch(player)
        LyricLockScreenService.shared.follow(player)
    }

    private static func resolveStream(_ track: MediaItem) async throws -> URL {
        let t0 = CFAbsoluteTimeGetCurrent()
        return try await PlaybackResolver.shared.stream(track) { playable in
            let t1 = CFAbsoluteTimeGetCurrent()
            amrTimingLog("match \(Int((t1 - t0) * 1000))ms")
            defer { amrTimingLog("stream link \(Int((CFAbsoluteTimeGetCurrent() - t1) * 1000))ms") }
            return try await ModuleRegistry.shared.resolvePlaybackURL(for: playable)
        }
    }

    private static func lockScreenArtwork(_ player: PlaybackCoordinator,
                                          _ track: MediaItem) -> MPMediaItemAnimatedArtwork? {
        let lyrics = LyricLockScreenService.shared.syncedLyrics(for: track)
        let slot = LockScreenSlot.resolve(
            motionReady: AnimatedArtworkService.shared.motionAssetURL(for: track) != nil,
            lyricsOwn: LyricVideoStore.shared.ownsAnimatedSlot(lyrics: lyrics),
            lyricsPending: LyricLockScreenService.shared.isLyricsIntended(for: track),
            lyricVideo: {
                LyricVideoStore.shared.slotArtwork(for: track, at: player.currentTime,
                                                   lyrics: lyrics, playing: player.isPlaying)
            },
            cover: { AnimatedArtworkService.shared.cachedArtwork(for: track) })
        switch slot {
        case .lyricVideo(let video):
            LyricLockScreenService.shared.noteProvider("video \(track.id)")
            return video
        case .cover(let cover):
            LyricLockScreenService.shared.noteProvider("cover yes \(track.id)")
            return cover
        case .pendingLyrics:
            LyricLockScreenService.shared.noteProvider("HOLD (lyrics intended) \(track.id)")
            return nil
        case .empty:
            LyricLockScreenService.shared.noteProvider("none \(track.id)")
            return nil
        }
    }

    private static func playbackStarted(_ player: PlaybackCoordinator, _ track: MediaItem) {
        Task { @MainActor in
            var t = CFAbsoluteTimeGetCurrent()
            func lap(_ step: String) {
                let now = CFAbsoluteTimeGetCurrent()
                amrTimingLog("started-hook \(step) \(Int((now - t) * 1000))ms"); t = now
            }
            LyricLockScreenService.shared.startMonitoring(player: player, track: track)
            lap("lyricsMonitor")
            if await NowPlayingArtworkStore.shared.prepare(for: track) {
                player.republishNowPlaying()
            }
            lap("artwork")
            await AnimatedArtworkService.shared.prepare(for: track)
            player.republishNowPlaying()
            lap("motion")
            guard player.currentTrack?.id == track.id else { return }
            if let lyrics = LyricLockScreenService.shared.syncedLyrics(for: track) {
                LyricVideoStore.shared.renderUnlessReady(track: track,
                                                         lyrics: lyrics,
                                                         duration: player.duration,
                                                         motion: AnimatedArtworkService.shared.motionAssetURL(for: track))
            }
            lap("lyricVideo")
            let next = player.previewNext()
            if let next {
                LyricVideoStore.shared.preloadNext(track: next)
            }
            lap("preloadNext")
            LyricVideoStore.shared.cancel(exceptTrackIDs: Set([track.id, next?.id].compactMap { $0 }))
        }
    }

    func warmUp() async {
        LibraryScanner.ensureVisibleFolder()
        ModuleRegistry.shared.warmUp()
        await scrobbleService.flushCache()
        player.warmPreloads()
        AutoLibraryDownloader.shared.start()
    }
}
