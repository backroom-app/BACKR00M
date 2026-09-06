import Combine
import Foundation

/// App-wide backend container. The placeholder UI (next step) binds to this
/// single object instead of reaching into services directly.
@MainActor
final class MusicBackend: ObservableObject {
    static let shared = MusicBackend()

    let session = MusicSession()
    let scrobbleService = ScrobbleService()
    lazy var player = PlaybackCoordinator(session: session, scrobbles: scrobbleService)

    private init() {}

    /// Call once at launch. Requests Apple Music access (one prompt) and
    /// flushes any scrobbles cached while the app was closed.
    func warmUp() async {
        // Files only shows the app folder once Documents has content — seed
        // the marker so users can find the drop folder immediately.
        LocalLibrary.ensureVisibleFolder()
        // Rescan every launch: audio dropped into the Files folder while the
        // app was closed shows up immediately (LibraryView also rescans on
        // appear and on each return to the foreground).
        await MediaLibrary.shared.refresh()
        await session.requestAccessIfNeeded()
        await scrobbleService.flushCache()
    }
}
