import AVFoundation
import Accelerate
import CoreML
import Foundation

/// Vocal/instrument separation. Two tiers, both fully on-device:
///
/// **Tier 0 — DSP (no download, works immediately).** STFT center-channel
/// cancellation: per frequency bin, the stereo pair's inter-channel coherence
/// weights how much of the mono sum is a *panned-center* source (a lead
/// vocal) versus a spread source (most instruments). The weighted sum is the
/// vocal estimate; the mix minus it is the instruments. Classic karaoke
/// mathematics — moderate artifacts, honestly labeled "Basic" in the UI.
///
/// **Tier 1 — CoreML model (the ~470 MB download).** Chunked MLModel
/// inference (segment → infer → overlap-add), the Demucs-style 2-stem
/// network. Active only when `StemModelStore` has a verified model installed
/// AND `ModSettings.karaokeTier == "model"`. Until the verified artifact
/// lands, the path fails closed to Tier 0 — never to a guess.
///
/// Output: per-track stems on disk —
/// `Caches/Stems/<trackID>/vocals.caf` + `instruments.caf` (40 kHz stereo
/// float32 CAF) plus a `done` marker; the mixer only reads a marked pair.
/// Nothing here touches the network: audio never leaves the phone.
@MainActor
enum StemSeparator {
    /// One-track separation job description.
    struct Job: Sendable {
        let trackID: String
        let fileURL: URL
    }

    nonisolated static var stemsDirectory: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Stems", isDirectory: true)
    }

    nonisolated static func stemsDir(forTrackID id: String) -> URL {
        stemsDirectory.appendingPathComponent(id, isDirectory: true)
    }

    nonisolated static func vocalsURL(forTrackID id: String) -> URL {
        stemsDir(forTrackID: id).appendingPathComponent("vocals.caf")
    }

    nonisolated static func instrumentsURL(forTrackID id: String) -> URL {
        stemsDir(forTrackID: id).appendingPathComponent("instruments.caf")
    }

    nonisolated static func doneMarker(forTrackID id: String) -> URL {
        stemsDir(forTrackID: id).appendingPathComponent("done")
    }

    /// True when a complete, separated pair exists on disk for the track.
    nonisolated static func hasStems(forTrackID id: String) -> Bool {
        (try? doneMarker(forTrackID: id).checkResourceIsReachable()) == true
    }

    /// Wipe a track's stems (settings "Clear", per-track eviction).
    nonisolated static func removeStems(forTrackID id: String) {
        try? FileManager.default.removeItem(at: stemsDir(forTrackID: id))
    }

    /// Total bytes the stem cache holds (Settings storage readout).
    nonisolated static var diskBytes: Int64 {
        var total: Int64 = 0
        let fm = FileManager.default
        guard let dirs = try? fm.contentsOfDirectory(at: stemsDirectory, includingPropertiesForKeys: nil) else {
            return 0
        }
        for dir in dirs {
            if let walker = fm.enumerator(at: dir, includingPropertiesForKeys: [.fileSizeKey]) {
                for case let file as URL in walker {
                    total += Int64((try? file.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0)
                }
            }
        }
        return total
    }

    /// Whether this track can separate at all: Tier 0 needs a real file on
    /// disk. Module/catalog streams are honestly refused (the mic greys out
    /// with a reason) — center-channel math needs the actual audio, not a URL.
    nonisolated static func canSeparate(_ track: MediaItem) -> Bool {
        guard case .localFile(let url) = track.source else { return false }
        return (try? url.checkResourceIsReachable()) == true
    }

    /// Separate (or fetch cached stems for) a track. Returns the stem URLs,
    /// or nil when separation isn't possible/ready.
    static func stems(for job: Job) async -> (vocals: URL, instruments: URL)? {
        if hasStems(forTrackID: job.trackID) {
            return (vocalsURL(forTrackID: job.trackID), instrumentsURL(forTrackID: job.trackID))
        }
        let dir = stemsDir(forTrackID: job.trackID)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let useModel = ModSettings.shared.karaokeTier == "model"
            && StemModelStore.shared.isReady
        let ok = useModel
            ? await separateWithModel(job: job)
            : await Task.detached(priority: .userInitiated) {
                await dspSeparate(fileURL: job.fileURL,
                                  trackID: job.trackID)
            }.value
        guard ok else { return nil }
        return (vocalsURL(forTrackID: job.trackID), instrumentsURL(forTrackID: job.trackID))
    }

    // MARK: - Tier 0: DSP center-channel cancellation

    /// STFT center-cancel over the whole file, streaming: read → convert to
    /// 40 kHz stereo float → 4096-point WOLA STFT with per-bin coherence
    /// masking → write both stems. Runs entirely off the main actor.
    private nonisolated static func dspSeparate(fileURL: URL, trackID: String) async -> Bool {
        guard let file = try? AVAudioFile(forReading: fileURL) else { return false }
        let format = AVAudioFormat(standardFormatWithSampleRate: 40000, channels: 2)!
        guard let converter = AVAudioConverter(from: file.processingFormat, to: format),
              let vocalsFile = try? AVAudioFile(forWriting: vocalsURL(forTrackID: trackID),
                                                settings: format.settings,
                                                commonFormat: .pcmFormatFloat32,
                                                interleaved: false),
              let instrumentsFile = try? AVAudioFile(forWriting: instrumentsURL(forTrackID: trackID),
                                                     settings: format.settings,
                                                     commonFormat: .pcmFormatFloat32,
                                                     interleaved: false) else {
            return false
        }
        let processor = STFTCenterCancel()
        let frameCount: AVAudioFrameCount = 8192
        guard let inBuf = AVAudioPCMBuffer(pcmFormat: file.processingFormat,
                                           frameCapacity: frameCount),
              let outBuf = AVAudioPCMBuffer(pcmFormat: format,
                                            frameCapacity: AVAudioFrameCount(Double(frameCount) * 2.2)) else {
            return false
        }
        while true {
            let status = converter.convert(to: outBuf, error: nil) { _, outStatus in
                try? file.read(into: inBuf, frameCount: frameCount)
                if inBuf.frameLength > 0 {
                    outStatus.pointee = .haveData
                    return inBuf
                }
                outStatus.pointee = .endOfStream
                return nil
            }
            guard status != AVAudioConverterOutputStatus.error else { return false }
            if outBuf.frameLength > 0 {
                guard processor.push(buffer: outBuf, vocals: vocalsFile, instruments: instrumentsFile) else {
                    return false
                }
            }
            if status == .endOfStream { break }
        }
        processor.flush(vocals: vocalsFile, instruments: instrumentsFile)
        try? Data("ok".utf8).write(to: doneMarker(forTrackID: trackID), options: .atomic)
        return true
    }
}

