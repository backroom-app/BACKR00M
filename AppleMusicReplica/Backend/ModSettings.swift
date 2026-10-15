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
        static let pinAnimatedArtwork = "AMRModPinAnimatedArtwork"
        static let pinnedArtworkTrack = "AMRModPinnedArtworkTrack"
        static let nativeMorph = "AMRModNativeMorph"
        static let hideToolbarBackground = "AMRHideToolbarBackground"
        static let connectedSearchTab = "AMRConnectedSearchTab"
        static let loudnessNormalization = "AMRModLoudnessNormalization"
        static let waveformScrubber = "AMRModWaveformScrubber"
        static let downloadLatestVersion = "AMRModDownloadLatestVersion"
        static let libraryGridColumns = "AMRModLibraryGridColumns"
    }

    /// Current lyric line as lock-screen animated artwork.
    @Published var lockScreenLyrics: Bool {
        didSet { defaults.set(lockScreenLyrics, forKey: Key.lockScreenLyrics) }
    }
    // Artist logos: REMOVED 2026-10-13 (owner decision). There used to be an
    // `artistLogos` toggle keyed "AMRModArtistLogos"; the logo lettering is now
    // unconditional in OnlineArtistView, and the stale key is left on disk
    // rather than wiped so coming back on the setting can't resurrect it.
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
    /// Tick-free art morph (spike): the bar↔player artwork rides LNPopup's
    /// own animator instead of the per-tick follower. Off by default.
    @Published var nativeMorph: Bool {
        didSet { defaults.set(nativeMorph, forKey: Key.nativeMorph) }
    }
    /// iOS 27 gave the top toolbar a background again (it was gone in 26).
    /// On = remove it, which restores the iOS 26 look. Off = keep it.
    ///
    /// Two layers are killed by this: the bar's own background and the
    /// Liquid Glass shared between the toolbar items — see
    /// ToolbarBackgroundSettingModifier and ToolbarContent's
    /// usesToolbarBackgroundSetting().
    @Published var hideToolbarBackground: Bool {
        didSet { defaults.set(hideToolbarBackground, forKey: Key.hideToolbarBackground) }
    }
    /// `Tab(role: .search)` draws Search as its OWN detached button instead of
    /// a tab in the bar — the iOS 26 "separate search tab". On = that; Off =
    /// the plain in-bar tab (the iOS 27 look, and the default).
    @Published var connectedSearchTab: Bool {
        didSet {
            guard oldValue != connectedSearchTab else { return }
            defaults.set(connectedSearchTab, forKey: Key.connectedSearchTab)
            relaunchForTabRoleChange()
        }
    }
    /// Balances volume between quiet demos/leaks and loud commercial masters
    /// using AudioEnvelope's active broadband RMS + AVPlayerItem.audioMix.
    @Published var loudnessNormalization: Bool {
        didSet { defaults.set(loudnessNormalization, forKey: Key.loudnessNormalization) }
    }
    /// Replaces the capsule scrub bar in Now Playing with an interactive
    /// AudioEnvelope waveform scrubber sharing identical geometry and drag behavior.
    @Published var waveformScrubber: Bool {
        didSet { defaults.set(waveformScrubber, forKey: Key.waveformScrubber) }
    }
    /// Era downloads keep only the newest take of each song: tracks whose
    /// sanitized titles match are grouped and only the highest `[v#]` is
    /// kept, so `[v7]` wins over `[v5]`. Default ON.
    @Published var downloadLatestVersion: Bool {
        didSet { defaults.set(downloadLatestVersion, forKey: Key.downloadLatestVersion) }
    }
    /// Library albums grid: 2 columns (default, roomy tiles with names),
    /// 3 columns (shrunken names under each cover) or 4 columns (covers
    /// only). Anything else snaps to 2. Default 2.
    @Published var libraryGridColumns: Int {
        didSet {
            let clamped = [2, 3, 4].contains(libraryGridColumns) ? libraryGridColumns : 2
            if clamped != libraryGridColumns {
                libraryGridColumns = clamped
                return
            }
            defaults.set(clamped, forKey: Key.libraryGridColumns)
        }
    }

    /// `bool(forKey:)` can't tell "unset" from "off" — this setting
    /// defaults ON, so an explicit has-at flag seeds it on first launch.
    private static let downloadLatestVersionSeeded = "AMRModDownloadLatestVersionSeeded"

    /// Quit, so the next launch builds the tab bar the way the setting asks.
    /// Used ONLY where the OS gives no live alternative: `Tab(role:)` is fixed
    /// when the TabView is built, and SwiftUI will not rebuild it for us.
    ///
    /// `exit(0)`, not `fatalError`/`abort`: a controlled termination drops the
    /// user back to Springboard cleanly — no crash report, no "reopen" dialog.
    /// The app didn't crash, it quit on purpose. (The toggle's own value is
    /// written to UserDefaults first, so the next launch is already correct.)
    private func relaunchForTabRoleChange() {
        NSLog("[AMR] relaunching for a setting that cannot be applied live")
        // Force the just-written value to disk before terminating. `exit(0)`
        // does not run UserDefaults' own flush, so the write could be lost and
        // the setting would appear to snap back to its old value on relaunch
        // (reported as "turning it off turns it on").
        defaults.synchronize()
        // Let the Settings sheet finish dismissing first, so the flash isn't
        // mid-animation.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            exit(0)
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
        // Default OFF: no pinned cover until the owner picks a track.
        pinAnimatedArtwork = defaults.bool(forKey: Key.pinAnimatedArtwork)
        nativeMorph = defaults.bool(forKey: Key.nativeMorph)
        // Default OFF: keep the iOS 27 toolbar background; the owner can
        // switch it back to the iOS 26 look. (bool() defaulting to false is
        // the correct "unset" answer here, unlike pinAnimatedArtwork above
        // which also defaults off but for a different reason.)
        hideToolbarBackground = defaults.bool(forKey: Key.hideToolbarBackground)
        connectedSearchTab = defaults.bool(forKey: Key.connectedSearchTab)
        loudnessNormalization = defaults.bool(forKey: Key.loudnessNormalization)
        waveformScrubber = defaults.bool(forKey: Key.waveformScrubber)
        if !defaults.bool(forKey: Self.downloadLatestVersionSeeded) {
            defaults.set(true, forKey: Key.downloadLatestVersion)
            defaults.set(true, forKey: Self.downloadLatestVersionSeeded)
        }
        downloadLatestVersion = defaults.bool(forKey: Key.downloadLatestVersion)
        let savedColumns = defaults.integer(forKey: Key.libraryGridColumns)
        // Unset (0) or anything outside 2/3/4 snaps to the 2-column
        // default; a previously saved 3 or 4 is kept as-is.
        libraryGridColumns = [2, 3, 4].contains(savedColumns) ? savedColumns : 2
        pinnedArtworkTrack = defaults.data(forKey: Key.pinnedArtworkTrack)
            .flatMap { try? JSONDecoder().decode(MediaItem.self, from: $0) }
    }
}
