import AVFoundation
import CoreGraphics

enum LyricClipRenderer {
    enum ClipResult {
        case ready
        case noArt
        case failed
    }

    static func frozenName(trackID: String, bgKey: String, index: Int, lines: [Line]) -> String {
        "\(prefix(trackID))\(fingerprint(lines))-\(bgKey)-\(index)-f.m4v"
    }
    static let size = CGSize(width: 1170, height: 1560)
    static let version = "c9"

    typealias Line = (time: TimeInterval, text: String, translation: String?)


    nonisolated static func safe(_ id: String) -> String {
        id.fileName
    }

    nonisolated private static func prefix(_ trackID: String) -> String {
        "\(safe(trackID))-\(version)-"
    }

    static let windowTarget: TimeInterval = 28
    static let windowCap: TimeInterval = 45

    nonisolated static func segment(at index: Int, lines: [Line], duration: TimeInterval)
        -> (first: Int, last: Int, start: TimeInterval, end: TimeInterval) {
        var first = 0
        var start = max(0, lines[0].time - 0.4)
        while first < lines.count {
            var last = first
            while last + 1 < lines.count,
                  last - first < 16,
                  lines[last + 1].time - start < windowTarget
                    || (lines[last + 1].time - start < windowCap - 2
                        && lines[last + 1].time - lines[last].time < 3) {
                last += 1
            }
            var end: TimeInterval
            if last + 1 < lines.count {
                end = min(duration, lines[last + 1].time + 1.5, start + windowCap)
            } else {
                end = min(duration, lines[last].time + 25)
            }
            if end < start + 4 { end = min(duration, start + 4) }
            if end <= start { end = start + 1 }
            if index <= last { return (first, last, start, end) }
            first = last + 1
            start = max(0, lines[first].time - 0.4)
        }
        let t = lines[max(0, min(index, lines.count - 1))].time
        return (first, first, t, t + 1)
    }

    nonisolated static func clipName(trackID: String, bgKey: String, index: Int, lines: [Line]) -> String {
        "\(prefix(trackID))\(fingerprint(lines))-\(bgKey)-s\(index).m4v"
    }

    nonisolated static func fingerprint(_ lines: [Line]) -> String {
        var hash: UInt64 = 0xcbf29ce484222325
        for line in lines {
            for byte in "\(line.time)|\(line.text)|\(line.translation ?? "")\n".utf8 {
                hash ^= UInt64(byte)
                hash = hash &* 0x100000001b3
            }
        }
        return String(hash, radix: 36)
    }


    /// Render the clip if it isn't already on disk. Atomic publish, same as
    /// the old masters: the system loads this file whenever it likes, so a
    /// half-written file is a video that silently never starts.
    static func exportClip(trackID: String,
                           lines: [Line],
                           index: Int,
                           duration: TimeInterval,
                           coverURL: URL?,
                           motion: URL?,
                           folder: URL,
                           cancel: LyricVideoRenderer.CancellationHandle) async -> ClipResult {
        let bgKey = motion == nil ? "cover" : "motion"
        let fileIndex = motion == nil
            ? segment(at: index, lines: lines, duration: duration).first
            : index
        let name = clipName(trackID: trackID, bgKey: bgKey, index: fileIndex, lines: lines)
        let output = folder.appendingPathComponent(name)
        if FileManager.default.fileExists(atPath: output.path),
           LyricVideoRenderer.isPlayableM4V(output) { return .ready }
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let staging = folder.appendingPathComponent(name.replacingOccurrences(of: ".m4v", with: ".\(UUID().uuidString).partial.m4v"))

        let seg = segment(at: index, lines: lines, duration: duration)
        let mrange = motionLineRange(lines: lines, index: index, duration: duration)
        let range = motion == nil ? (start: seg.start, end: seg.end)
                                  : (start: mrange.start, end: mrange.end)
        let began = Date()
        ArtworkDiary.note("clip started \(name) len=\(String(format: "%.1f", range.end - range.start))s")
        if let motion {
            guard AddressCheck.isFile(motion, inside: AnimatedArtworkService.motionFolder) else { return .noArt }
            let probe = AVURLAsset(url: motion)
            guard (try? await probe.loadTracks(withMediaType: .video).first) != nil,
                  ((try? await probe.load(.duration).seconds) ?? 0) > 0.5 else {
                ArtworkDiary.note("clip no-art (motion not ready) \(name)")
                return .noArt
            }
        }
        let baked: ClipResult
        if let motion {
            baked = await renderMotion(lines: lines, range: range, motion: motion, to: staging, cancel: cancel)
        } else {
            baked = await renderCover(lines: lines, range: range, coverURL: coverURL, to: staging, cancel: cancel)
        }
        guard case .ready = baked else { return baked }
        try? FileManager.default.removeItem(at: output)
        guard (try? FileManager.default.moveItem(at: staging, to: output)) != nil,
              LyricVideoRenderer.isPlayableM4V(output) else {
            try? FileManager.default.removeItem(at: staging)
            try? FileManager.default.removeItem(at: output)
            ArtworkDiary.note("clip FAILED \(name) unplayable")
            return .failed
        }
        pruneClips(trackID: trackID, keeping: output, in: folder)
        ArtworkDiary.note("clip ok \(name) in \(String(format: "%.1f", Date().timeIntervalSince(began)))s")
        return .ready
    }

