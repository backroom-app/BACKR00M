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
            let playable = try await PlaybackResolver.shared.resolveFullLength(track)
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
        player.animatedArtworkProvider = { track in
            AnimatedArtworkService.shared.cachedArtwork(for: track)
        }
        player.onPlaybackStarted = { [weak player] track in
            Task { @MainActor in
                if await NowPlayingArtworkStore.shared.prepare(for: track) {
                    player?.republishNowPlaying()
                }
                await AnimatedArtworkService.shared.prepare(for: track)
                player?.republishNowPlaying()
                // Lock-screen lyrics watch the new track (renders per line
                // change; no-op when the Mod Settings switch is off).
                if let player {
                    LyricLockScreenService.shared.startMonitoring(player: player, track: track)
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
        modules.warmUp()
        await scrobbleService.flushCache()
    }
}
