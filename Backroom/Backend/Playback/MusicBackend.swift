import Foundation
import MediaPlayer

@MainActor
final class MusicBackend {
    static let shared = MusicBackend()

    let scrobbleService: ScrobbleService
    let backroomScrobbles: ScrobbleService
    let scrobblers: Scrobblers
    let search = SearchService.shared
    let player: PlaybackCoordinator

    private init() {
        let lastFM = ScrobbleService(destination: .lastFM)
        let backroom = ScrobbleService(destination: .backroom)
        scrobbleService = lastFM
        backroomScrobbles = backroom
        let scrobbles = Scrobblers([backroom, lastFM])
        scrobblers = scrobbles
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
        Covers.lockScreenMoving(for: track,
                                lyrics: LyricLockScreenService.shared.syncedLyrics(for: track),
                                lyricsPending: LyricLockScreenService.shared.isLyricsIntended(for: track),
                                at: player.currentTime,
                                playing: player.isPlaying)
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
            if await Covers.prepareLockScreen(for: track) {
                player.republishNowPlaying()
            }
            lap("artwork")
            await Covers.motion(for: track)
            player.republishNowPlaying()
            lap("motion")
            guard player.currentTrack?.id == track.id else { return }
            if let lyrics = LyricLockScreenService.shared.syncedLyrics(for: track) {
                Covers.makeLyricVideo(for: track, lyrics: lyrics, duration: player.duration)
            }
            lap("lyricVideo")
            Covers.keepLyricVideos(playing: track, next: player.previewNext())
            lap("preloadNext")
        }
    }

    func warmUp() async {
        ModuleRegistry.shared.warmUp()
        await scrobblers.flushCache()
        player.warmPreloads()
        AutoLibraryDownloader.shared.start()
    }
}
