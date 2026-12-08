import UIKit
import MetalKit

extension BackdropRenderer {
    /// ROUND 42N: every probe line ALSO lands in a file in the app container, so
    /// a measurement no longer needs a `--console` launch. That mattered: a
    /// console launch holds the process open and the app is terminated when the
    /// CLI dies, which is how the phone ended up on a black screen mid-sweep.
    private static let probeLogFile = FileManager.default
        .urls(for: .documentDirectory, in: .userDomainMask).first?
        .appendingPathComponent("amr-probe.log")
    private static func appendProbeLine(_ s: String) {
        guard let f = probeLogFile else { return }
        let data = Data((s + "\n").utf8)
        if let h = try? FileHandle(forWritingTo: f) {
            defer { try? h.close() }
            _ = try? h.seekToEnd()
            try? h.write(contentsOf: data)
        } else {
            try? data.write(to: f)
        }
    }

    /// HSV <-> RGB helpers, used only to grade a dominant colour into distinct
    /// palette slots when hue bucketing yields fewer than six. h/s/v are
    /// 0...1; h is a fraction of a full turn (so 0 == red).
    nonisolated static func rgbToHSV(_ c: SIMD4<Float>) -> (x: Double, y: Double, z: Double) {
        let r = Double(c.x), g = Double(c.y), b = Double(c.z)
        let mx = max(r, max(g, b)), mn = min(r, min(g, b))
        let d = mx - mn
        var h = 0.0
        if d > 1e-6 {
            if mx == r { h = ((g - b) / d).truncatingRemainder(dividingBy: 6) }
            else if mx == g { h = (b - r) / d + 2 }
            else { h = (r - g) / d + 4 }
            if h < 0 { h += 6 }
            h /= 6
        }
        return (h, mx <= 1e-6 ? 0 : d / mx, mx)
    }

    nonisolated static func hsvToRGB(h: Double, s: Double, v: Double) -> SIMD3<Float> {
        if s <= 1e-6 { return SIMD3<Float>(Float(v), Float(v), Float(v)) }
        let hp = (h - h.rounded(.toNearestOrEven)) * 6.0
        let i = Int(hp.rounded(.down))
        let f = hp - Double(i)
        let p = v * (1 - s)
        let q = v * (1 - s * f)
        let t = v * (1 - s * (1 - f))
        switch (i % 6 + 6) % 6 {
        case 0: return SIMD3<Float>(Float(v), Float(t), Float(p))
        case 1: return SIMD3<Float>(Float(q), Float(v), Float(p))
        case 2: return SIMD3<Float>(Float(p), Float(v), Float(t))
        case 3: return SIMD3<Float>(Float(p), Float(q), Float(v))
        case 4: return SIMD3<Float>(Float(t), Float(p), Float(v))
        default: return SIMD3<Float>(Float(v), Float(p), Float(q))
        }
    }

    /// Panache palette0-5: the schema feeds SIX palette colours to the blob/gradient
    /// layers (Music names: colorPalette / PaletteWash / setBackgroundConfiguration:).
    /// Extraction: k-means-ish bucket pick — dominant colours by chroma-weighted
    /// count in hue buckets, deduped. Order = descending significance. This mirrors
    /// what the palette NAMES imply (an ordered palette), exact reference method unknown
    /// (flagged). Stage 2 uses all six; stage 1 uses 0-3 for the gradient corners.
    // ROUND 43 DECODED — Artwork Luminance Analysis (MediaCoreUI FUN_1c5adf710):
    // L = mean over 16 samples of sqrt(0.299*r^2 + 0.587*g^2 + 0.114*b^2) with
    // channels /255; driver = max(0, |L - 0.65| - 0.05) (dead band [0.6, 0.7]).
    // Sample count DECODED (16, unrolled IR); positions ASSUMED 4x4 grid at
    // (1,3,5,7)/8 fractions — sampler closure not yet decoded.
    nonisolated(unsafe) static var decodedLuma: Float = 0
    nonisolated(unsafe) static var decodedLumDriver: Float = 0

    nonisolated static func computeDecodedLuminance(pixels: [UInt8], w: Int, h: Int) {
        var sum: Double = 0
        for gy in 0..<4 {
            for gx in 0..<4 {
                let x = min(w - 1, (2 * gx + 1) * w / 8)
                let y = min(h - 1, (2 * gy + 1) * h / 8)
                let i = (y * w + x) * 4
                let r = Double(pixels[i]) / 255, g = Double(pixels[i+1]) / 255, b = Double(pixels[i+2]) / 255
                sum += (0.299 * r * r + 0.587 * g * g + 0.114 * b * b).squareRoot()
            }
        }
        let l = Float(sum / 16)
        decodedLuma = l
        decodedLumDriver = max(0, abs(l - 0.65) - 0.05)
    }

