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
        static let karaoke = "AMRModKaraokeEnabled"
        static let spatialVoice = "AMRModSpatialVoice"
        static let lockScreenLyrics = "AMRModLockScreenLyrics"
        static let artistLogos = "AMRModArtistLogos"
        static let karaokeTier = "AMRModKaraokeTier" // "dsp" | "model"
        static let pinAnimatedArtwork = "AMRModPinAnimatedArtwork"
    }

    /// Master gate for stem playback. Off = the untouched AVPlayer path
    /// (this is the A/B boundary for the audio engine — nothing behind the
    /// recorded verdicts is reachable while this is off).
    @Published var karaokeEnabled: Bool {
        didSet { defaults.set(karaokeEnabled, forKey: Key.karaoke) }
    }
    /// Sing: instruments around the listener, voice pinned front-center
    /// (StemMixer's AVAudioEnvironmentNode routing). Needs karaoke + stems.
    @Published var spatialVoice: Bool {
        didSet { defaults.set(spatialVoice, forKey: Key.spatialVoice) }
    }
    /// Current lyric line as lock-screen animated artwork.
    @Published var lockScreenLyrics: Bool {
        didSet { defaults.set(lockScreenLyrics, forKey: Key.lockScreenLyrics) }
    }
    /// Artist-page text logos replace the plain name on artist pages.
    @Published var artistLogos: Bool {
        didSet { defaults.set(artistLogos, forKey: Key.artistLogos) }
    }
    /// Vocal separation tier: "dsp" = built-in STFT center-cancel (no
    /// download), "model" = the ~470 MB CoreML separation model.
    @Published var karaokeTier: String {
        didSet { defaults.set(karaokeTier, forKey: Key.karaokeTier) }
    }
    /// Keep ONE animated lock-screen artwork once resolved: other tracks
    /// never swap it out (and it survives relaunches via the motion cache).
    /// Owner request — the Drake motion cover should always be visible.
    @Published var pinAnimatedArtwork: Bool {
        didSet { defaults.set(pinAnimatedArtwork, forKey: Key.pinAnimatedArtwork) }
    }

    private let defaults = UserDefaults.standard

    private init() {
        karaokeEnabled = defaults.bool(forKey: Key.karaoke)
        spatialVoice = defaults.bool(forKey: Key.spatialVoice)
        lockScreenLyrics = defaults.bool(forKey: Key.lockScreenLyrics)
        artistLogos = defaults.bool(forKey: Key.artistLogos)
        let tier = defaults.string(forKey: Key.karaokeTier)
        karaokeTier = (tier == "model") ? "model" : "dsp"
        // Default ON: the owner asked for a persistent motion cover.
        pinAnimatedArtwork = defaults.object(forKey: Key.pinAnimatedArtwork) == nil
            ? true
            : defaults.bool(forKey: Key.pinAnimatedArtwork)
    }
}
