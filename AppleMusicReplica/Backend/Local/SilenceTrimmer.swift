import AVFoundation
import Foundation

/// Dead-air trimmer: finds digital silence at the head/tail of a song file
/// and cuts it, losslessly when the container allows (passthrough export).
/// The original always moves to Archive first, so a bad trim is one tap
/// away from restore.
enum SilenceTrimmer {
    static let thresholdDB: Float = -80
    /// Breathing room kept on each side of the first/last audible sample.
    static let paddingSeconds: Double = 0.05
    /// Loudness window. ~46ms at 44.1kHz: catches gaps without reacting to
    /// single-sample clicks.
    private static let windowSamples = 2048

    struct TrimResult: Equatable, Sendable {
        /// Seconds to cut off the head.
        let headCut: Double
        /// Seconds to cut off the tail.
        let tailCut: Double
        /// Full song duration, for the "−1.2s start · −0.8s end" line.
        let duration: Double
        /// Cuts under this are inaudible — ignored, not shown, not trimmed.
        static let negligibleCut: Double = 0.1
        /// The whole file is dead air (head silence ate the duration).
        var isAllSilent: Bool { duration > 0 && headCut >= duration - 0.01 }
        var cutsAnything: Bool {
            !isAllSilent && (headCut > 0 || tailCut > 0)
        }
    }

    /// Probe, don't decode: the head is checked in expanding windows
    /// (1s → 10s → 60s → rest), the tail mirrored from the end, each in
    /// its own short reader. A song that starts clean pays for ~1 second
    /// of decode instead of the whole file; only true dead air pays for
    /// wider windows. Head probes bail the instant audio is found.
    /// Runs detached — decodes must never sit on the main thread.
    static func analyze(url: URL) async -> TrimResult? {
        await Task.detached(priority: .userInitiated) {
            await analyzeProbed(url: url)
        }.value
    }

    private static func analyzeProbed(url: URL) async -> TrimResult? {
        let asset = AVURLAsset(url: url)
        let duration = (try? await asset.load(.duration).seconds) ?? 0
        guard duration > 0.2 else { return nil }
        guard let track = try? await asset.loadTracks(withMediaType: .audio).first else { return nil }
        let rate = samplesPerSecond(of: track) ?? 44100

        // HEAD: expanding windows from 0.
        var headSilence = duration
        var headFound = false
        var cursor = 0.0
        for limit in [1.0, 10.0, 60.0, duration] {
            let end = min(limit, duration)
            if end <= cursor { break }
            if let found = await edge(url: url, from: cursor, to: end,
                                      rate: rate, findFirst: true) {
                headSilence = found
                headFound = true
                break
            }
            cursor = end
            if end >= duration { break }
        }
        if !headFound {
            // Silent start to finish — nothing trimmable, flag it.
            return TrimResult(headCut: duration, tailCut: 0, duration: duration)
        }

        // TAIL: expanding windows back from the end.
        var tailSilence = 0.0
        var windowEnd = duration
        for lookback in [1.0, 10.0, 60.0, duration] {
            let windowStart = max(duration - lookback, 0)
            if windowStart >= windowEnd { break }
            if let last = await edge(url: url, from: windowStart, to: windowEnd,
                                     rate: rate, findFirst: false) {
                tailSilence = duration - last
                break
            }
            windowEnd = windowStart
            if windowStart <= 0 { break }
        }

        if await isRisingIntro(url: url, headSilence: headSilence) {
            headSilence = 0
        }

        // Breathing room, then drop the inaudible.
        let head = SilenceTrimmer.clamp(max(0, headSilence - paddingSeconds))
        let tail = SilenceTrimmer.clamp(max(0, tailSilence - paddingSeconds))
        return TrimResult(headCut: head, tailCut: tail, duration: duration)
    }

    private static func clamp(_ cut: Double) -> Double {
        cut < TrimResult.negligibleCut ? 0 : cut
    }

    /// First (or last) audible position in `[from, to)`, absolute seconds.
    /// One short reader over just the window; `findFirst` bails the moment
    /// audio appears instead of decoding the rest of the window.
    private static func openReader(url: URL, from: Double, to: Double)
        async -> (reader: AVAssetReader, output: AVAssetReaderTrackOutput)? {
        let asset = AVURLAsset(url: url)
        guard to > from,
              let track = try? await asset.loadTracks(withMediaType: .audio).first,
              let reader = try? AVAssetReader(asset: asset) else { return nil }
        reader.timeRange = CMTimeRange(
            start: CMTime(seconds: from, preferredTimescale: 600),
            duration: CMTime(seconds: to - from, preferredTimescale: 600))
        let output = AVAssetReaderTrackOutput(track: track, outputSettings: pcmSettings)
        output.alwaysCopiesSampleData = true
        guard reader.canAdd(output) else { return nil }
        reader.add(output)
        guard reader.startReading() else { return nil }
        return (reader, output)
    }

    private static func nextShorts(_ output: AVAssetReaderTrackOutput) -> [Int16]? {
        guard let sample = output.copyNextSampleBuffer(),
              let block = CMSampleBufferGetDataBuffer(sample) else { return nil }
        let length = CMBlockBufferGetDataLength(block)
        var bytes = [UInt8](repeating: 0, count: length)
        guard CMBlockBufferCopyDataBytes(block, atOffset: 0,
                                        dataLength: length,
                                        destination: &bytes) == noErr else { return nil }
        return bytes.withUnsafeBytes { Array($0.bindMemory(to: Int16.self)) }
    }

