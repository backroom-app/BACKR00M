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

    /// Call once at launch: make the Files-app folder visible, rescan the
    /// library (rebuilds the search database), and flush any scrobbles
    /// cached while the app was closed.
    func warmUp() async {
        LocalLibrary.ensureVisibleFolder()
        await MediaLibrary.shared.refresh()
        await scrobbleService.flushCache()
    }
}
