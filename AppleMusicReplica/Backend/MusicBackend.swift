import Combine
import Foundation

/// App-wide backend container. Playback is local files plus module-streamed
/// tracks (8SPINE plaintext sources); Last.fm scrobbling stays.
@MainActor
final class MusicBackend: ObservableObject {
    static let shared = MusicBackend()

    let scrobbleService = ScrobbleService()
    let modules = ModuleRegistry.shared
    /// Native catalog search (Apple/Deezer/Audius). Deliberately independent of
    /// `modules`: the Search tab keeps working even if every 8SPINE source is
    /// gone.
    let search = SearchService.shared
    lazy var player = PlaybackCoordinator(scrobbles: scrobbleService)

    private init() {
        // Module-backed and catalog-backed queue rows resolve their stream URL
        // lazily at play time. Catalog rows first get matched to a full-length
        // source (module rows pass through unchanged), then that source is
        // asked for the stream — so skipping through a queue resolves each
        // track the same way tapping the first one did.
        player.streamResolver = { [modules] track in
            let t0 = CFAbsoluteTimeGetCurrent()
            let playable = try await PlaybackResolver.shared.resolveFullLength(track)
            NSLog("[AMR][timing] match %dms", Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))
            defer { NSLog("[AMR][timing] stream link %dms", Int((CFAbsoluteTimeGetCurrent() - t0) * 1000)) }
            // The resolver may have switched to a different source from the one
            // that supplied the row — it plays the best *audio*, not the best
            // metadata — and an Audius row already carries a whole-song URL.
            if case .catalogTrack(let provider, _, let streamURL) = playable.source,
               provider == SearchProviderID.audius.rawValue {
                return streamURL
            }
            return try await modules.resolvePlaybackURL(for: playable)
        }
        // iOS 26 animated lock-screen artwork: the coordinator asks the
        // service for the cached object on every now-playing push, and kicks
        // async resolution whenever a track starts. Static artwork for remote
        // (streaming) covers is fetched through the same hook, because until it
        // lands the lock screen has nothing to draw.
        // Captured locally: the closure outlives this initializer, and reading
        // the lazy `player` property inside it would capture `self` mid-init.
        let coordinator = player
        player.animatedArtworkProvider = { track in
            // Paused words freeze, but the wordless motion keeps its slot:
            // only the LYRIC video is gated on playing (pause/resume
            // already republish, so the freeze and the return are
            // immediate). The motion fallback below serves either way.
            let playing = coordinator.isPlaying
            // Lyrics win the animated slot when they exist: the video carries
            // BOTH the motion art (as its background) and the words.
            let lyrics = LyricLockScreenService.shared.syncedLyrics(for: track)
            // Motion first: the animated cover, exactly as before the lyric
            // slot existed — moving art from the moment the asset localises,
            // no multi-minute render in between. The lyric video for a motion
            // background outranks it only once its master actually exists
            // (words over motion); until then the cover moves under nothing,
            // as it always did.
            // Pause serves the frozen twin of the current line's clip: the
            // slot stays video (fullscreen) with nothing moving. Play serves
            // the live cut. A pause that lands before the twin bakes holds
            // the live clip briefly, then swaps when it lands.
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
                // The slot is the lyric video's from here on — and until the
                // render lands, it is EMPTY on purpose. The fallback used to
                // hand over the plain animated cover in that window, so the
                // lock screen showed wordless album art (full screen) and then
                // swapped to the lyrics: album art first, words second, which
                // is backwards. With no animated key the system keeps drawing
                // the static per-line artwork instead, which already has the
                // words in it.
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
            // Lyrics intended but not servable yet (fetch pending, first sheet
            // unsynced while candidates resolve, render running): HOLD the
            // slot. The static slot already shows art + words, and whatever is
            // published here is what iOS shows in the animated box — publishing
            // the wordless cover is what parked a lyric-less 3:4 box on the
            // lock screen. Only a track with definitively no synced lyrics
            // falls through to the cover below.
            if LyricLockScreenService.shared.isLyricsIntended(for: track) {
                LyricLockScreenService.shared.noteProvider("HOLD (lyrics intended) \(track.id)")
                return nil
            }
            // No motion, no synced lyrics, not intended: nothing animated.
            // (The cover was already offered above; reaching here means there
            // is none for this track.)
            LyricLockScreenService.shared.noteProvider("none \(track.id)")
            return nil
        }
        player.onPlaybackStarted = { [weak player] track in
            Task { @MainActor in
                // Lyrics monitoring FIRST, before any republish: the provider
                // reads the monitored track on every push, and claiming the new
                // track here means the republishes below see it (HOLD) instead
                // of the previous one (wordless cover flashed into the animated
                // box for a frame). The lyrics fetch and the artwork prepares
                // then also race in parallel rather than serial.
                var t = CFAbsoluteTimeGetCurrent()
                func lap(_ step: String) {
                    let now = CFAbsoluteTimeGetCurrent()
                    NSLog("[AMR][timing] started-hook %@ %dms", step, Int((now - t) * 1000)); t = now
                }
                if let player {
                    LyricLockScreenService.shared.startMonitoring(player: player, track: track)
                }
                lap("lyricsMonitor")
                if await NowPlayingArtworkStore.shared.prepare(for: track) {
                    player?.republishNowPlaying()
                }
                lap("artwork")
                // shortcut: the motion prep blocks the main thread ~1.2s, which held the
                // new song silent; it waits until the audio is up. Fix the block itself.
                try? await Task.sleep(for: .milliseconds(500))
                await AnimatedArtworkService.shared.prepare(for: track)
                player?.republishNowPlaying()
                lap("motion")
                // Lock-screen lyrics watch the new track (renders per line
                // change; no-op when the Mod Settings switch is off).
                if let player {
                    // The motion asset is local now (or never will be): render
                    // this song's lyric video with it as the background. The
                    // cover-only render is kicked as soon as lyrics land (see
                    // LyricLockScreenService), so the lyrics appear either way.
                    if let lyrics = LyricLockScreenService.shared.syncedLyrics(for: track) {
                        // Per background key: a finished render is left alone,
                        // and a motion master renders alongside the cover one
                        // when the asset is local — preferred the moment it
                        // lands, which is the single artwork-id change per song.
                        LyricVideoStore.shared.renderUnlessReady(track: track,
                                                                 lyrics: lyrics,
                                                                 duration: player.duration,
                                                                 motion: AnimatedArtworkService.shared.motionAssetURL(for: track))
                    }
                    // Preload: the queue is known, so the NEXT song's lyric
                    // video is rendered while this one plays — preloading the
                    // lyrics and the art it needs, exactly like the lyrics pane
                    // prefetches. Only the first song of a session ever waits.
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
    }

    /// Call once at launch: make the Files-app folder visible, rehydrate any
    /// installed modules, and flush any scrobbles cached while the app was
    /// closed. The library scan is owned by LibraryView (its cached snapshot
    /// shows instantly, then the one background scan runs there) — running it
    /// here too would double the full re-parse on every cold start.
    func warmUp() async {
        LibraryScanner.ensureVisibleFolder()
        // Heal kills that landed mid-batch (dead stream rows whose local
        // file + override survived without the flush) before anything
        // reads the library. No-op when nothing is staged.
        modules.warmUp()
        await scrobbleService.flushCache()
        // Restore the last session so the bar already shows the track the
        // user was on. Loads from disk, costs nothing, and never plays.
        player.restoreLastSession()
        // Resolver + modules are ready now: build/restore the disk preload slots.
        player.warmPreloads()
        AutoLibraryDownloader.shared.start()
    }
}
