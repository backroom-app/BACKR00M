import AVFoundation
import Accelerate
import Foundation

enum SoundMatch {
    static let sampleRate: Double = 22050

    struct Audio: Sendable {
        let mid: [Float]
        let side: [Float]
        var seconds: Double { Double(mid.count) / SoundMatch.sampleRate }

        init(left: [Float], right: [Float]) {
            let count = min(left.count, right.count)
            var mid = [Float](repeating: 0, count: count)
            var side = [Float](repeating: 0, count: count)
            for i in 0..<count {
                mid[i] = (left[i] + right[i]) * 0.5
                side[i] = (left[i] - right[i]) * 0.5
            }
            self.mid = mid
            self.side = side
        }

        init(mid: [Float], side: [Float]) {
            self.mid = mid
            self.side = side
        }
    }

    struct Verdict: Equatable, Sendable {
        let differentShare: Double
        let sameLength: Bool
        let isSame: Bool
    }

    private static let frameSize = 2048
    private static let bandCount = 32
    private static let envelopeHop = 256
    private static let maxShiftSeconds: Double = 10
    private static let silentDB: Float = -120

    static func compare(_ a: Audio, _ b: Audio, titleIsNew: Bool = false) -> Verdict {
        let sameLength = abs(a.seconds - b.seconds) <= 2.5
        guard a.mid.count >= frameSize * 8, b.mid.count >= frameSize * 8 else {
            return Verdict(differentShare: 1, sameLength: sameLength, isSame: false)
        }
        let shift = bestShift(a.mid, b.mid)
        let midA = bands(a.mid, start: max(shift, 0))
        let midB = bands(b.mid, start: max(-shift, 0))
        let sideA = bands(a.side, start: max(shift, 0))
        let sideB = bands(b.side, start: max(-shift, 0))
        let frames = min(midA.count, midB.count)
        let gain = levelOffset(midA, midB, frames: frames)
        let loudest = max(loudestBand(midA), loudestBand(midB))

        var loud = 0
        var different = 0
        var midTone = ToneBalance()
        var sideTone = ToneBalance()
        for f in 0..<frames {
            let peak = max(midA[f].max() ?? silentDB, midB[f].max() ?? silentDB)
            guard peak > loudest - 50 else { continue }
            loud += 1
            if framesDiffer(midA[f], midB[f], gain: gain, floor: peak - 45) { different += 1 }
            midTone.add(midA[f], midB[f], gain: gain, floor: peak - 40)
            let sidePeak = max(sideA[f].max() ?? silentDB, sideB[f].max() ?? silentDB)
            if sidePeak > peak - 15 { sideTone.add(sideA[f], sideB[f], gain: gain, floor: sidePeak - 30) }
        }
        let onlyInOne = loudFrames(midA.dropFirst(frames), above: loudest - 50)
            + loudFrames(midB.dropFirst(frames), above: loudest - 50)
        let share = loud + onlyInOne == 0 ? 1 : Double(different + onlyInOne) / Double(loud + onlyInOne)
        let allowed = titleIsNew ? 0.001 : 0.004
        let sameTone = midTone.widestGap <= 1 && abs(sideTone.typicalGap) <= 1
        return Verdict(differentShare: share, sameLength: sameLength,
                       isSame: sameLength && sameTone && share <= allowed)
    }

    private struct ToneBalance {
        private var sum = [Float](repeating: 0, count: SoundMatch.bandCount)
        private var count = [Float](repeating: 0, count: SoundMatch.bandCount)

        mutating func add(_ a: [Float], _ b: [Float], gain: Float, floor: Float) {
            for k in 0..<SoundMatch.bandCount where a[k] > floor || b[k] + gain > floor {
                sum[k] += a[k] - (b[k] + gain)
                count[k] += 1
            }
        }

        var typicalGap: Float {
            let gaps = (0..<SoundMatch.bandCount).filter { count[$0] >= 20 }.map { sum[$0] / count[$0] }.sorted()
            return gaps.isEmpty ? 0 : gaps[gaps.count / 2]
        }

        var widestGap: Float {
            (0..<SoundMatch.bandCount).reduce(0) { gap, k in
                count[k] < 20 ? gap : max(gap, abs(sum[k] / count[k]))
            }
        }
    }

    private static func loudestBand(_ frames: [[Float]]) -> Float {
        frames.reduce(silentDB) { max($0, $1.max() ?? silentDB) }
    }

