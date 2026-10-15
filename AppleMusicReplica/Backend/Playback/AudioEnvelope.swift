import AVFoundation
import Accelerate
import MediaToolbox

/// Real band-energy envelope extracted from the track's audio file itself.
///
/// Drives the DECODED audio behaviors of Apple's backdrop engine (see
/// re/SHADER_DECODED.md): the rotation pulse `1 + 0.35 * mix(sx, sy, 0.1)^2`
/// and the saturation boost `0.17 * spectrum.z`. Apple feeds these from
/// MPCAudioSpectrumObserver; AVPlayer has no output tap, so we extract the
/// envelope from the file directly (same source the player reads) and sample
/// it at the playhead — real track dynamics, no synthesized oscillators.
///
/// DSP: mono mixdown -> three one-pole lowpasses (120 / 500 / 2000 Hz ladder)
/// -> low / mid / high band signals -> RMS per 0.1s hop -> peak-normalized.
struct AudioEnvelope: @unchecked Sendable {
    /// Seconds per envelope sample.
    let hop: Double
    let low: [Float]
    let mid: [Float]
    let high: [Float]
    /// 75th-percentile active broadband RMS before peak normalization (0...1),
    /// used by loudness normalization to balance quiet leaks/demos and loud masters.
    var rawRMS: Float = 0.16
    /// Peak absolute sample observed during decode (0...1), for Track Info specs.
    var rawPeak: Float = 0.95
    /// Downsampled 68-bar waveform profile (0.18...1.0) for the Now Playing waveform scrubber.
    var waveformBars: [Float] = []

    /// Recommended linear gain multiplier for loudness normalization toward -16 dBFS (0.16 RMS).
    var recommendedGain: Float {
        let target: Float = 0.16
        let safeRMS = max(rawRMS, 0.025)
        return min(max(target / safeRMS, 0.35), 2.2)
    }

    /// SIMD4(x, y, z, w) at playback time `t` (seconds), linearly interpolated.
    /// Mapping (Apple's band mapping is not decodable): x = low, y = mid,
    /// z = high. mix(x, y, 0.1) is bass-dominant -> the pulse rides the beat;
    /// z drives the subtle saturation lift.
    func powers(at t: Double) -> SIMD4<Float> {
        guard low.count > 0 else { return .zero }
        let idx = max(0, t / hop)
        let last = low.count - 1
        let i0 = min(Int(idx), last)
        let i1 = min(i0 + 1, last)
        let f = Float(idx - Double(i0))
        @inline(__always) func lerp(_ a: [Float]) -> Float {
            a[i0] * (1 - f) + a[i1] * f
        }
        return SIMD4(lerp(low), lerp(mid), lerp(high), 0)
    }

    // MARK: Load + cache

    static func load(url: URL) async -> AudioEnvelope? {
        await Task.detached(priority: .utility) { loadSync(url: url) }.value
    }

    private static let cacheLock = NSLock()
    nonisolated(unsafe) private static var cache: [URL: AudioEnvelope] = [:]

    private static func loadSync(url: URL) -> AudioEnvelope? {
        cacheLock.lock()
        if let hit = cache[url] {
            cacheLock.unlock()
            return hit
        }
        cacheLock.unlock()
        guard let env = decode(url: url) else { return nil }
        cacheLock.lock()
        cache[url] = env
        cacheLock.unlock()
        return env
    }

