import Foundation

/// The high-frequency half of playback state, split out of
/// `PlaybackCoordinator`.
///
/// `PlaybackCoordinator` used to publish `currentTime` on its own
/// `objectWillChange` every 0.2s. `ContentView` observes the coordinator, so
/// every tick rebuilt the entire popup tree — `NowPlayingView` and all its
/// subviews, plus the per-queue-entry popup bar items — 5×/second, whether or
/// not the player was even on screen. Moving the clock onto its own object
/// means only the few views that actually show time (the scrub bar + labels,
/// and the popup bar's thin progress line) redraw on the tick.
@MainActor
final class PlaybackClock: ObservableObject {
    /// Current playback position in seconds. Written by `PlaybackCoordinator`.
    @Published var time: TimeInterval = 0
}
