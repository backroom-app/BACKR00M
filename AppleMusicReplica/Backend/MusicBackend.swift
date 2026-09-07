import Combine
import Foundation

/// App-wide backend container. All playback is local files (Apple Music
/// catalog support was scrapped); Last.fm scrobbling stays.
@MainActor
final class MusicBackend: ObservableObject {
    static let shared = MusicBackend()

    let scrobbleService = ScrobbleService()
    lazy var player = PlaybackCoordinator(scrobbles: scrobbleService)

    private init() {}

    /// Call once at launch: show the cached library database instantly (songs
    /// playable + covers visible with zero tag parsing), then run the
    /// incremental background scan which refreshes the on-disk database and
    /// only asks for a restart if new/edited songs were found. Also flush any
    /// scrobbles cached while the app was closed.
    func warmUp() async {
        LocalLibrary.ensureVisibleFolder()
        let library = MediaLibrary.shared
        library.showCachedSnapshotIfNeeded()
        await library.scanForUpdates()
        await scrobbleService.flushCache()
    }
}