    private static func loudFrames(_ frames: ArraySlice<[Float]>, above floor: Float) -> Int {
        frames.filter { ($0.max() ?? silentDB) > floor }.count
    }

    private static func framesDiffer(_ a: [Float], _ b: [Float], gain: Float, floor: Float) -> Bool {
        var total: Float = 0
        var counted = 0
        var bigMisses = 0
        for k in 0..<bandCount where a[k] > floor || b[k] + gain > floor {
            let d = abs(a[k] - (b[k] + gain))
            total += d
            counted += 1
            if d > 6 { bigMisses += 1 }
        }
        guard counted > 0 else { return false }
        return total / Float(counted) > 1.5 || bigMisses >= 3
    }

    private static func levelOffset(_ a: [[Float]], _ b: [[Float]], frames: Int) -> Float {
        var diffs: [Float] = []
        diffs.reserveCapacity(frames * 4)
        for f in stride(from: 0, to: frames, by: 2) {
            let peak = max(a[f].max() ?? silentDB, b[f].max() ?? silentDB)
            for k in 0..<bandCount where a[f][k] > peak - 20 && b[f][k] > peak - 20 {
                diffs.append(a[f][k] - b[f][k])
            }
        }
        guard !diffs.isEmpty else { return 0 }
        diffs.sort()
        return diffs[diffs.count / 2]
    }

    static func bestShift(_ a: [Float], _ b: [Float]) -> Int {
        let ea = envelope(a), eb = envelope(b)
        let maxLag = Int(maxShiftSeconds * sampleRate) / envelopeHop
        var bestLag = 0
        var best = -Float.infinity
        for step in 0...(2 * maxLag) {
            let lag = step % 2 == 0 ? step / 2 : -(step + 1) / 2
            let startA = max(lag, 0), startB = max(-lag, 0)
            let n = min(ea.count - startA, eb.count - startB)
            guard n > 64 else { continue }
            let score = ea.withUnsafeBufferPointer { pa in
                eb.withUnsafeBufferPointer { pb in
                    likeness(UnsafeBufferPointer(rebasing: pa[startA..<startA + n]),
                             UnsafeBufferPointer(rebasing: pb[startB..<startB + n]))
                }
            }
            if score > best + 1e-4 { best = score; bestLag = lag }
        }
        return refine(a, b, coarse: bestLag * envelopeHop)
    }

    private static func likeness(_ x: UnsafeBufferPointer<Float>, _ y: UnsafeBufferPointer<Float>) -> Float {
        let n = Float(x.count)
        let mx = vDSP.mean(x), my = vDSP.mean(y)
        let cross = vDSP.dot(x, y) / n - mx * my
        let vx = vDSP.sumOfSquares(x) / n - mx * mx
        let vy = vDSP.sumOfSquares(y) / n - my * my
        guard vx > 0, vy > 0 else { return -1 }
        return cross / (vx * vy).squareRoot()
    }

    private static func envelope(_ x: [Float]) -> [Float] {
        let n = x.count / envelopeHop
        var out = [Float](repeating: 0, count: n)
        x.withUnsafeBufferPointer { p in
            for i in 0..<n {
                let rms = vDSP.rootMeanSquare(UnsafeBufferPointer(rebasing: p[i * envelopeHop..<(i + 1) * envelopeHop]))
                out[i] = log10(rms + 1e-4)
            }
        }
        return out
    }

    private static func refine(_ a: [Float], _ b: [Float], coarse: Int) -> Int {
        let span = Int(sampleRate * 4)
        let anchor = min(a.count, b.count) / 3
        var best = coarse
        var bestScore = -Float.infinity
        for shift in (coarse - envelopeHop)...(coarse + envelopeHop) {
            let startA = anchor + max(shift, 0), startB = anchor + max(-shift, 0)
            guard startA + span <= a.count, startB + span <= b.count else { continue }
            let score = a.withUnsafeBufferPointer { pa in
                b.withUnsafeBufferPointer { pb in
                    vDSP.dot(UnsafeBufferPointer(rebasing: pa[startA..<startA + span]),
                             UnsafeBufferPointer(rebasing: pb[startB..<startB + span]))
                }
            }
            if score > bestScore { bestScore = score; best = shift }
        }
        return best
    }