    private static func peakLevel(url: URL, from: Double, to: Double) async -> Float {
        guard let opened = await openReader(url: url, from: from, to: to) else { return 0 }
        defer { opened.reader.cancelReading() }
        var peak: Float = 0
        while opened.reader.status == .reading, let shorts = nextShorts(opened.output) {
            for s in shorts { peak = max(peak, abs(Float(s)) / 32768) }
        }
        return peak
    }

    private static func isRisingIntro(url: URL, headSilence: Double) async -> Bool {
        let probe = min(0.5, headSilence)
        guard probe > 0 else { return false }
        let opening = await peakLevel(url: url, from: 0, to: probe)
        let closing = await peakLevel(url: url, from: headSilence - probe, to: headSilence)
        return closing > max(opening * 2, 1.0 / 32768)
    }

    private static func edge(url: URL, from: Double, to: Double,
                             rate: Double, findFirst: Bool) async -> Double? {
        guard let opened = await openReader(url: url, from: from, to: to) else { return nil }
        let reader = opened.reader
        let output = opened.output
        defer { reader.cancelReading() }

        let threshold: Float = pow(10, thresholdDB / 20)
        var sampleIndex = 0
        var lastAudible: Int?
        var leftover: [Int16] = []
        leftover.reserveCapacity(windowSamples)

        while reader.status == .reading {
            guard let shorts = nextShorts(output) else { break }
            var window = leftover + shorts
            leftover.removeAll(keepingCapacity: true)
            var offset = 0
            while offset + windowSamples <= window.count {
                var peak: Float = 0
                for i in offset..<(offset + windowSamples) {
                    let v = abs(Float(window[i])) / 32768
                    if v > peak { peak = v }
                }
                if peak >= threshold {
                    if findFirst {
                        return from + Double(sampleIndex + offset) / rate
                    }
                    lastAudible = sampleIndex + offset + windowSamples - 1
                }
                offset += windowSamples
            }
            if offset < window.count {
                leftover = Array(window[offset...])
            }
            // sampleIndex tracks the absolute position of window[0]: only
            // `offset` samples were consumed (the rest carries over as
            // leftover). Advancing by window.count would count the leftover
            // twice and push every later cut late, growing buffer by buffer.
            sampleIndex += offset
        }
        guard let last = lastAudible else { return nil }
        return from + Double(last + 1) / rate
    }

    private static var pcmSettings: [String: Any] {
        [
            AVFormatIDKey as String: kAudioFormatLinearPCM,
            AVLinearPCMBitDepthKey as String: 16,
            AVLinearPCMIsBigEndianKey as String: false,
            AVLinearPCMIsFloatKey as String: false,
            AVLinearPCMIsNonInterleaved as String: false,
        ]
    }

    private static func samplesPerSecond(of track: AVAssetTrack) -> Double? {
        for desc in track.formatDescriptions as? [CMFormatDescription] ?? [] {
            if let basic = CMAudioFormatDescriptionGetStreamBasicDescription(desc)?.pointee {
                if basic.mSampleRate > 0 {
                    return basic.mSampleRate * Double(max(basic.mChannelsPerFrame, 1))
                }
            }
        }
        return nil
    }

    /// Cut `[headCut, duration − tailCut]` with a passthrough export (no
    /// re-encode, tags ride along). Returns the finished file in a temp dir;
    /// the caller archives the original and moves this into place.
    static func trim(url: URL, headCut: Double, tailCut: Double) async throws -> URL {
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration)
        let start = CMTime(seconds: headCut, preferredTimescale: 600)
        let end = CMTime(seconds: max(0, duration.seconds - tailCut), preferredTimescale: 600)
        guard end > start else { throw TrimError.nothingToKeep }

        let ext = url.pathExtension.lowercased()
        let fileType: AVFileType
        switch ext {
        case "m4a": fileType = .m4a
        case "mp3": fileType = .mp3
        case "wav": fileType = .wav
        case "aiff", "aif": fileType = .aiff
        case "caf": fileType = .caf
        default: throw TrimError.unsupportedFormat(ext)
        }

        guard let session = AVAssetExportSession(asset: asset,
                                                presetName: AVAssetExportPresetPassthrough) else {
            throw TrimError.exportFailed("no export session")
        }
        let out = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension(ext)
        session.outputURL = out
        session.outputFileType = fileType
        session.timeRange = CMTimeRange(start: start, end: end)
        try await session.export(to: out, as: fileType)
        // Sanity: a stub file must never replace the original.
        let size = (try? FileManager.default.attributesOfItem(atPath: out.path)[.size] as? Int) ?? 0
        guard size > 1024 else {
            try? FileManager.default.removeItem(at: out)
            throw TrimError.exportFailed("empty output")
        }
        return out
    }

    enum TrimError: LocalizedError, Equatable {
        case unsupportedFormat(String)
        case nothingToKeep
        case exportFailed(String)

        var errorDescription: String? {
            switch self {
            case .unsupportedFormat(let ext): return "Can't trim .\(ext) files"
            case .nothingToKeep: return "Silence is the whole song"
            case .exportFailed(let why): return "Trim failed (\(why))"
            }
        }
    }
}
