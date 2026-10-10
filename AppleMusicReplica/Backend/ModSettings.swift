import Foundation
import Combine

/// Owner-facing feature switches — the app's "Mod Settings" (the Settings
/// sheet's Mod section). One UserDefaults-backed ObservableObject so the
/// Settings UI, the feature code, and any future surface read the same keys.
///
/// Provenance: every default here is OURS-DEFAULT and gates a WHOLE feature —
/// none of these tune a decoded constant, so CHECKLIST rule 1's "maximum of
/// zero invented tuning values" is not in play.
@MainActor
final class ModSettings: ObservableObject {
    static let shared = ModSettings()

    private enum Key {
        static let lockScreenLyrics = "AMRModLockScreenLyrics"
        static let artistLogos = "AMRModArtistLogos"
        static let pinAnimatedArtwork = "AMRModPinAnimatedArtwork"
        static let pinnedArtworkTrack = "AMRModPinnedArtworkTrack"
    }

    /// Current lyric line as lock-screen animated artwork.
    @Published var lockScreenLyrics: Bool {
        didSet { defaults.set(lockScreenLyrics, forKey: Key.lockScreenLyrics) }
    }
    /// Artist-page text logos replace the plain name on artist pages.
    @Published var artistLogos: Bool {
        didSet { defaults.set(artistLogos, forKey: Key.artistLogos) }
    }
    /// Keep ONE animated lock-screen artwork once resolved: other tracks
    /// never swap it out (and it survives relaunches via the motion cache).
    /// Off by default — no pinned cover until the owner picks one.
    @Published var pinAnimatedArtwork: Bool {
        didSet { defaults.set(pinAnimatedArtwork, forKey: Key.pinAnimatedArtwork) }
    }
    /// The owner-chosen track whose animated cover shows on the lock screen
    /// while pinning is on. Persisted as the track's JSON (MediaItem is
    /// Codable) so the artwork pipeline can resolve it like any track.
    /// Nil = nothing chosen = pinning behaves as off (per-track art).
    @Published var pinnedArtworkTrack: MediaItem? {
        didSet {
            if let track = pinnedArtworkTrack,
               let data = try? JSONEncoder().encode(track) {
                defaults.set(data, forKey: Key.pinnedArtworkTrack)
            } else {
                defaults.removeObject(forKey: Key.pinnedArtworkTrack)
            }
        }
    }
    /// "Title — Artist" for the Settings row.
    var pinnedArtworkLabel: String? {
        guard let track = pinnedArtworkTrack else { return nil }
        return "\(track.title) — \(track.artistName)"
    }

    private let defaults = UserDefaults.standard

    private init() {
        lockScreenLyrics = defaults.bool(forKey: Key.lockScreenLyrics)
        artistLogos = defaults.bool(forKey: Key.artistLogos)
        // Default OFF: no pinned cover until the owner picks a track.
        pinAnimatedArtwork = defaults.bool(forKey: Key.pinAnimatedArtwork)
        pinnedArtworkTrack = defaults.data(forKey: Key.pinnedArtworkTrack)
            .flatMap { try? JSONDecoder().decode(MediaItem.self, from: $0) }
    }
}