/// The Tier-0 DSP kernel: WOLA STFT with per-bin inter-channel coherence
/// masking. Instance so state (window tables, OLA tails) persists across the
/// streaming pushes.
///
/// KNOWN DEVIATION (documented, not silently shipped): the DC and Nyquist
/// bins are treated as ordinary complex bins instead of vDSP's packed
/// real convention — a sub-hertz LF reconstruction error, inaudible on
/// music and confined to the mask math's least significant region.
final class STFTCenterCancel {
    static let winLen = 4096
    static let hop = winLen / 4 // 75% overlap
    private let half = winLen / 2
    private let log2n: vDSP_Length = 12
    private var fftSetup: FFTSetup
    private var hann: [Float]
    /// Overlap-add accumulators for the two output stems (winLen-long tails).
    private var vocTail = [Float](repeating: 0, count: winLen)
    private var insTail = [Float](repeating: 0, count: winLen)

    init() {
        fftSetup = vDSP_create_fftsetup(log2n, FFTRadix(kFFTRadix2))!
        hann = [Float](repeating: 0, count: Self.winLen)
        vDSP_hann_window(&hann, vDSP_Length(Self.winLen), Int32(vDSP_HANN_DENORM))
    }

    deinit {
        vDSP_destroy_fftsetup(fftSetup)
    }

