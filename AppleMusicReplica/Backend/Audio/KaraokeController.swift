import AVFoundation
import Combine
import Foundation

/// The pure mic-slider mapping — the spoti.pw contract in one function:
///
/// - **Below the middle** (t ∈ [−1, 0)): karaoke. Vocals dip from full mix
///   down to the **20% floor** at the bottom (the spec's "from 20% to
///   100%"); instruments stay at 1.
/// - **The middle** (t = 0, snapped from |t| < 0.08): the original song —
///   both stems at 1.
/// - **Above the middle** (t ∈ (0, 1]): vocals only. Instruments fade 1 → 0;
///   vocals stay at 1.
///
/// Pure so the zones, the floor and the detent are unit-testable without a
/// mixer.
struct KaraokeGainMapping: Equatable {
    let vocalGain: Float
    let instrumentGain: Float

    static let vocalFloor: Float = 0.2 // spec: "from 20% to 100%"
    static let detentWidth: Double = 0.08

    static func snapped(value t: Double) -> Double {
        abs(t) < detentWidth ? 0 : max(-1, min(1, t))
    }

    static func gains(slider t: Double) -> KaraokeGainMapping {
        let v = snapped(value: t)
        if v < 0 {
            let vocal = Float(1.0 + Double(vocalFloor - 1.0) * -v) // t=-1 → floor, t=0 → 1
            return KaraokeGainMapping(vocalGain: vocal, instrumentGain: 1)
        }
        return KaraokeGainMapping(vocalGain: 1, instrumentGain: Float(1 - v))
    }
}

/// Session-level karaoke state: one controller behind the LyricsPane's mic
/// button. Activation switches playback into stem mode via the coordinator
/// (`setKaraokeActive`) — the AVPlayer path is untouched while idle, and
/// deactivation resumes it at the exact position the stems left off.
@MainActor
final class KaraokeController: ObservableObject {
    static let shared = KaraokeController()

    enum State: Equatable {
        case idle
        case preparing
        case active
    }

    @Published private(set) var state: State = .idle
    /// The mic slider, −1…+1 (see KaraokeGainMapping).
    @Published var sliderValue: Double = 0 {
        didSet { applyGains() }
    }
    /// Presentable failure notice ("Separation failed…", …). Self-clearing.
    @Published private(set) var notice: String?

    private var cancellables: [AnyCancellable] = []

    private init() {
        // Spatial voice follows the Mod Settings toggle live — including
        // mid-song (the mixer rebuilds its graph and keeps playing).
        cancellables.append(ModSettings.shared.$spatialVoice.dropFirst().sink { on in
            guard Self.shared.state == .active else { return }
            StemMixer.shared.setSpatialVoice(on)
        })
        // Karaoke switched off in settings while singing: drop out of stem
        // mode back to the original song.
        cancellables.append(ModSettings.shared.$karaokeEnabled.dropFirst().sink { on in
            if !on, Self.shared.state != .idle {
                Task { await Self.shared.deactivate() }
            }
        })
    }

    // MARK: Availability (the mic's greyed state + reason)

    func isAvailable(for track: MediaItem?) -> Bool {
        guard ModSettings.shared.karaokeEnabled, let track else { return false }
        return StemSeparator.canSeparate(track)
    }

    func availabilityReason(for track: MediaItem?) -> String? {
        if !ModSettings.shared.karaokeEnabled {
            return "Turn on Karaoke in Mod Settings."
        }
        guard let track else { return "Nothing is playing." }
        if StemSeparator.canSeparate(track) { return nil }
        return "Karaoke works on downloaded files — this track streams."
    }

    /// Tap the mic: activate when idle, back to the original when active.
    func toggle(for track: MediaItem?) {
        switch state {
        case .idle:
            Task { await activate(for: track) }
        case .active:
            Task { await deactivate() }
        case .preparing:
            break
        }
    }

    func activate(for track: MediaItem?) async {
        guard state == .idle, let track else { return }
        state = .preparing
        if let error = await MusicBackend.shared.player.setKaraokeActive(true, for: track) {
            notice = error
            state = .idle
            try? await Task.sleep(for: .seconds(4))
            notice = nil
            return
        }
        applyGains()
        state = .active
    }

    func deactivate() async {
        guard state != .idle else { return }
        _ = await MusicBackend.shared.player.setKaraokeActive(false, for: nil)
        sliderValue = 0
        state = .idle
    }

    /// The middle detent — the view haptic-triggers on this flipping.
    var isAtOriginalDetent: Bool {
        KaraokeGainMapping.snapped(value: sliderValue) == 0
    }

    private func applyGains() {
        let gains = KaraokeGainMapping.gains(slider: sliderValue)
        StemMixer.shared.vocalGain = gains.vocalGain
        StemMixer.shared.instrumentGain = gains.instrumentGain
    }
}