    private static func decode(url: URL) -> AudioEnvelope? {
        guard let file = try? AVAudioFile(forReading: url) else { return nil }
        let sr = file.processingFormat.sampleRate
        guard sr > 0 else { return nil }
        let hopSeconds = 0.1
        let hopFrames = Int(sr * hopSeconds)
        func coeff(_ fc: Double) -> Float {
            Float(exp(-2 * Double.pi * fc / sr))
        }
        let c1 = coeff(120), c2 = coeff(500), c3 = coeff(2000)
        var y1: Float = 0, y2: Float = 0, y3: Float = 0
        var lArr: [Float] = [], mArr: [Float] = [], hArr: [Float] = []
        var fullRMSArr: [Float] = []
        var accL: Double = 0, accM: Double = 0, accH: Double = 0, accFull: Double = 0
        var hopN = 0
        var peakAbs: Float = 0

        let chunkFrames: AVAudioFrameCount = 32768
        guard let buf = AVAudioPCMBuffer(pcmFormat: file.processingFormat,
                                         frameCapacity: chunkFrames) else { return nil }
        while true {
            do { try file.read(into: buf, frameCount: chunkFrames) } catch { break }
            let frames = Int(buf.frameLength)
            if frames == 0 { break }
            guard let ch = buf.floatChannelData else { break }
            let chCount = Int(buf.format.channelCount)
            let scale = 1.0 / Float(max(chCount, 1))
            for i in 0..<frames {
                var v: Float = 0
                for c in 0..<chCount { v += ch[c][i] }
                v *= scale
                let av = abs(v)
                if av > peakAbs { peakAbs = av }
                y1 = c1 * y1 + (1 - c1) * v
                y2 = c2 * y2 + (1 - c2) * y1
                y3 = c3 * y3 + (1 - c3) * y2
                accL += Double(y1 * y1)
                accM += Double((y2 - y1) * (y2 - y1))
                accH += Double((y3 - y2) * (y3 - y2))
                accFull += Double(v * v)
                hopN += 1
                if hopN >= hopFrames {
                    let k = Float(1.0 / sqrt(Double(max(hopN, 1))))
                    lArr.append(k * Float(accL).squareRoot())
                    mArr.append(k * Float(accM).squareRoot())
                    hArr.append(k * Float(accH).squareRoot())
                    fullRMSArr.append(k * Float(accFull).squareRoot())
                    accL = 0; accM = 0; accH = 0; accFull = 0; hopN = 0
                }
            }
            if frames < chunkFrames { break }
        }
        guard lArr.count > 0 else { return nil }
        func norm(_ a: [Float]) -> [Float] {
            guard let mx = a.max(), mx > 0.0001 else { return a }
            let k = 1.0 / mx
            return a.map { min($0 * k, 1.2) }
        }
        let activeRMS = fullRMSArr.filter { $0 > 0.005 }.sorted()
        let p75RMS: Float = activeRMS.isEmpty
            ? 0.16
            : activeRMS[min(activeRMS.count - 1, (activeRMS.count * 3) / 4)]
        let bars = Self.buildBars(from: fullRMSArr, count: 68)
        return AudioEnvelope(hop: hopSeconds,
                             low: norm(lArr), mid: norm(mArr), high: norm(hArr),
                             rawRMS: p75RMS, rawPeak: max(peakAbs, 0.01), waveformBars: bars)
    }

    /// Downsamples arbitrary-length hop energy into `count` visual bars in `0.18...1.0`.
    static func buildBars(from energy: [Float], count: Int = 68) -> [Float] {
        guard !energy.isEmpty, count > 0 else {
            return Array(repeating: 0.35, count: max(count, 1))
        }
        var raw: [Float] = []
        raw.reserveCapacity(count)
        let n = energy.count
        for i in 0..<count {
            let start = (i * n) / count
            let end = max(start + 1, ((i + 1) * n) / count)
            let slice = energy[min(start, n - 1)..<min(end, n)]
            let avg = slice.reduce(0, +) / Float(max(slice.count, 1))
            raw.append(sqrt(max(avg, 0)))
        }
        let peak = max(raw.max() ?? 1, 0.001)
        return raw.map { min(max(0.18 + 0.82 * ($0 / peak), 0.18), 1.0) }
    }

    /// Deterministic fallback waveform for streaming tracks without a local file URL.
    static func syntheticBars(seed: String, count: Int = 68) -> [Float] {
        var hash: UInt64 = 1469598103934665603
        for byte in seed.utf8 {
            hash ^= UInt64(byte)
            hash &*= 1099511628211
        }
        var out: [Float] = []
        out.reserveCapacity(count)
        for i in 0..<count {
            hash ^= UInt64(i &+ 1) &* 0x9E3779B97F4A7C15
            hash = (hash << 13) | (hash >> 51)
            let unit = Float(hash % 1000) / 1000.0
            let env = Float(sin(Double(i) / Double(max(count - 1, 1)) * Double.pi))
            let val = 0.22 + (0.35 + 0.43 * env) * unit
            out.append(min(max(val, 0.18), 1.0))
        }
        return out
    }

