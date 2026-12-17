import Foundation
import Combine
import SwiftUI

@MainActor
final class ModSettings: ObservableObject {
    static let shared = ModSettings()

    enum Key {
        static let lockScreenLyrics = "AMRModLockScreenLyrics"
        static let pinAnimatedArtwork = "AMRModPinAnimatedArtwork"
        static let pinnedArtworkTrack = "AMRModPinnedArtworkTrack"
        static let accentColor = "AMRAccentColor"
        static let downloadLatestVersion = "AMRModDownloadLatestVersion"
        static let autoDownloadLibrary = "AMRModAutoDownloadLibrary"
        static let preloadWindow = "AMRModPreloadWindow"
        static let preloadWifiOnly = "AMRModPreloadWifiOnly"
        static let animatedCovers = "AMRModAnimatedCovers"
        static let fetchOfflineLyrics = "AMRModFetchOfflineLyrics"
        static let translateLyrics = "AMRModTranslateLyrics"
        static let romanizeLyrics = "AMRModRomanizeLyrics"
        static let romanizedMain = "AMRModRomanizedMain"
        static let cleanAhead = "AMRModCleanAhead"
        static let playClean = "AMRModPlayClean"
        static let byPlace = "AMRModNameByPlace"
        static let speedAndSleep = "AMRModSpeedAndSleep"
        static let placeLookup = "AMRModPlaceLookup"
        static let placeLookupAnswered = "AMRModPlaceLookupAnswered"
        static let statsOpens = "AMRStatsOpens"
        static let mapTrail = "AMRModMapTrail"
        static let mapColorBy = "AMRModMapColorBy"
        static let mapTilesAllowed = "AMRModMapTilesAllowed"
    }

    @Published var animatedCovers: Bool {
        didSet { defaults.set(animatedCovers, forKey: Key.animatedCovers) }
    }
    @Published var fetchOfflineLyrics: Bool {
        didSet { defaults.set(fetchOfflineLyrics, forKey: Key.fetchOfflineLyrics) }
    }
    @Published var translateLyrics: Bool {
        didSet { defaults.set(translateLyrics, forKey: Key.translateLyrics) }
    }
    @Published var romanizeLyrics: Bool {
        didSet { defaults.set(romanizeLyrics, forKey: Key.romanizeLyrics) }
    }
    @Published var romanizedMain: Bool {
        didSet { defaults.set(romanizedMain, forKey: Key.romanizedMain) }
    }
    @Published var cleanAhead: Bool {
        didSet { defaults.set(cleanAhead, forKey: Key.cleanAhead) }
    }
    @Published var playClean: Bool {
        didSet { defaults.set(playClean, forKey: Key.playClean) }
    }
    @Published var sessionPlaces: Bool {
        didSet { defaults.set(sessionPlaces, forKey: Key.byPlace) }
    }
    @Published var mapTrail: Bool {
        didSet { defaults.set(mapTrail, forKey: Key.mapTrail) }
    }
    @Published var mapTilesAllowed: Bool {
        didSet { defaults.set(mapTilesAllowed, forKey: Key.mapTilesAllowed) }
    }
    @Published var mapColorBy: MapColorBy {
        didSet { defaults.set(mapColorBy.rawValue, forKey: Key.mapColorBy) }
    }
    @Published var shareCrashReports: Bool {
        didSet {
            defaults.set(shareCrashReports, forKey: CrashReports.settingKey)
            CrashReports.switched(shareCrashReports)
        }
    }
    @Published var speedAndSleep: Bool {
        didSet { defaults.set(speedAndSleep, forKey: Key.speedAndSleep) }
    }
    @Published var placeLookup: Bool {
        didSet {
            defaults.set(placeLookup, forKey: Key.placeLookup)
            placeLookupAnswered = true
        }
    }
    private(set) var placeLookupAnswered: Bool {
        didSet { defaults.set(placeLookupAnswered, forKey: Key.placeLookupAnswered) }
    }
    private(set) var statsOpens: Int {
        didSet { defaults.set(statsOpens, forKey: Key.statsOpens) }
    }

    func statsOpened() -> Bool {
        statsOpens += 1
        return PlaceLookup.asks(statsOpens: statsOpens, answered: placeLookupAnswered)
    }

