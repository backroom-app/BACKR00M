import AVFoundation
import Foundation

/// Stem playback engine (karaoke / vocals-only / spatial voice).
///
/// Graph: two AVAudioPlayerNodes — vocals and instruments — into the engine.
/// Spatial voice routes VOCALS through an AVAudioEnvironmentNode pinned
/// front-center (a point source that head tracking keeps in place as you
/// turn — the Sing behavior); instruments bypass the environment so their
/// original stereo image stays spread "all around you". Spatial off: both
/// nodes mix direct (bit-plain stereo).
///
/// Timeline authority stays `PlaybackClock` — the coordinator's tick copies
/// `currentTime` into it exactly as it does for AVPlayer. A seek restarts
/// both nodes at the target frame via `scheduleSegment`. Crossfade/overlap is
/// BYPASSED in stem mode (the overlap machinery is AVPlayer-only); the
/// natural end fires `onEnded` once both nodes finish, which the coordinator
/// routes into its normal advance path.
@MainActor
final class StemMixer {
    static let shared = StemMixer()

    private let engine = AVAudioEngine()
    private let vocalsNode = AVAudioPlayerNode()
    private let instrumentsNode = AVAudioPlayerNode()
    private let environment = AVAudioEnvironmentNode()

    private var vocalsFile: AVAudioFile?
    private var instrumentsFile: AVAudioFile?
    private var sampleRate: Double = 40000
    private(set) var trackID: String?
    private(set) var duration: TimeInterval = 0
    /// Whether the engine currently owns playback (coordinator branches on this).
    private(set) var isActive = false
    private var completionsPending = 0
    private var wasPlaying = false

    /// Both stems finished (or were seeked away) — coordinator advances.
    var onEnded: (() -> Void)?

    // MARK: Gains (the mic slider's outputs)

    var vocalGain: Float = 1 {
        didSet { applyGains() }
    }
    var instrumentGain: Float = 1 {
        didSet { applyGains() }
    }
    /// Master loudness fallback when the system volume slider is unavailable
    /// (mirrors the coordinator's AVPlayer volume semantics).
    var masterVolume: Float = 1 {
        didSet { applyGains() }
    }
    private var masterScale: Float {
        SystemVolume.isAvailable ? 1 : masterVolume
    }

    // FIX(karaoke-bass): the two stems are complementary halves of ONE
    // master — at the "original" detent both play at gain 1 and SUM to ~+6 dB
    // over the source, and the low end (bass lives center-channel) doubles
    // hardest — so the mix clipped and blasted. Sum-compensation keeps the
    // pair's total at 1.0: center = 0.5/0.5 (mono-summed ≈ source loudness),
    // karaoke and vocals-only zones still hit their mapped levels with the
    // perceived volume staying constant across the whole slider travel.
    private var sumCompensation: Float {
        let sum = vocalGain + instrumentGain
        return sum > 1 ? 1 / sum : 1
    }
    private var effectiveVocalGain: Float { vocalGain * sumCompensation }
    private var effectiveInstrumentGain: Float { instrumentGain * sumCompensation }

    private func applyGains() {
        vocalsNode.volume = masterScale * effectiveVocalGain
        instrumentsNode.volume = masterScale * effectiveInstrumentGain
    }

    /// Routed through the environment node when true (see setSpatialVoice).
    var spatialVoice: Bool = false

    /// Spatial toggle on a LIVE engine: rebuild the graph (vocals re-route
    /// through/around the environment node) and reschedule at the current
    /// position so playback continues seamlessly.
    func setSpatialVoice(_ enabled: Bool) {
        guard enabled != spatialVoice else { return }
        spatialVoice = enabled
        guard isActive, let trackID else { return }
        let resume = wasPlaying
        let at = currentTime
        vocalsNode.stop()
        instrumentsNode.stop()
        buildGraph()
        scheduleSegments(from: at)
        engine.prepare()
        if (try? engine.start()) == nil { isActive = false; return }
        if resume { play() }
    }

    private init() {}

    // MARK: Prepare / transport

    /// Load a track's separated stems, build the graph, schedule from
    /// `startTime` and hold. Returns false when stems don't exist (the
    /// coordinator falls back to the AVPlayer path — never silence).
    func prepare(trackID: String, startTime: TimeInterval = 0) async -> Bool {
        guard StemSeparator.hasStems(forTrackID: trackID) else { return false }
        let vURL = StemSeparator.vocalsURL(forTrackID: trackID)
        let iURL = StemSeparator.instrumentsURL(forTrackID: trackID)
        guard let vFile = try? AVAudioFile(forReading: vURL),
              let iFile = try? AVAudioFile(forReading: iURL) else { return false }
        stopEngine()
        vocalsFile = vFile
        instrumentsFile = iFile
        self.trackID = trackID
        sampleRate = vFile.processingFormat.sampleRate
        duration = Double(max(vFile.length, iFile.length)) / sampleRate

        buildGraph()
        scheduleSegments(from: startTime)
        engine.prepare()
        guard (try? engine.start()) != nil else { return false }
        isActive = true
        return true
    }