    /// ROUND 46: read back the VISIBLE backdrop pass and log the five band means.
    ///
    /// This is the measurement that actually counts. The visible backdrop is the
    /// `backdropFragment` pass with the same two pass-1 targets and the same
    /// uniform block, so this reads precisely what the phone shows — no status
    /// bar, no Now Playing UI, no video compression in the number.
    ///
    /// Band fractions MUST match `BANDS` in reverse/measure_apple_backdrop.py.
    /// They are duplicated rather than shared because that script is ground truth
    /// and must stay runnable with no app in the loop; reverse/live_probe_check.py
    /// is what asserts the two still agree.
    nonisolated static func reportLiveProbe(texture: MTLTexture, width: Int, height: Int) {
        let bands: [(Float, Float)] = [(0.06, 0.20), (0.20, 0.40), (0.46, 0.62),
                                       (0.66, 0.82), (0.86, 0.99)]
        let bpr = width * 4
        var px = [UInt8](repeating: 0, count: bpr * height)
        texture.getBytes(&px, bytesPerRow: bpr,
                         from: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0)
        var out: [String] = []
        for (t0, t1) in bands {
            let y0 = max(0, min(height - 1, Int(t0 * Float(height))))
            let y1 = max(y0 + 1, min(height, Int(t1 * Float(height))))
            var rs = 0.0, gs = 0.0, bs = 0.0
            var n = 0.0
            for y in y0..<y1 {
                for x in 0..<width {
                    let o = y * bpr + x * 4
                    // .bgra8Unorm -> B, G, R, A byte order
                    bs += Double(px[o]); gs += Double(px[o + 1]); rs += Double(px[o + 2])
                    n += 1
                }
            }
            if n > 0 {
                out.append(String(format: "%.3f/%.3f/%.3f", rs / n / 255, gs / n / 255, bs / n / 255))
            }
        }
        print("[BD-LIVE-PROBE] bands=" + out.joined(separator: " "))
    }

    /// Probe readback + logging, hoisted out of the render closure (the closure
    /// body was too big for the type-checker; also keeps render path lean).
    nonisolated static func reportProbe(probe: MTLTexture, ovrSig: String, dom: SIMD4<Float>, coverSat: Float, flip: Bool) {
        var pb = [UInt8](repeating: 0, count: 64 * 64 * 4)
        probe.getBytes(&pb, bytesPerRow: 64 * 4, from: MTLRegionMake2D(0, 0, 64, 64), mipmapLevel: 0)
        var rs = 0.0, gs = 0.0, bs = 0.0, asum = 0.0
        var bandSum = [Double](repeating: 0, count: 24)
        var nonBlack = 0
        for i in 0..<(64 * 64) {
            let o = i * 4
            let b = Double(pb[o]), g = Double(pb[o + 1]), r = Double(pb[o + 2]), a = Double(pb[o + 3])
            rs += r; gs += g; bs += b; asum += a
            let band = (i / 64) / 8
            bandSum[band * 3] += r
            bandSum[band * 3 + 1] += g
            bandSum[band * 3 + 2] += b
            if r + g + b > 12 { nonBlack += 1 }
        }
        let n = Double(64 * 64)
        let bn = Double(8 * 64) * 255
        var bandMeans = [Double](repeating: 0, count: 8)
        for bi in 0..<8 {
            let sum = bandSum[bi * 3] + bandSum[bi * 3 + 1] + bandSum[bi * 3 + 2]
            bandMeans[bi] = sum / (3 * bn) * 255
        }
        let profile = bandMeans.map { String(format: "%.2f", $0) }.joined(separator: ",")
        let tR = bandSum[0] + bandSum[3] + bandSum[6] + bandSum[9]
        let tG = bandSum[1] + bandSum[4] + bandSum[7] + bandSum[10]
        let tB = bandSum[2] + bandSum[5] + bandSum[8] + bandSum[11]
        let bR = bandSum[12] + bandSum[15] + bandSum[18] + bandSum[21]
        let bG = bandSum[13] + bandSum[16] + bandSum[19] + bandSum[22]
        let bB = bandSum[14] + bandSum[17] + bandSum[20] + bandSum[23]
        let hn = Double(32 * 64) * 255
        let meanPart = String(format: "[BD-PANACHE-PROBE] 64x64 meanRGB=(%.3f,%.3f,%.3f) meanA=%.3f nonBlack=%.3f", rs / n / 255, gs / n / 255, bs / n / 255, asum / n / 255, Double(nonBlack) / n)
        let rowPart = String(format: " rowsTop=(%.3f,%.3f,%.3f) rowsBot=(%.3f,%.3f,%.3f) profile(y0..y7)=%@ ovr=%@", tR / hn, tG / hn, tB / hn, bR / hn, bG / hn, bB / hn, profile, ovrSig)
        let palPart = String(format: " pal=(%.3f,%.3f,%.3f) sat=%.2f flip=%d", dom.x, dom.y, dom.z, coverSat, flip ? 1 : 0)
        let lumPart = String(format: " lum=%.3f drv=%.3f", decodedLuma, decodedLumDriver)
        let line = meanPart + rowPart + palPart + lumPart
        print(line)
        appendProbeLine(line)
    }