    private static let hann = vDSP.window(ofType: Float.self, usingSequence: .hanningDenormalized,
                                          count: frameSize, isHalfWindow: false)

    private static let bandEdges: [Int] = {
        let binHz = sampleRate / Double(frameSize)
        let low = 50.0, high = 10000.0
        return (0...bandCount).map { i in
            max(1, Int(low * pow(high / low, Double(i) / Double(bandCount)) / binHz))
        }
    }()

    private static func bands(_ x: [Float], start: Int) -> [[Float]] {
        guard let dft = vDSP.DFT(count: frameSize, direction: .forward, transformType: .complexReal, ofType: Float.self)
        else { return [] }
        let half = frameSize / 2
        let count = max((x.count - start) / frameSize, 0)
        var out: [[Float]] = []
        out.reserveCapacity(count)
        var real = [Float](repeating: 0, count: half), imag = real
        var outReal = real, outImag = real
        var power = [Float](repeating: 0, count: half)
        for f in 0..<count {
            let begin = start + f * frameSize
            let framed = vDSP.multiply(x[begin..<begin + frameSize], hann)
            for i in 0..<half { real[i] = framed[2 * i]; imag[i] = framed[2 * i + 1] }
            dft.transform(inputReal: real, inputImaginary: imag, outputReal: &outReal, outputImaginary: &outImag)
            for i in 0..<half { power[i] = outReal[i] * outReal[i] + outImag[i] * outImag[i] }
            var row = [Float](repeating: 0, count: bandCount)
            for k in 0..<bandCount {
                let lo = bandEdges[k], hi = max(bandEdges[k + 1], lo + 1)
                var sum: Float = 0
                for i in lo..<min(hi, half) { sum += power[i] }
                row[k] = 10 * log10(sum + 1e-12)
            }
            out.append(row)
        }
        return out
    }
}


extension SoundMatch {
    static func seconds(_ url: URL) async -> Double? {
        let asset = AVURLAsset(url: url, options: [AVURLAssetPreferPreciseDurationAndTimingKey: true])
        return try? await asset.load(.duration).seconds
    }

    static func load(_ url: URL) async -> Audio? {
        let asset = AVURLAsset(url: url)
        let bytes = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize
        guard let seconds = try? await asset.load(.duration).seconds,
              SoundMatchLimits.shouldDecode(seconds: seconds, bytes: bytes),
              let track = try? await asset.loadTracks(withMediaType: .audio).first,
              let reader = try? AVAssetReader(asset: asset) else { return nil }
        let output = AVAssetReaderTrackOutput(track: track, outputSettings: [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: sampleRate,
            AVNumberOfChannelsKey: 2,
            AVLinearPCMBitDepthKey: 32,
            AVLinearPCMIsFloatKey: true,
            AVLinearPCMIsNonInterleaved: false,
            AVLinearPCMIsBigEndianKey: false,
            AVSampleRateConverterAlgorithmKey: AVSampleRateConverterAlgorithm_Normal,
        ])
        guard reader.canAdd(output) else { return nil }
        reader.add(output)
        guard reader.startReading() else { return nil }
        let mostFrames = SoundMatchLimits.mostFrames(sampleRate: sampleRate)
        let expectedFrames = min(Int(seconds * sampleRate) + 1, mostFrames)
        var mid: [Float] = [], side: [Float] = []
        mid.reserveCapacity(expectedFrames)
        side.reserveCapacity(expectedFrames)
        while let sample = output.copyNextSampleBuffer() {
            guard let block = CMSampleBufferGetDataBuffer(sample) else { continue }
            let frames = CMBlockBufferGetDataLength(block) / 8
            guard frames > 0 else { continue }
            guard mid.count + frames <= mostFrames else {
                reader.cancelReading()
                return nil
            }
            var interleaved = [Float](repeating: 0, count: frames * 2)
            let copied = interleaved.withUnsafeMutableBytes {
                CMBlockBufferCopyDataBytes(block, atOffset: 0, dataLength: frames * 8, destination: $0.baseAddress!)
            }
            guard copied == noErr else { return nil }
            for i in 0..<frames {
                let left = interleaved[2 * i], right = interleaved[2 * i + 1]
                mid.append((left + right) * 0.5)
                side.append((left - right) * 0.5)
            }
        }
        guard reader.status == .completed, !mid.isEmpty else { return nil }
        return Audio(mid: mid, side: side)
    }
}