    /// Wire the graph for the current `spatialVoice` state. The instruments
    /// node ALWAYS goes straight to the mixer (stereo width = "all around");
    /// only the vocals route through the environment when spatial is on.
    private func buildGraph() {
        engine.detach(vocalsNode)
        engine.detach(instrumentsNode)
        engine.detach(environment)
        engine.attach(vocalsNode)
        engine.attach(instrumentsNode)
        let format = vocalsFile?.processingFormat
        if spatialVoice {
            engine.attach(environment)
            // Vocal point source front-center: x=0, y=0, z=-1 (z negative =
            // in front of the listener). Close distance, no attenuation
            // shaping — the pin is the whole effect.
            environment.listenerPosition = AVAudio3DPoint(x: 0, y: 0, z: 0)
            environment.renderingAlgorithm = .auto
            engine.connect(vocalsNode, to: environment, format: format)
            engine.connect(environment, to: engine.mainMixerNode, format: format)
            vocalsNode.position = AVAudio3DPoint(x: 0, y: 0, z: -1)
            engine.connect(instrumentsNode, to: engine.mainMixerNode, format: instrumentsFile?.processingFormat)
        } else {
            engine.connect(vocalsNode, to: engine.mainMixerNode, format: format)
            engine.connect(instrumentsNode, to: engine.mainMixerNode, format: instrumentsFile?.processingFormat)
        }
        vocalsNode.volume = masterScale * effectiveVocalGain
        instrumentsNode.volume = masterScale * effectiveInstrumentGain
    }

    /// (Re)schedule both nodes from a frame offset. Completion callbacks
    /// count down to a single `onEnded` (both stems must finish — the DSP
    /// pair is length-identical, but the count guards any drift).
    private func scheduleSegments(from startTime: TimeInterval) {
        completionsPending = 2
        segmentOffset = max(0, startTime)
        let startFrame = AVAudioFramePosition(segmentOffset * sampleRate)
        for (node, file) in [(vocalsNode, vocalsFile!), (instrumentsNode, instrumentsFile!)] {
            let frames = AVAudioFrameCount(file.length - startFrame)
            guard frames > 0 else {
                completionsPending -= 1
                continue
            }
            node.scheduleSegment(file,
                                 startingFrame: startFrame,
                                 frameCount: frames,
                                 at: nil,
                                 completionCallbackType: .dataPlayedBack) { [weak self] _ in
                Task { @MainActor in
                    guard let self, self.isActive, self.completionsPending > 0 else { return }
                    self.completionsPending -= 1
                    if self.completionsPending == 0 {
                        self.onEnded?()
                    }
                }
            }
        }
        wasPlaying = false
    }

    func play() {
        guard isActive else { return }
        if !engine.isRunning { try? engine.start() }
        vocalsNode.play()
        instrumentsNode.play()
        wasPlaying = true
    }

    func pause() {
        guard isActive else { return }
        vocalsNode.pause()
        instrumentsNode.pause()
        wasPlaying = false
    }

    /// Seek: tear down scheduled segments, reschedule at the target, restore
    /// the playing state.
    func seek(to time: TimeInterval) {
        guard isActive else { return }
        let clamped = max(0, min(time, duration))
        let resume = wasPlaying
        vocalsNode.stop()
        instrumentsNode.stop()
        scheduleSegments(from: clamped)
        if resume { play() }
    }

    /// Full stop: engine down, files released, inactive (the coordinator's
    /// cut-path owns playback again).
    func stop() {
        stopEngine()
        isActive = false
        trackID = nil
        vocalsFile = nil
        instrumentsFile = nil
        duration = 0
        completionsPending = 0
    }

    private func stopEngine() {
        vocalsNode.stop()
        instrumentsNode.stop()
        engine.stop()
        vocalsNode.reset()
        instrumentsNode.reset()
    }

    /// Current position in seconds, read from the vocals node's sample clock
    /// while playing; the last known offset while paused.
    var currentTime: TimeInterval {
        guard isActive,
              let renderTime = vocalsNode.lastRenderTime,
              let nodeTime = vocalsNode.playerTime(forNodeTime: renderTime) else {
            return lastKnownTime
        }
        lastKnownTime = segmentOffset + Double(nodeTime.sampleTime) / sampleRate
        return lastKnownTime
    }
    private var lastKnownTime: TimeInterval = 0
    private var segmentOffset: TimeInterval = 0
}