    /// Clips for other lines age out fast: the system holds the URL it is
    /// showing, so age is the only safe criterion (same rule the old slices
    /// used — deleting the newest instead pulled the file out mid-playback).
    nonisolated static func pruneClips(trackID: String, keeping output: URL, in folder: URL) {
        let ownPrefix = prefix(trackID)
        let cutoff = Date().addingTimeInterval(-300)
        guard let entries = try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: [.contentModificationDateKey]) else { return }
        for entry in entries {
            let entryName = entry.lastPathComponent
            let stale = (try? entry.resourceValues(forKeys: [.contentModificationDateKey]))?
                .contentModificationDate.map { $0 < cutoff } ?? false
            guard stale else { continue }
            if entry != output && (entryName.hasPrefix(ownPrefix) || entryName.contains(".partial.m4v")) {
                try? FileManager.default.removeItem(at: entry)
            }
        }
    }

    nonisolated static func sweepMasters(in folder: URL) {
        guard let entries = try? FileManager.default.contentsOfDirectory(atPath: folder.path) else { return }
        for entryName in entries {
            if entryName.contains("-v1-") || entryName.contains("-v2-") || entryName.contains("-v3-")
                || entryName.contains("-v4-") || entryName.contains("-v5-") || entryName.contains("-v6-")
                || entryName.contains("-c7-") || entryName.contains("-c8-")
                || entryName.hasPrefix("cut-") || entryName.hasSuffix(".len")
                || (!entryName.contains("-\(version)-")
                    && (entryName.hasSuffix("-cover.m4v")
                        || entryName.hasSuffix("-motion.m4v")
                        || entryName.hasSuffix("-none.m4v"))) {
                try? FileManager.default.removeItem(at: folder.appendingPathComponent(entryName))
            }
        }
    }

    private static func renderCover(lines: [Line],
                                    range: (start: TimeInterval, end: TimeInterval),
                                    coverURL: URL?,
                                    to staging: URL,
                                    cancel: LyricVideoRenderer.CancellationHandle) async -> ClipResult {
        let shifted = Lyrics(lines: lines.compactMap { l -> LyricLine? in
            guard l.time >= range.start - 15, l.time <= range.end + 1 else { return nil }
            return LyricLine(time: l.time - range.start, text: l.text, translation: l.translation)
        })
        guard !shifted.lines.isEmpty else { return .failed }
        let (url, hadArt) = await LyricVideoRenderer.render(lyrics: shifted,
                                                            duration: range.end - range.start,
                                                            background: .cover(coverURL),
                                                            to: staging,
                                                            cancel: cancel)
        guard url != nil else { return .failed }
        guard hadArt else {
            try? FileManager.default.removeItem(at: staging)
            ArtworkDiary.note("clip no-art")
            return .noArt
        }
        return .ready
    }

    nonisolated static func motionLineRange(lines: [Line], index: Int, duration: TimeInterval)
        -> (start: TimeInterval, end: TimeInterval) {
        let start = max(0, lines[index].time - 0.4)
        var end = min(duration, lines[index].time + 8)
        if index + 1 < lines.count { end = min(end, lines[index + 1].time + 1.0) }
        if end < start + 2 { end = min(duration, start + 2) }
        if end <= start { end = start + 1 }
        return (start, end)
    }

    /// One hardware decode at a time: five line-clips opening readers on one
    /// file while the lock screen itself plays it starved every one of them
    /// (samples never arrived, status stuck at .reading, no error). Motion
    /// bakes queue here; cover bakes never touch it.
    private actor MotionGate {
        static let shared = MotionGate()
        private var busy = false
        private var waiting: [CheckedContinuation<Void, Never>] = []

        func run<T: Sendable>(_ body: @Sendable () async -> T) async -> T {
            if busy {
                await withCheckedContinuation { waiting.append($0) }
            } else {
                busy = true
            }
            let value = await body()
            if waiting.isEmpty {
                busy = false
            } else {
                waiting.removeFirst().resume()
            }
            return value
        }
    }

    private static func withTimeout<T: Sendable>(_ seconds: TimeInterval,
                                                _ body: @Sendable @escaping () async -> T) async -> T? {
        let task = Task { await body() }
        guard let value = await Work.value(of: task, within: .seconds(seconds)) else {
            task.cancel()
            return nil
        }
        return value
    }

    private static func renderMotion(lines: [Line],
                                     range: (start: TimeInterval, end: TimeInterval),
                                     motion: URL,
                                     to staging: URL,
                                     cancel: LyricVideoRenderer.CancellationHandle) async -> ClipResult {
        let shifted = Lyrics(lines: lines.compactMap { l -> LyricLine? in
            guard l.time >= range.start - 15, l.time <= range.end + 1 else { return nil }
            return LyricLine(time: l.time - range.start, text: l.text, translation: l.translation)
        })
        guard !shifted.lines.isEmpty else { return .failed }
        // A wedged reader never returns and never errors — without a watchdog
        // one stuck bake holds the gate (and the song) forever.
        let outcome = await MotionGate.shared.run { () async -> (url: URL?, hadArt: Bool)? in
            if cancel.isCancelled { return (url: nil, hadArt: false) }
            return await withTimeout(25) {
                await LyricVideoRenderer.render(lyrics: shifted,
                                                duration: range.end - range.start,
                                                background: .motion(motion),
                                                to: staging,
                                                cancel: cancel)
            }
        }
        guard let outcome else {
            ArtworkDiary.note("clip watchdog (motion line)")
            try? FileManager.default.removeItem(at: staging)
            return .failed
        }
        guard outcome.url != nil else {
            ArtworkDiary.note("clip no-art (motion yielded no frame)")
            return .noArt
        }
        if Task.isCancelled {
            try? FileManager.default.removeItem(at: staging)
            return .failed
        }
        return .ready
    }

    static func freezeFrame(image: CGImage, length: TimeInterval, to output: URL) async -> Bool {
        let seconds = min(max(SongLength.usable(length) ?? 0, 1), 30)
        let fps: Int32 = 30
        let frameCount = Int((seconds * Double(fps)).rounded())
        guard frameCount > 1 else { return false }
        try? FileManager.default.createDirectory(at: output.deletingLastPathComponent(),
                                                  withIntermediateDirectories: true)
        let staging = output.deletingPathExtension().appendingPathExtension("partial.m4v")
        try? FileManager.default.removeItem(at: staging)
        guard let writer = try? AVAssetWriter(outputURL: staging, fileType: .m4v) else { return false }
        let settings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: Int(size.width),
            AVVideoHeightKey: Int(size.height),
            AVVideoCompressionPropertiesKey: [
                AVVideoAverageBitRateKey: 3_000_000,
                AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
                AVVideoMaxKeyFrameIntervalKey: 60,
            ],
        ]
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
        input.expectsMediaDataInRealTime = false
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(
            assetWriterInput: input,
            sourcePixelBufferAttributes: [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
                kCVPixelBufferWidthKey as String: Int(size.width),
                kCVPixelBufferHeightKey as String: Int(size.height),
            ])
        guard writer.canAdd(input) else { return false }
        writer.add(input)
        guard writer.startWriting(), let pool = adaptor.pixelBufferPool else { return false }
        writer.startSession(atSourceTime: .zero)
        var pixelBuffer: CVPixelBuffer?
        guard CVPixelBufferPoolCreatePixelBuffer(nil, pool, &pixelBuffer) == kCVReturnSuccess,
              let pixelBuffer else { return false }
        CVPixelBufferLockBaseAddress(pixelBuffer, [])
        defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, []) }
        guard let base = CVPixelBufferGetBaseAddress(pixelBuffer),
              let context = CGContext(data: base,
                                      width: Int(size.width), height: Int(size.height),
                                      bitsPerComponent: 8,
                                      bytesPerRow: CVPixelBufferGetBytesPerRow(pixelBuffer),
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue
                                        | CGBitmapInfo.byteOrder32Little.rawValue) else { return false }
        context.draw(image, in: CGRect(origin: .zero, size: size))
        let frameDuration = CMTime(value: 1, timescale: fps)
        for index in 0..<frameCount {
            while !input.isReadyForMoreMediaData, writer.status == .writing {
                try? await Task.sleep(nanoseconds: 5_000_000)
            }
            guard writer.status == .writing,
                  adaptor.append(pixelBuffer,
                                 withPresentationTime: CMTimeMultiply(frameDuration, multiplier: Int32(index))) else {
                writer.cancelWriting()
                try? FileManager.default.removeItem(at: staging)
                return false
            }
        }
        input.markAsFinished()
        await writer.finishWriting()
        guard writer.status == .completed else {
            try? FileManager.default.removeItem(at: staging)
            return false
        }
        try? FileManager.default.removeItem(at: output)
        guard (try? FileManager.default.moveItem(at: staging, to: output)) != nil,
              LyricVideoRenderer.isPlayableM4V(output) else {
            try? FileManager.default.removeItem(at: staging)
            try? FileManager.default.removeItem(at: output)
            return false
        }
        return true
    }
}
