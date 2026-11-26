import AVFoundation
import Foundation

enum SilenceTrimmer {
    private static let thresholdDB: Float = -80
    private static let paddingSeconds: Double = 0.05
    private static let windowInterleavedSamples = 2048

    struct TrimResult: Equatable, Sendable {
        let headCut: Double
        let tailCut: Double
        let duration: Double
        static let negligibleCut: Double = 0.1
        var isAllSilent: Bool { duration > 0 && headCut >= duration - 0.01 }
        var cutsAnything: Bool {
            !isAllSilent && (headCut > 0 || tailCut > 0)
        }
    }

    static func analyze(url: URL) async -> TrimResult? {
        await Work.background(.userInitiated) {
            await analyzeProbed(url: url)
        }
    }

    private static func probeReaches(_ duration: Double) -> [Double] {
        [1, 10, 60].filter { $0 < duration } + [duration]
    }

    private static func analyzeProbed(url: URL) async -> TrimResult? {
        let asset = AVURLAsset(url: url)
        let duration = (try? await asset.load(.duration).seconds) ?? 0
        guard duration > 0.2 else { return nil }
        guard let track = try? await asset.loadTracks(withMediaType: .audio).first else { return nil }
        let rate = samplesPerSecond(of: track) ?? 44100

        guard var headSilence = await headSilence(asset, track, duration: duration, rate: rate) else {
            return TrimResult(headCut: duration, tailCut: 0, duration: duration)
        }
        let tailSilence = await tailSilence(asset, track, duration: duration, rate: rate)

        if await isRisingIntro(asset, track, headSilence: headSilence) {
            headSilence = 0
        }

        return TrimResult(headCut: cutLength(silence: headSilence),
                          tailCut: cutLength(silence: tailSilence),
                          duration: duration)
    }

    private static func headSilence(_ asset: AVURLAsset, _ track: AVAssetTrack,
                                    duration: Double, rate: Double) async -> Double? {
        var cursor = 0.0
        for end in probeReaches(duration) {
            if let found = await audibleEdge(asset, track, from: cursor, to: end, rate: rate, findFirst: true) {
                return found
            }
            cursor = end
        }
        return nil
    }

    private static func tailSilence(_ asset: AVURLAsset, _ track: AVAssetTrack,
                                    duration: Double, rate: Double) async -> Double {
        var windowEnd = duration
        for lookback in probeReaches(duration) {
            let windowStart = max(duration - lookback, 0)
            if let last = await audibleEdge(asset, track, from: windowStart, to: windowEnd, rate: rate, findFirst: false) {
                return duration - last
            }
            windowEnd = windowStart
        }
        return 0
    }

    private static func cutLength(silence: Double) -> Double {
        let cut = silence - paddingSeconds
        return cut < TrimResult.negligibleCut ? 0 : cut
    }

    private static func openReader(_ asset: AVURLAsset, _ track: AVAssetTrack, from: Double, to: Double)
        -> (reader: AVAssetReader, output: AVAssetReaderTrackOutput)? {
        guard to > from, let reader = try? AVAssetReader(asset: asset) else { return nil }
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

    private static func peak(_ samples: ArraySlice<Int16>) -> Float {
        var peak: Float = 0
        for s in samples { peak = max(peak, abs(Float(s)) / 32768) }
        return peak
    }

    private static func peakLevel(_ asset: AVURLAsset, _ track: AVAssetTrack, from: Double, to: Double) -> Float {
        guard let opened = openReader(asset, track, from: from, to: to) else { return 0 }
        defer { opened.reader.cancelReading() }
        var level: Float = 0
        while opened.reader.status == .reading, let shorts = nextShorts(opened.output) {
            level = max(level, peak(shorts[...]))
        }
        return level
    }

    private static func isRisingIntro(_ asset: AVURLAsset, _ track: AVAssetTrack, headSilence: Double) async -> Bool {
        let probe = min(0.5, headSilence)
        guard probe > 0 else { return false }
        let opening = peakLevel(asset, track, from: 0, to: probe)
        let closing = peakLevel(asset, track, from: headSilence - probe, to: headSilence)
        return closing > max(opening * 2, 1.0 / 32768)
    }

    private static func audibleEdge(_ asset: AVURLAsset, _ track: AVAssetTrack, from: Double, to: Double,
                                    rate: Double, findFirst: Bool) async -> Double? {
        guard let opened = openReader(asset, track, from: from, to: to) else { return nil }
        let reader = opened.reader
        let output = opened.output
        defer { reader.cancelReading() }

        let threshold: Float = pow(10, thresholdDB / 20)
        var windowStartSample = 0
        var lastAudible: Int?
        var leftover: [Int16] = []
        leftover.reserveCapacity(windowInterleavedSamples)

        while reader.status == .reading {
            guard let shorts = nextShorts(output) else { break }
            let window = leftover + shorts
            leftover.removeAll(keepingCapacity: true)
            var offset = 0
            while offset + windowInterleavedSamples <= window.count {
                if peak(window[offset..<(offset + windowInterleavedSamples)]) >= threshold {
                    if findFirst {
                        return from + Double(windowStartSample + offset) / rate
                    }
                    lastAudible = windowStartSample + offset + windowInterleavedSamples - 1
                }
                offset += windowInterleavedSamples
            }
            if offset < window.count {
                leftover = Array(window[offset...])
            }
            windowStartSample += offset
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
        let size = (try? FileManager.default.attributesOfItem(atPath: out.path)[.size] as? Int) ?? 0
        guard size > 1024 else {
            try? FileManager.default.removeItem(at: out)
            throw TrimError.exportFailed("empty output")
        }
        return out
    }

    static func lyricOffset(was offset: TimeInterval, afterHeadCut headCut: Double) -> TimeInterval {
        offset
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