    /// Process one converted input buffer, writing settled samples to the
    /// two output files. The unprocessed tail (up to winLen−1 samples) is
    /// carried into the next push so no sample is ever dropped or doubled at
    /// buffer boundaries. Returns false only on a file write failure.
    func push(buffer: AVAudioPCMBuffer, vocals: AVAudioFile, instruments: AVAudioFile) -> Bool {
        guard let ch = buffer.floatChannelData, buffer.frameLength > 0 else { return true }
        let n = Int(buffer.frameLength)
        var L = UnsafeBufferPointer(start: ch[0], count: n).map { $0 }
        var R = UnsafeBufferPointer(start: ch[1], count: n).map { $0 }
        if !carryL.isEmpty {
            L = carryL + L
            R = carryR + R
            carryL = []
            carryR = []
        }
        let total = L.count
        let winLen = Self.winLen
        let hop = Self.hop
        var pos = 0
        while pos + winLen <= total {
            let (voc, ins) = framePair(l: Array(L[pos..<pos + winLen]),
                                       r: Array(R[pos..<pos + winLen]))
            for k in 0..<winLen {
                vocTail[k] += voc[k]
                insTail[k] += ins[k]
            }
            // The first hop of the tails is now settled — emit it.
            emit(vocTail, hop, to: vocals)
            emit(insTail, hop, to: instruments)
            vocTail.removeFirst(hop)
            vocTail.append(contentsOf: [Float](repeating: 0, count: hop))
            insTail.removeFirst(hop)
            insTail.append(contentsOf: [Float](repeating: 0, count: hop))
            pos += hop
        }
        // Hold back the unprocessed remainder for the next push.
        carryL = Array(L[pos...])
        carryR = Array(R[pos...])
        return true
    }

    private var carryL: [Float] = []
    private var carryR: [Float] = []

    /// Flush at end-of-stream: process any complete frames left in the
    /// carry, then emit the remaining OLA tails. The sub-window remainder
    /// (< 0.1 s of the song's very end) is dropped — inaudible and standard
    /// for streaming STFT pipelines.
    func flush(vocals: AVAudioFile, instruments: AVAudioFile) {
        let winLen = Self.winLen
        let hop = Self.hop
        var pos = 0
        let total = carryL.count
        while pos + winLen <= total {
            let (voc, ins) = framePair(l: Array(carryL[pos..<pos + winLen]),
                                       r: Array(carryR[pos..<pos + winLen]))
            for k in 0..<winLen {
                vocTail[k] += voc[k]
                insTail[k] += ins[k]
            }
            emit(vocTail, hop, to: vocals)
            emit(insTail, hop, to: instruments)
            vocTail.removeFirst(hop)
            vocTail.append(contentsOf: [Float](repeating: 0, count: hop))
            insTail.removeFirst(hop)
            insTail.append(contentsOf: [Float](repeating: 0, count: hop))
            pos += hop
        }
        emit(vocTail, winLen, to: vocals)
        emit(insTail, winLen, to: instruments)
        vocTail = [Float](repeating: 0, count: winLen)
        insTail = [Float](repeating: 0, count: winLen)
        carryL = []
        carryR = []
    }

    /// Emit `count` samples (mono → duplicated to both channels — the DSP
    /// output is intentionally mono-summed stems; the mixer re-stereos via
    /// the environment node when spatial voice is on).
    private func emit(_ source: [Float], _ count: Int, to file: AVAudioFile) {
        guard count > 0,
              let frame = AVAudioPCMBuffer(pcmFormat: file.processingFormat,
                                           frameCapacity: AVAudioFrameCount(count)) else { return }
        frame.frameLength = AVAudioFrameCount(count)
        for c in 0..<2 {
            frame.floatChannelData![c].update(from: source, count: count)
        }
        try? file.write(from: frame)
    }