    // MARK: - Loudness Normalization AudioMix (AVPlayerItem)

    private final class GainTapContext: @unchecked Sendable {
        let gain: Float
        var isFloat32 = false
        init(gain: Float) { self.gain = gain }
    }

    /// Builds an `AVAudioMix` applying `gain` to `asset`'s audio track.
    /// Uses `setVolume` for attenuation (`<= 1.0`) and `MTAudioProcessingTap`
    /// with a soft-clipping `tanh` ceiling for amplification (`> 1.0`).
    static func makeLoudnessAudioMix(for asset: AVAsset, gain: Float) async -> AVAudioMix? {
        guard abs(gain - 1.0) > 0.03 else { return nil }
        guard let audioTrack = (try? await asset.loadTracks(withMediaType: .audio))?.first else {
            return nil
        }
        let params = AVMutableAudioMixInputParameters(track: audioTrack)
        if gain <= 1.0 {
            params.setVolume(max(0.1, gain), at: .zero)
        } else {
            let clampedGain = min(gain, 2.2)
            let ctx = Unmanaged.passRetained(GainTapContext(gain: clampedGain)).toOpaque()
            var callbacks = MTAudioProcessingTapCallbacks(
                version: kMTAudioProcessingTapCallbacksVersion_0,
                clientInfo: ctx,
                init: { _, clientInfo, tapStorageOut in
                    tapStorageOut.pointee = clientInfo
                },
                finalize: { tap in
                    let storage = MTAudioProcessingTapGetStorage(tap)
                    Unmanaged<GainTapContext>.fromOpaque(storage).release()
                },
                prepare: { tap, _, processingFormat in
                    let storage = MTAudioProcessingTapGetStorage(tap)
                    let c = Unmanaged<GainTapContext>.fromOpaque(storage).takeUnretainedValue()
                    let fmt = processingFormat.pointee
                    c.isFloat32 = (fmt.mFormatID == kAudioFormatLinearPCM)
                        && ((fmt.mFormatFlags & kAudioFormatFlagIsFloat) != 0)
                        && (fmt.mBitsPerChannel == 32)
                },
                unprepare: { _ in },
                process: { tap, numberFrames, _, bufferListInOut, numberFramesOut, flagsOut in
                    let status = MTAudioProcessingTapGetSourceAudio(
                        tap, numberFrames, bufferListInOut, flagsOut, nil, numberFramesOut)
                    guard status == noErr else { return }
                    let storage = MTAudioProcessingTapGetStorage(tap)
                    let c = Unmanaged<GainTapContext>.fromOpaque(storage).takeUnretainedValue()
                    guard c.isFloat32 else { return }
                    let g = c.gain
                    let buffers = UnsafeMutableAudioBufferListPointer(bufferListInOut)
                    for buf in buffers {
                        guard let data = buf.mData else { continue }
                        let count = Int(buf.mDataByteSize) / MemoryLayout<Float>.size
                        let samples = data.assumingMemoryBound(to: Float.self)
                        for i in 0..<count {
                            let x = samples[i] * g
                            if x > 0.95 {
                                samples[i] = 0.95 + 0.05 * tanh((x - 0.95) / 0.05)
                            } else if x < -0.95 {
                                samples[i] = -0.95 + 0.05 * tanh((x + 0.95) / 0.05)
                            } else {
                                samples[i] = x
                            }
                        }
                    }
                }
            )
            var tap: MTAudioProcessingTap?
            if MTAudioProcessingTapCreate(
                kCFAllocatorDefault, &callbacks,
                kMTAudioProcessingTapCreationFlag_PreEffects, &tap
            ) == noErr, let tap {
                params.audioTapProcessor = tap
            } else {
                Unmanaged<GainTapContext>.fromOpaque(ctx).release()
            }
        }
        let mix = AVMutableAudioMix()
        mix.inputParameters = [params]
        return mix
    }
}
