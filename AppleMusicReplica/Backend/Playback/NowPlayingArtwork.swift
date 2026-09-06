import MediaPlayer
import UIKit

/// Builds the lock-screen artwork.
///
/// MediaPlayer asks artwork handlers for image data on a BACKGROUND queue, but
/// a closure formed inside `PlaybackCoordinator` (a @MainActor type) is
/// main-actor isolated — Swift 6 then traps the off-main call (EXC_BREAKPOINT
/// in swift_task_isCurrentExecutorWithFlagsImpl). This free-standing enum is
/// nonisolated, so the handler it creates is safe to call from any queue.
enum NowPlayingArtwork {
    static func artwork(for image: UIImage) -> MPMediaItemArtwork {
        MPMediaItemArtwork(boundsSize: image.size) { _ in image }
    }
}