    func answerPlaceLookup(_ allowed: Bool) {
        placeLookup = allowed
        placeLookupAnswered = true
    }
    @Published var lockScreenLyrics: Bool {
        didSet { defaults.set(lockScreenLyrics, forKey: Key.lockScreenLyrics) }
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
    @Published var accentColor: Color {
        didSet {
            defaults.set(Self.hex(accentColor), forKey: Key.accentColor)
            Self.applyWindowTint()
        }
    }

    private static func applyWindowTint() {
        let tint = UIColor(accent)
        UIWindow.appearance().tintColor = tint
        for scene in UIApplication.shared.connectedScenes {
            for window in (scene as? UIWindowScene)?.windows ?? [] { window.tintColor = tint }
        }
    }
    @Published var downloadLatestVersion: Bool {
        didSet { defaults.set(downloadLatestVersion, forKey: Key.downloadLatestVersion) }
    }
    @Published var autoDownloadLibrary: Bool {
        didSet { defaults.set(autoDownloadLibrary, forKey: Key.autoDownloadLibrary) }
    }
    @Published var preloadWindow: Int {
        didSet {
            let clamped = Self.preloadChoices.contains(preloadWindow) ? preloadWindow : 5
            if clamped != preloadWindow { preloadWindow = clamped; return }
            defaults.set(clamped, forKey: Key.preloadWindow)
        }
    }
    static let preloadChoices = [0, 1, 3, 5, 10]
    @Published var preloadWifiOnly: Bool {
        didSet { defaults.set(preloadWifiOnly, forKey: Key.preloadWifiOnly) }
    }

    private static let downloadLatestVersionSeeded = "AMRModDownloadLatestVersionSeeded"

    /// "Title — Artist" for the Settings row.
    var pinnedArtworkLabel: String? {
        guard let track = pinnedArtworkTrack else { return nil }
        return "\(track.title) — \(track.artistName)"
    }

    nonisolated static var accent: Color {
        guard let hex = FileDefaults.shared.string(forKey: Key.accentColor),
              let value = UInt(hex, radix: 16) else { return Color(hex: 0x285FF4) }
        return Color(hex: value)
    }

    nonisolated private static func hex(_ color: Color) -> String {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(color).getRed(&r, green: &g, blue: &b, alpha: &a)
        func byte(_ v: CGFloat) -> Int { Int((min(max(v, 0), 1) * 255).rounded()) }
        return String(format: "%02X%02X%02X", byte(r), byte(g), byte(b))
    }
    static var themePink: Color { accent }

    private let defaults = FileDefaults.shared

    private init() {
        animatedCovers = defaults.object(forKey: Key.animatedCovers) as? Bool ?? true
        lockScreenLyrics = defaults.bool(forKey: Key.lockScreenLyrics)
        fetchOfflineLyrics = defaults.object(forKey: Key.fetchOfflineLyrics) as? Bool ?? true
        translateLyrics = defaults.bool(forKey: Key.translateLyrics)
        romanizeLyrics = defaults.bool(forKey: Key.romanizeLyrics)
        romanizedMain = defaults.bool(forKey: Key.romanizedMain)
        cleanAhead = defaults.object(forKey: Key.cleanAhead) as? Bool ?? true
        playClean = defaults.object(forKey: Key.playClean) as? Bool ?? true
        sessionPlaces = defaults.object(forKey: Key.byPlace) as? Bool ?? true
        speedAndSleep = defaults.object(forKey: Key.speedAndSleep) as? Bool ?? false
        shareCrashReports = defaults.object(forKey: CrashReports.settingKey) as? Bool ?? true
        mapTrail = defaults.object(forKey: Key.mapTrail) as? Bool ?? true
        mapTilesAllowed = defaults.bool(forKey: Key.mapTilesAllowed)
        mapColorBy = (defaults.string(forKey: Key.mapColorBy)).flatMap(MapColorBy.init(rawValue:)) ?? .artist
        placeLookup = defaults.object(forKey: Key.placeLookup) as? Bool ?? false
        placeLookupAnswered = defaults.bool(forKey: Key.placeLookupAnswered)
        statsOpens = defaults.integer(forKey: Key.statsOpens)
        // Default OFF: no pinned cover until the owner picks a track.
        pinAnimatedArtwork = defaults.bool(forKey: Key.pinAnimatedArtwork)
        accentColor = Self.accent
        Self.applyWindowTint()
        autoDownloadLibrary = defaults.bool(forKey: Key.autoDownloadLibrary)
        let savedWindow = defaults.object(forKey: Key.preloadWindow) as? Int ?? 5
        preloadWindow = Self.preloadChoices.contains(savedWindow) ? savedWindow : 5
        preloadWifiOnly = defaults.bool(forKey: Key.preloadWifiOnly)
        if !defaults.bool(forKey: Self.downloadLatestVersionSeeded) {
            defaults.set(true, forKey: Key.downloadLatestVersion)
            defaults.set(true, forKey: Self.downloadLatestVersionSeeded)
        }
        downloadLatestVersion = defaults.bool(forKey: Key.downloadLatestVersion)
        pinnedArtworkTrack = defaults.data(forKey: Key.pinnedArtworkTrack)
            .flatMap { try? JSONDecoder().decode(MediaItem.self, from: $0) }
    }
}
