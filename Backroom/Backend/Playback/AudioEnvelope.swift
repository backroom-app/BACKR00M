import AVFoundation

struct AudioEnvelope: Sendable {
    static let barCount = 68
    private static let barFloor: Float = 0.18

    let secondsPerSample: Double
    let low: [Float]
    let mid: [Float]
    let high: [Float]
    var rawRMS: Float = 0.16
    var rawPeak: Float = 0.95
    var waveformBars: [Float] = []
    var loudness: [Float] = []

    func powers(at t: Double) -> SIMD4<Float> {
        guard low.count > 0 else { return .zero }
        let idx = max(0, t / secondsPerSample)
        let last = low.count - 1
        let i0 = min(Int(idx), last)
        let i1 = min(i0 + 1, last)
        let f = Float(idx - Double(i0))
        @inline(__always) func lerp(_ a: [Float]) -> Float {
            a[i0] * (1 - f) + a[i1] * f
        }
        return SIMD4(lerp(low), lerp(mid), lerp(high), 0)
    }

    static func load(url: URL) async -> AudioEnvelope? {
        let file = try? url.resourceValues(forKeys: [.contentModificationDateKey, .fileSizeKey])
        let key = "\(url.path)|\(file?.contentModificationDate?.timeIntervalSince1970 ?? 0)|\(file?.fileSize ?? -1)"
        if let hit = cache.value(key) { return hit }
        guard let env = await Work.background(.utility, { decode(url: url) }) else { return nil }
        cache.put(env, for: key)
        return env
    }

    private static let cache = Shelf<String, AudioEnvelope>("AudioEnvelopes", limit: 512)

    private struct BandSplitter {
        private let lowCut: Float
        private let midCut: Float
        private let highCut: Float
        private var y1: Float = 0
        private var y2: Float = 0
        private var y3: Float = 0

        init(sampleRate: Double) {
            func coeff(_ fc: Double) -> Float {
                Float(exp(-2 * Double.pi * fc / sampleRate))
            }
            lowCut = coeff(120)
            midCut = coeff(500)
            highCut = coeff(2000)
        }

        mutating func split(_ v: Float) -> SIMD3<Float> {
            y1 = lowCut * y1 + (1 - lowCut) * v
            y2 = midCut * y2 + (1 - midCut) * y1
            y3 = highCut * y3 + (1 - highCut) * y2
            return SIMD3(y1, y2 - y1, y3 - y2)
        }
    }

    private struct HopLevels {
        var bands: [SIMD3<Float>] = []
        var full: [Float] = []
        private var bandSum = SIMD3<Double>()
        private var fullSum: Double = 0
        private var frames = 0
        private let hopFrames: Int

        init(hopFrames: Int) {
            self.hopFrames = hopFrames
        }

        mutating func add(_ band: SIMD3<Float>, full v: Float) {
            let squared = band * band
            bandSum += SIMD3(Double(squared.x), Double(squared.y), Double(squared.z))
            fullSum += Double(v * v)
            frames += 1
            guard frames >= hopFrames else { return }
            let k = Float(1.0 / sqrt(Double(frames)))
            bands.append(SIMD3(k * Float(bandSum.x).squareRoot(),
                               k * Float(bandSum.y).squareRoot(),
                               k * Float(bandSum.z).squareRoot()))
            full.append(k * Float(fullSum).squareRoot())
            bandSum = SIMD3()
            fullSum = 0
            frames = 0
        }
    }

    private static func decode(url: URL) -> AudioEnvelope? {
        guard let file = try? AVAudioFile(forReading: url) else { return nil }
        let sr = file.processingFormat.sampleRate
        guard sr > 0 else { return nil }
        let hopSeconds = 0.1
        var splitter = BandSplitter(sampleRate: sr)
        var hops = HopLevels(hopFrames: Int(sr * hopSeconds))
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
            let scale = 1.0 / Float(chCount)
            for i in 0..<frames {
                var v: Float = 0
                for c in 0..<chCount { v += ch[c][i] }
                v *= scale
                let av = abs(v)
                if av > peakAbs { peakAbs = av }
                hops.add(splitter.split(v), full: v)
            }
            if frames < chunkFrames { break }
        }
        guard hops.bands.count > 0 else { return nil }
        func norm(_ a: [Float]) -> [Float] {
            guard let mx = a.max(), mx > 0.0001 else { return a }
            let k = 1.0 / mx
            return a.map { $0 * k }
        }
        let activeRMS = hops.full.filter { $0 > 0.005 }.sorted()
        let p75RMS: Float = activeRMS.isEmpty
            ? 0.16
            : activeRMS[min(activeRMS.count - 1, (activeRMS.count * 3) / 4)]
        return AudioEnvelope(secondsPerSample: hopSeconds,
                             low: norm(hops.bands.map(\.x)),
                             mid: norm(hops.bands.map(\.y)),
                             high: norm(hops.bands.map(\.z)),
                             rawRMS: p75RMS, rawPeak: max(peakAbs, 0.01),
                             waveformBars: scrubberBars(from: hops.full),
                             loudness: norm(hops.full))
    }

    static func scrubberBars(from energy: [Float]) -> [Float] {
        let count = barCount
        guard !energy.isEmpty else {
            return Array(repeating: 0.35, count: count)
        }
        var raw: [Float] = []
        raw.reserveCapacity(count)
        let n = energy.count
        for i in 0..<count {
            let start = (i * n) / count
            let end = max(start + 1, ((i + 1) * n) / count)
            let slice = energy[start..<end]
            let avg = slice.reduce(0, +) / Float(slice.count)
            raw.append(sqrt(max(avg, 0)))
        }
        let peak = max(raw.max() ?? 1, 0.001)
        return raw.map { barFloor + (1 - barFloor) * ($0 / peak) }
    }

    static func syntheticBars(seed: String) -> [Float] {
        let count = barCount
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
            let env = Float(sin(Double(i) / Double(count - 1) * Double.pi))
            out.append(0.22 + (0.35 + 0.43 * env) * unit)
        }
        return out
    }
}
