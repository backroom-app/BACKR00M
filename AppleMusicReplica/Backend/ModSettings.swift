import Foundation
import Combine
import SwiftUI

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
        static let hideToolbarBackground = "AMRHideToolbarBackground"
        static let connectedSearchTab = "AMRConnectedSearchTab"
        static let accentColor = "AMRAccentColor"
        static let waveformScrubber = "AMRModWaveformScrubber"
        static let downloadLatestVersion = "AMRModDownloadLatestVersion"
        static let libraryGridColumns = "AMRModLibraryGridColumns"
        static let plainContextMenus = "AMRModPlainContextMenus"
        static let autoDownloadLibrary = "AMRModAutoDownloadLibrary"
        static let preloadWindow = "AMRModPreloadWindow"
        static let preloadWifiOnly = "AMRModPreloadWifiOnly"
        static let animatedCovers = "AMRModAnimatedCovers"
    }

    /// Apple's animated covers everywhere (Now Playing, album pages, lock screen). Default ON.
    @Published var animatedCovers: Bool {
        didSet { defaults.set(animatedCovers, forKey: Key.animatedCovers) }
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
    /// The app's accent (button tints, markers, library icons). Replaces the
    /// old red/blue "Hide iOS 27 redesign" switch (owner, Nov 9 2026); red by
    /// default, any color from the system picker.
    @Published var accentColor: Color {
        didSet { defaults.set(Self.hex(accentColor), forKey: Key.accentColor) }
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
    /// Download every streamed song in the library and in playlists to this
    /// device, and keep doing it as new ones appear. Default OFF.
    @Published var autoDownloadLibrary: Bool {
        didSet { defaults.set(autoDownloadLibrary, forKey: Key.autoDownloadLibrary) }
    }
    /// How many songs each side of the active one are preloaded to disk
    /// (0 = off). Default 5.
    @Published var preloadWindow: Int {
        didSet {
            let clamped = Self.preloadChoices.contains(preloadWindow) ? preloadWindow : 5
            if clamped != preloadWindow { preloadWindow = clamped; return }
            defaults.set(clamped, forKey: Key.preloadWindow)
        }
    }
    static let preloadChoices = [0, 1, 3, 5, 10]
    /// Preload only on an unmetered connection (not cellular / hotspot). Default OFF.
    @Published var preloadWifiOnly: Bool {
        didSet { defaults.set(preloadWifiOnly, forKey: Key.preloadWifiOnly) }
    }
    /// Disable colorful context menus: monochrome white menus like Apple
    /// Music instead of tab-tinted ones (red with the redesign, basic
    /// blue without). Default ON. Role colors are untouched — destructive
    /// stays system red either way.
    @Published var plainContextMenus: Bool {
        didSet { defaults.set(plainContextMenus, forKey: Key.plainContextMenus) }
    }
    /// Library albums grid: 2 columns (default, roomy tiles with names),
    /// 3 columns (shrunken names under each cover) or 4 columns (mini
    /// names under each cover). Anything else snaps to 2. Default 2.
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
    /// Same unset-vs-off problem, same seeded-default-ON treatment.
    private static let plainContextMenusSeeded = "AMRModPlainContextMenusSeeded"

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

    /// Actor-free read of the accent for static contexts like `Palette`.
    nonisolated static func storedAccent() -> Color {
        guard let hex = UserDefaults.standard.string(forKey: Key.accentColor),
              let value = UInt(hex, radix: 16) else { return Color(hex: 0xFA2D48) }
        return Color(hex: value)
    }
    /// The accent (button tints, markers). Name kept from the red/blue era.
    static var themeRed: Color { storedAccent() }

    nonisolated private static func hex(_ color: Color) -> String {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(color).getRed(&r, green: &g, blue: &b, alpha: &a)
        func byte(_ v: CGFloat) -> Int { Int((min(max(v, 0), 1) * 255).rounded()) }
        return String(format: "%02X%02X%02X", byte(r), byte(g), byte(b))
    }
    /// Signature pink (play button, MORE/LESS, pinned-lyrics star) when
    /// the redesign is on; basic blue when it's off.
    static var themePink: Color { storedAccent() }

    private let defaults = UserDefaults.standard

    private init() {
        animatedCovers = defaults.object(forKey: Key.animatedCovers) as? Bool ?? true
        lockScreenLyrics = defaults.bool(forKey: Key.lockScreenLyrics)
        // Default OFF: no pinned cover until the owner picks a track.
        pinAnimatedArtwork = defaults.bool(forKey: Key.pinAnimatedArtwork)
        // Default OFF: keep the iOS 27 toolbar background; the owner can
        // switch it back to the iOS 26 look. (bool() defaulting to false is
        // the correct "unset" answer here, unlike pinAnimatedArtwork above
        // which also defaults off but for a different reason.)
        hideToolbarBackground = defaults.bool(forKey: Key.hideToolbarBackground)
        // The merged-tab-bar setting is gone (owner, Nov 9 2026: Apple Music has 5
        // tabs, we have 4, and it never worked properly). Always the standard
        // layout; a value saved by older builds is cleared.
        connectedSearchTab = false
        defaults.removeObject(forKey: Key.connectedSearchTab)
        // Default OFF: the basic blue look. `object(forKey:)` tells unset
        // apart from off (`bool(forKey:)` cannot).
        accentColor = Self.storedAccent()
        defaults.removeObject(forKey: "AMRHideRedesign")   // the old red/blue switch
        waveformScrubber = defaults.bool(forKey: Key.waveformScrubber)
        autoDownloadLibrary = defaults.bool(forKey: Key.autoDownloadLibrary)
        // Unset (0) must mean the default 5, not "off": object(forKey:) tells them apart.
        let savedWindow = defaults.object(forKey: Key.preloadWindow) as? Int ?? 5
        preloadWindow = Self.preloadChoices.contains(savedWindow) ? savedWindow : 5
        preloadWifiOnly = defaults.bool(forKey: Key.preloadWifiOnly)
        if !defaults.bool(forKey: Self.downloadLatestVersionSeeded) {
            defaults.set(true, forKey: Key.downloadLatestVersion)
            defaults.set(true, forKey: Self.downloadLatestVersionSeeded)
        }
        downloadLatestVersion = defaults.bool(forKey: Key.downloadLatestVersion)
        if !defaults.bool(forKey: Self.plainContextMenusSeeded) {
            defaults.set(true, forKey: Key.plainContextMenus)
            defaults.set(true, forKey: Self.plainContextMenusSeeded)
        }
        plainContextMenus = defaults.bool(forKey: Key.plainContextMenus)
        let savedColumns = defaults.integer(forKey: Key.libraryGridColumns)
        // Unset (0) or anything outside 2/3/4 snaps to the 2-column
        // default; a previously saved 3 or 4 is kept as-is.
        libraryGridColumns = [2, 3, 4].contains(savedColumns) ? savedColumns : 2
        pinnedArtworkTrack = defaults.data(forKey: Key.pinnedArtworkTrack)
            .flatMap { try? JSONDecoder().decode(MediaItem.self, from: $0) }
    }
}