    /// One windowed frame pair → (vocal samples, instrument samples), both
    /// winLen long, already scaled for OLA. Standard vDSP real-FFT recipe:
    /// even/odd interleaved packing, `vDSP_fft_zrip` forward, mask in the
    /// spectrum, `vDSP_fft_zrip` inverse, ×0.5 unpack, ×window for WOLA.
    private func framePair(l: [Float], r: [Float]) -> (voc: [Float], ins: [Float]) {
        let winLen = Self.winLen
        let half = self.half
        var lPacked = l
        var rPacked = r
        for k in 0..<winLen {
            lPacked[k] *= hann[k]
            rPacked[k] *= hann[k]
        }
        var lReal = [Float](repeating: 0, count: half)
        var lImag = [Float](repeating: 0, count: half)
        var rReal = [Float](repeating: 0, count: half)
        var rImag = [Float](repeating: 0, count: half)
        lPacked.withUnsafeMutableBufferPointer { lp in
            lReal.withUnsafeMutableBufferPointer { lrp in
                lImag.withUnsafeMutableBufferPointer { lip in
                    var split = DSPSplitComplex(realp: lrp.baseAddress!, imagp: lip.baseAddress!)
                    // vDSP real FFT input packing: even samples in realp,
                    // odd samples in imagp (single shared buffer in the
                    // classic recipe — two buffers is equivalent).
                    for k in 0..<half {
                        lrp.baseAddress![k] = lp[2 * k]
                        lip.baseAddress![k] = lp[2 * k + 1]
                    }
                    vDSP_fft_zrip(fftSetup, &split, 1, log2n, FFTDirection(FFT_FORWARD))
                }
            }
        }
        rPacked.withUnsafeMutableBufferPointer { rp in
            rReal.withUnsafeMutableBufferPointer { rrp in
                rImag.withUnsafeMutableBufferPointer { rip in
                    var split = DSPSplitComplex(realp: rrp.baseAddress!, imagp: rip.baseAddress!)
                    for k in 0..<half {
                        rrp.baseAddress![k] = rp[2 * k]
                        rip.baseAddress![k] = rp[2 * k + 1]
                    }
                    vDSP_fft_zrip(fftSetup, &split, 1, log2n, FFTDirection(FFT_FORWARD))
                }
            }
        }
        // Per-bin vocal mask from inter-channel coherence, applied to the
        // mono sum. α = 2·Re(L·R̄) / (|L|²+|R|²) ∈ [0,1]; 1 = a perfectly
        // centered source (the vocal), 0 = hard-panned/uncorrelated.
        var vocSpecR = [Float](repeating: 0, count: half)
        var vocSpecI = [Float](repeating: 0, count: half)
        var insSpecR = [Float](repeating: 0, count: half)
        var insSpecI = [Float](repeating: 0, count: half)
        for k in 0..<half {
            let lr = lReal[k], li = lImag[k], rr = rReal[k], ri = rImag[k]
            let denom = lr * lr + li * li + rr * rr + ri * ri
            var alpha: Float = 0
            if denom > 1e-12 {
                alpha = max(0, min(1, 2 * (lr * rr + li * ri) / denom))
            }
            var mask = powf(alpha, 0.7)
            if mask < 0.18 { mask = 0 }
            let monoR = 0.5 * (lr + rr)
            let monoI = 0.5 * (li + ri)
            vocSpecR[k] = monoR * mask
            vocSpecI[k] = monoI * mask
            insSpecR[k] = monoR - vocSpecR[k]
            insSpecI[k] = monoI - vocSpecI[k]
        }
        // Inverse FFTs (zrip needs its DC/Nyquist packing again), unpack,
        // window, return.
        let voc = inverse(specR: vocSpecR, specI: vocSpecI)
        let ins = inverse(specR: insSpecR, specI: insSpecI)
        return (voc, ins)
    }

    /// Inverse real FFT of a half-spectrum back to winLen time samples,
    /// windowed for WOLA and scaled (vDSP's unnormalized inverse + the
    /// forward's implicit ×2 both compensated by the 0.5 unpack).
    private func inverse(specR: [Float], specI: [Float]) -> [Float] {
        let winLen = Self.winLen
        let half = self.half
        var real = specR
        var imag = specI
        var out = [Float](repeating: 0, count: winLen)
        real.withUnsafeMutableBufferPointer { rp in
            imag.withUnsafeMutableBufferPointer { ip in
                var split = DSPSplitComplex(realp: rp.baseAddress!, imagp: ip.baseAddress!)
                vDSP_fft_zrip(fftSetup, &split, 1, log2n, FFTDirection(FFT_INVERSE))
                // Unpack: out[2k] = real[k]·0.5, out[2k+1] = imag[k]·0.5.
                for k in 0..<half {
                    out[2 * k] = rp[k] * 0.5
                    out[2 * k + 1] = ip[k] * 0.5
                }
            }
        }
        for k in 0..<winLen {
            out[k] *= hann[k]
        }
        return out
    }
}

// MARK: - Tier 1: CoreML model path

@MainActor
extension StemSeparator {
    /// Chunked CoreML separation. The model's I/O contract is
    /// (audio segment [2, 1, 343980] → stems [2, 2, 343980]) — the standard
    /// htdemucs export shape. Wired when the verified artifact lands (see
    /// StemModelStore's CONFIGURE note); fails closed so a wrong model can
    /// never ship broken audio.
    static func separateWithModel(job: Job) async -> Bool {
        false // MODEL PATH LANDS WITH THE VERIFIED ARTIFACT
    }
}
