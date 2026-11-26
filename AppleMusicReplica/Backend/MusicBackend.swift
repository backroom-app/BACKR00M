import Combine
import Foundation

@MainActor
final class MusicBackend: ObservableObject {
    static let shared = MusicBackend()

    let scrobbleService = ScrobbleService()
    let modules = ModuleRegistry.shared
    let search = SearchService.shared
    lazy var player = PlaybackCoordinator(scrobbles: scrobbleService)

    private init() {
        player.streamResolver = { [modules] track in
            let t0 = CFAbsoluteTimeGetCurrent()
            let playable = try await PlaybackResolver.shared.resolveFullLength(track)
            amrTimingLog("match \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms")
            defer { amrTimingLog("stream link \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms") }
            return try await modules.resolvePlaybackURL(for: playable)
        }
        let coordinator = player
        player.animatedArtworkProvider = { track in
            let playing = coordinator.isPlaying
            let lyrics = LyricLockScreenService.shared.syncedLyrics(for: track)
            if AnimatedArtworkService.shared.motionAssetURL(for: track) != nil,
               LyricVideoStore.shared.ownsAnimatedSlot(lyrics: lyrics),
               let video = playing
                   ? LyricVideoStore.shared.artwork(for: track,
                                                     at: coordinator.currentTime,
                                                     lyrics: lyrics)
                   : (LyricVideoStore.shared.heldArtwork(for: track,
                                                          at: coordinator.currentTime,
                                                          lyrics: lyrics)
                       ?? LyricVideoStore.shared.artwork(for: track,
                                                          at: coordinator.currentTime,
                                                          lyrics: lyrics)) {
                LyricLockScreenService.shared.noteProvider("video \(track.id)")
                return video
            }
            if let cover = AnimatedArtworkService.shared.cachedArtwork(for: track) {
                LyricLockScreenService.shared.noteProvider("cover yes \(track.id)")
                return cover
            }
            if LyricVideoStore.shared.ownsAnimatedSlot(lyrics: lyrics) {
                return playing
                    ? LyricVideoStore.shared.artwork(for: track,
                                                      at: coordinator.currentTime,
                                                      lyrics: lyrics)
                    : (LyricVideoStore.shared.heldArtwork(for: track,
                                                           at: coordinator.currentTime,
                                                           lyrics: lyrics)
                        ?? LyricVideoStore.shared.artwork(for: track,
                                                           at: coordinator.currentTime,
                                                           lyrics: lyrics))
            }
            if LyricLockScreenService.shared.isLyricsIntended(for: track) {
                LyricLockScreenService.shared.noteProvider("HOLD (lyrics intended) \(track.id)")
                return nil
            }
            LyricLockScreenService.shared.noteProvider("none \(track.id)")
            return nil
        }
        player.onPlaybackStarted = { [weak player] track in
            Task { @MainActor in
                var t = CFAbsoluteTimeGetCurrent()
                func lap(_ step: String) {
                    let now = CFAbsoluteTimeGetCurrent()
                    amrTimingLog("started-hook \(step) \(Int((now - t) * 1000))ms"); t = now
                }
                if let player {
                    LyricLockScreenService.shared.startMonitoring(player: player, track: track)
                }
                lap("lyricsMonitor")
                if await NowPlayingArtworkStore.shared.prepare(for: track) {
                    player?.republishNowPlaying()
                }
                lap("artwork")
                await AnimatedArtworkService.shared.prepare(for: track)
                player?.republishNowPlaying()
                lap("motion")
                if let player {
                    if let lyrics = LyricLockScreenService.shared.syncedLyrics(for: track) {
                        LyricVideoStore.shared.renderUnlessReady(track: track,
                                                                 lyrics: lyrics,
                                                                 duration: player.duration,
                                                                 motion: AnimatedArtworkService.shared.motionAssetURL(for: track))
                    }
                    lap("lyricVideo")
                    if let next = player.previewNext() {
                        LyricVideoStore.shared.preloadNext(track: next)
                    }
                    lap("preloadNext")
                    LyricVideoStore.shared.cancel(exceptTrackIDs: Set([track.id,
                                                                       player.previewNext()?.id].compactMap { $0 }))
                }
            }
        }
        LibraryMirrors.watch(player)
    }

    func warmUp() async {
        LibraryScanner.ensureVisibleFolder()
        modules.warmUp()
        await scrobbleService.flushCache()
        player.restoreLastSession()
        player.warmPreloads()
        AutoLibraryDownloader.shared.start()
    }
}
