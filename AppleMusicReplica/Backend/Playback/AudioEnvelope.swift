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
    /// 75th-percentile active broadband RMS before peak normalization (0...1), for Track Info specs.
    var rawRMS: Float = 0.16
    /// Peak absolute sample observed during decode (0...1), for Track Info specs.
    var rawPeak: Float = 0.95
    /// Downsampled 68-bar waveform profile (0.18...1.0) for the Now Playing waveform scrubber.
    var waveformBars: [Float] = []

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

}