    nonisolated static func extractPalette(from image: UIImage?) -> [SIMD4<Float>] {
        guard let cg = image?.cgImage else {
            return (0..<6).map { _ in SIMD4<Float>(0.30, 0.30, 0.30, 1) }
        }
        let w = 64, h = 64
        var pixels = [UInt8](repeating: 0, count: w * h * 4)
        let ctx = CGContext(data: &pixels, width: w, height: h, bitsPerComponent: 8,
                            bytesPerRow: w * 4, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        ctx?.interpolationQuality = .medium
        ctx?.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
        computeDecodedLuminance(pixels: pixels, w: w, h: h)
        // Hue buckets (12) x lightness halves; accumulate mean rgb + count + chroma.
        var rS = [Double](repeating: 0, count: 24)
        var gS = [Double](repeating: 0, count: 24)
        var bS = [Double](repeating: 0, count: 24)
        var cS = [Double](repeating: 0, count: 24)
        var nS = [Int](repeating: 0, count: 24)
        for i in stride(from: 0, to: pixels.count, by: 4) {
            let r = Double(pixels[i]) / 255, g = Double(pixels[i+1]) / 255, b = Double(pixels[i+2]) / 255
            let mx = max(r, g, b), mn = min(r, g, b)
            let chroma = mx - mn
            let l = (mx + mn) / 2
            var hue = 0.0
            if chroma > 0.02 {
                let d = chroma
                if mx == r { hue = ((g - b) / d).truncatingRemainder(dividingBy: 6) }
                else if mx == g { hue = (b - r) / d + 2 }
                else { hue = (r - g) / d + 4 }
                if hue < 0 { hue += 6 }
            }
            let bucket = Int(hue / 0.5) * 2 + (l > 0.5 ? 1 : 0)
            rS[bucket] += r; gS[bucket] += g; bS[bucket] += b
            cS[bucket] += chroma; nS[bucket] += 1
        }
        // Score = chroma-weighted coverage; skip near-neutral buckets for colour slots.
        var scored: [(idx: Int, score: Double)] = []
        for i in 0..<24 {
            let n = Double(max(1, nS[i]))
            let coverage = n / Double(w * h)
            let chroma = cS[i] / n
            scored.append((i, coverage * (0.25 + chroma)))
        }
        scored.sort { $0.score > $1.score }
        var out: [SIMD4<Float>] = []
        for s in scored {
            let n = Double(max(1, nS[s.idx]))
            let c = SIMD4<Float>(Float(rS[s.idx] / n), Float(gS[s.idx] / n), Float(bS[s.idx] / n), 1)
            // Dedup on ABSOLUTE per-channel distance, not squared. The old test
            // was (d*d).max() < 0.16, i.e. reject within sqrt(0.16)=0.4 per
            // channel -- so loose that on low-chroma artwork nearly every hue
            // bucket looked like a duplicate, one slot survived, and the rest
            // were padded with copies of the last colour. That degenerate
            // palette (observed: palette1-5 all identical) collapses the
            // six-blob field the shader needs, which is why the backdrop could
            // not express a left-right falloff at all.
            if out.contains(where: { o in
                let d = SIMD3<Float>(c.x - o.x, c.y - o.y, c.z - o.z)
                return max(abs(d.x), abs(d.y), abs(d.z)) < 0.05 }) { continue }
            out.append(c)
            if out.count == 6 { break }
        }
        // Do NOT pad by repeating the last colour. The reference app feeds six DISTINCT
        // palette slots; duplicates destroy the blob field. If bucketing found
        // fewer than six, grade the dominant colour along lightness/chroma so
        // the remaining slots are still distinct and ordered by significance.
        // This ramp is a HYPOTHESIS, not a decoded reference behaviour -- AMR-UNIF4
        // overrides exist for testing alternatives without a rebuild.
        if !out.isEmpty {
            let dom = out[0]
            let hsv = rgbToHSV(dom)
            while out.count < 6 {
                let k = Double(out.count)
                // Geometric ramp with NO absolute floor: an absolute floor made
                // dark dominants collapse (every slot clamped to the same value,
                // reintroducing the duplicate-slot bug for dark artwork like
                // D0CTOR). v0 * 0.72^k is strictly decreasing, so slots stay
                // distinct for any starting value.
                let v = Double(hsv.z) * pow(0.72, k)
                let s = max(0.0, Double(hsv.y) * (1.0 - 0.09 * k))
                let c = hsvToRGB(h: hsv.x, s: s, v: v)
                out.append(SIMD4<Float>(c.x, c.y, c.z, 1))
            }
        } else {
            while out.count < 6 { out.append(SIMD4<Float>(0.3, 0.3, 0.3, 1)) }
        }
        print("[BD-PALETTE-PANACHE] " + out.prefix(6).map { String(format: "(%.2f,%.2f,%.2f)", $0.x, $0.y, $0.z) }.joined(separator: " "))
        return out
    }
}
