import Combine
import Foundation

/// App-wide backend container. Playback is local files plus module-streamed
/// tracks (8SPINE plaintext sources); Last.fm scrobbling stays.
@MainActor
final class MusicBackend: ObservableObject {
    static let shared = MusicBackend()

    let scrobbleService = ScrobbleService()
    let modules = ModuleRegistry.shared
    lazy var player = PlaybackCoordinator(scrobbles: scrobbleService)

    private init() {
        // Module-backed queue rows resolve their stream URL lazily at play
        // time through the registry's engine.
        player.streamResolver = { [modules] track in
            try await modules.resolvePlaybackURL(for: track)
        }
        // iOS 26 animated lock-screen artwork: the coordinator asks the
        // service for the cached object on every now-playing push, and kicks
        // async resolution whenever a track starts.
        player.animatedArtworkProvider = { track in
            AnimatedArtworkService.shared.cachedArtwork(for: track)
        }
        player.onPlaybackStarted = { [weak player] track in
            Task { @MainActor in
                await AnimatedArtworkService.shared.prepare(for: track)
                player?.republishNowPlaying()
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
