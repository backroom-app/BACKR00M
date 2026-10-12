import AVFoundation
import CoreGraphics
import QuartzCore
import UIKit

/// Short just-in-time lyric clips: one arrival per clip, GPU-composited.
///
/// The old engine baked a whole-song master on the CPU (full CoreGraphics
/// layout + raster per frame — minutes per song, usually cancelled by a
/// skip). This one renders only the line being sung: a 4–25 s clip exported
/// through `AVVideoCompositionCoreAnimationTool`, where the words are
/// `CATextLayer`s the GPU composites at export. A clip costs seconds, the
/// next line's clip prefetches while the current one plays, and only the
/// first line of a session ever waits.
///
/// Choreography mirrors the old engine exactly (inset 91, 90 px bold lines
/// at 0.52±pitch, 46 px translation in its 0.70 slot), so a clip and the old
/// masters are indistinguishable on the lock screen.
enum LyricClipRenderer {
    /// What one export attempt produced. `noArt` is distinct from `failed`:
    /// the bake ran but the cover hadn't arrived, so the file must NOT be
    /// cached (words-on-black would serve until a version bump) and the
    /// retry cools briefly instead of for half a minute.
    enum ClipResult {
        case ready(URL)
        case noArt
        case failed
    }

    /// The frozen twin of a line's clip: same recipe tag, `-f` suffix. Pause
    /// serves this file; the recipe version rides along so layout changes
    /// re-bake the twins too.
    static func frozenName(trackID: String, bgKey: String, index: Int) -> String {
        "\(safe(trackID))-\(version)-\(bgKey)-\(index)-f.m4v"
    }
    /// The slot's aspect, exactly: what the 3:4 animated key fills.
    static let size = CGSize(width: 1170, height: 1560)
    /// Clip file generation: new names obsolete the whole-song masters.
    // Bumped when the clip recipe changes so stale clips re-bake instead
    // of serving (c9: motion bakes on the CPU engine like cover — the
    // GPU export session threw Cannot Save and wrote moov-less files).
    static let version = "c9"

    typealias Line = (time: TimeInterval, text: String, translation: String?)

    // MARK: - Clip identity

    nonisolated static func safe(_ id: String) -> String {
        id.map { $0.isLetter || $0.isNumber ? $0 : "_" }.reduce(into: "") { $0.append($1) }
    }

    /// Windows tile the lyric timeline deterministically from line 0: every
    /// push maps the playhead to the same window, so a song has one file per
    /// ~30 s and normal playback needs no cuts at all. A window closes at
    /// the first line start past the target (never mid-slide — splits are
    /// always AT line starts), with a hard cap bounding bake cost; it ends
    /// 1.5 s past the NEXT window's first line, so the outgoing file still
    /// plays (settled) while the swap lands.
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

    nonisolated static func clipRange(lines: [Line], index: Int, duration: TimeInterval) -> (start: TimeInterval, end: TimeInterval) {
        let t = lines[index].time
        let start = max(0, t - 0.4)
        var end: TimeInterval
        if index + 1 < lines.count {
            end = min(duration, lines[index + 1].time + 0.6)
        } else {
            end = min(duration, t + 25)
        }
        if end < start + 4 { end = min(duration, start + 4) }
        if end <= start { end = start + 1 }
        return (start, end)
    }

    nonisolated static func clipName(trackID: String, bgKey: String, index: Int) -> String {
        // `index` is its window's first line: one file per ~30 s of lyrics.
        "\(safe(trackID))-\(version)-\(bgKey)-s\(index).m4v"
    }

    // MARK: - Export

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
        // Cover files are per window (named by first line); motion files are
        // per line — the CPU engine draws every motion frame, so stretches
        // stay short (2-8 s), and the dedupe name must be the file about to
        // bake, or every line of a window exports the same file concurrently.
        let fileIndex = motion == nil
            ? segment(at: index, lines: lines, duration: duration).first
            : index
        let name = clipName(trackID: trackID, bgKey: bgKey, index: fileIndex)
        let output = folder.appendingPathComponent(name)
        if FileManager.default.fileExists(atPath: output.path),
           LyricVideoRenderer.isPlayableM4V(output) { return .ready(output) }
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let staging = folder.appendingPathComponent(name.replacingOccurrences(of: ".m4v", with: ".partial.m4v"))
        try? FileManager.default.removeItem(at: staging)

        let seg = segment(at: index, lines: lines, duration: duration)
        let mrange = motionLineRange(lines: lines, index: index, duration: duration)
        let range = motion == nil ? (start: seg.start, end: seg.end)
                                  : (start: mrange.start, end: mrange.end)
        let began = Date()
        ArtworkDiary.note("clip started \(name) len=\(String(format: "%.1f", range.end - range.start))s")
        // A motion asset that hasn't finished downloading fails track loads
        // instantly — that is "not yet", not broken, so it cools like
        // no-art (6 s) instead of dying for 30 s and leaving the opening
        // window a still forever.
        if let motion {
            let probe = AVURLAsset(url: motion)
            guard (try? await probe.loadTracks(withMediaType: .video).first) != nil,
                  ((try? await probe.load(.duration).seconds) ?? 0) > 0.5 else {
                ArtworkDiary.note("clip no-art (motion not ready) \(name)")
                return .noArt
            }
        }
        // Cover windows bake through the proven CPU writer (one composed
        // frame per line plus holds); motion lines go through the same writer
        // with the motion asset's own frames behind the words. The GPU
        // export session this replaced threw Cannot Save on the phone and
        // wrote moov-less files — the writer path is what ships.
        let staged: Bool
        if let motion {
            let motionResult = await renderMotion(lines: lines, range: range, motion: motion,
                                                  to: staging, cancel: cancel)
            guard case .ready = motionResult else { return motionResult }
            staged = true
        } else {
            let coverResult = await renderCover(lines: lines, range: range, coverURL: coverURL,
                                                to: staging, cancel: cancel)
            guard case .ready = coverResult else { return coverResult }
            staged = true
        }
        guard staged else {
            try? FileManager.default.removeItem(at: staging)
            ArtworkDiary.note("clip FAILED \(name)")
            return .failed
        }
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
        return .ready(output)
    }

    /// Clips for other lines age out fast: the system holds the URL it is
    /// showing, so age is the only safe criterion (same rule the old slices
    /// used — deleting the newest instead pulled the file out mid-playback).
    nonisolated static func pruneClips(trackID: String, keeping output: URL, in folder: URL) {
        let prefix = "\(safe(trackID))-\(version)-"
        let cutoff = Date().addingTimeInterval(-300)
        guard let entries = try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: [.contentModificationDateKey]) else { return }
        for entry in entries {
            let entryName = entry.lastPathComponent
            let stale = (try? entry.resourceValues(forKeys: [.contentModificationDateKey]))?
                .contentModificationDate.map { $0 < cutoff } ?? false
            guard stale else { continue }
            if entry != output && (entryName.hasPrefix(prefix) || entryName.contains(".partial.m4v")) {
                try? FileManager.default.removeItem(at: entry)
            }
        }
    }

    /// One-time sweep: the whole-song masters (and their sidecars and slices)
    /// are obsolete — tens of MB per song that nothing reads anymore.
    nonisolated static func sweepMasters(in folder: URL) {
        guard let entries = try? FileManager.default.contentsOfDirectory(atPath: folder.path) else { return }
        for entryName in entries {
            if entryName.contains("-v1-") || entryName.contains("-v2-") || entryName.contains("-v3-")
                || entryName.contains("-v4-") || entryName.contains("-v5-") || entryName.contains("-v6-")
                || entryName.contains("-c7-") || entryName.contains("-c8-")
                || entryName.hasPrefix("cut-") || entryName.hasSuffix(".len")
                // Whole-song masters from before versions existed carry no
                // version infix (`<id>-cover.m4v`); clips do (`-c1-`).
                || (!entryName.contains("-\(version)-")
                    && (entryName.hasSuffix("-cover.m4v")
                        || entryName.hasSuffix("-motion.m4v")
                        || entryName.hasSuffix("-none.m4v"))) {
                try? FileManager.default.removeItem(at: folder.appendingPathComponent(entryName))
            }
        }
    }

    /// Cover clips bake through the proven CPU writer: one composed frame
    /// per line plus holds (the engine's bakeable path), with the lyrics
    /// shifted so the clip's first frame is lyric-time zero. A few seconds
    /// of video means a handful of baked frames — sub-second work — with
    /// pixel-identical choreography to the old whole-song masters.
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
            // Baked fine but the cover hadn't arrived: delete the black
            // bake so it can never serve, and report no-art for a short
            // cool instead of the failure backoff.
            try? FileManager.default.removeItem(at: staging)
            ArtworkDiary.note("clip no-art")
            return .noArt
        }
        return .ready(staging)
    }

    /// One line's motion stretch: arrival lead, through the next line + 1 s,
    /// capped — the CPU engine draws every motion frame, so stretches stay
    /// short (Vitrine, the shipped reference for this job, writes 2-8 s).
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
        func run<T: Sendable>(_ body: @Sendable () async -> T) async -> T { await body() }
    }

    /// Race `body` against `seconds`: a stuck media call resolves on the
    /// first completion instead of hanging the bake (and the gate) forever.
    /// The loser is cancelled — the engine checks Task.isCancelled on every
    /// frame, so an abandoned render dies instead of leaking on.
    private static func withTimeout<T: Sendable>(_ seconds: TimeInterval,
                                                _ body: @Sendable @escaping () async -> T) async -> T? {
        await withTaskGroup(of: T?.self, returning: T?.self) { group in
            group.addTask { await body() }
            group.addTask {
                try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
                return nil
            }
            for await value in group {
                group.cancelAll()
                return value
            }
            return nil
        }
    }

    /// One line over motion, baked on the CPU engine with the motion asset's
    /// own frames behind the words. The engine probes the first motion frame
    /// up front, so no URL back means the asset is still downloading, not
    /// broken — a short cool, like no-art.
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
        let outcome = await MotionGate.shared.run {
            await withTimeout(25) {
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
        return .ready(staging)
    }

    /// A frozen fullscreen frame: one settled image held for the whole
    /// length. What pause serves — the slot stays video (fullscreen) with
    /// nothing moving. Same writer settings as the engine bakes.
    static func freezeFrame(image: CGImage, length: TimeInterval, to output: URL) async -> Bool {
        let seconds = min(max(length, 1), 30)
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
            while !input.isReadyForMoreMediaData { try? await Task.sleep(nanoseconds: 5_000_000) }
            guard adaptor.append(pixelBuffer,
                                 withPresentationTime: CMTimeMultiply(frameDuration, multiplier: Int32(index))) else {
                writer.cancelWriting()
                try? FileManager.default.removeItem(at: staging)
                return false
            }
        }
        input.markAsFinished()
        await LyricVideoRenderer.finish(writer)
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

    // MARK: - Composition

    private static func render(lines: [Line],
                               first: Int,
                               last: Int,
                               range: (start: TimeInterval, end: TimeInterval),
                               cover: CGImage?,
                               motion: URL?,
                               to output: URL) async -> Bool {
        ArtworkDiary.note("clip render lines=\(first)..\(last) len=\(String(format: "%.1f", range.end - range.start))s \(output.lastPathComponent)")
        let W = size.width, H = size.height
        let length = range.end - range.start
        let composition = AVMutableComposition()
        let instruction = AVMutableVideoCompositionInstruction()
        instruction.timeRange = CMTimeRange(start: .zero, duration: CMTime(seconds: length, preferredTimescale: 600))

        if let motion {
            let asset = AVURLAsset(url: motion)
            guard let track = try? await asset.loadTracks(withMediaType: .video).first,
                  let compTrack = composition.addMutableTrack(withMediaType: .video,
                                                              preferredTrackID: kCMPersistentTrackID_Invalid),
                  let motionSeconds = try? await asset.load(.duration).seconds,
                  motionSeconds > 0.5 else {
                return false
            }
            // The motion asset is a short loop; the line's song-time is NOT
            // an offset into it. Past the asset's end the insert clamps to
            // black — which is how late-line clips baked as words over
            // nothing. Wrap the start and tile the loop to fill the clip.
            do {
                var src = range.start.truncatingRemainder(dividingBy: motionSeconds)
                var filled = 0.0
                while filled < length {
                    let seg = min(motionSeconds - src, length - filled)
                    try compTrack.insertTimeRange(CMTimeRange(start: CMTime(seconds: src, preferredTimescale: 600),
                                                              duration: CMTime(seconds: seg, preferredTimescale: 600)),
                                                  of: track, at: CMTime(seconds: filled, preferredTimescale: 600))
                    filled += seg
                    src = 0
                }
            } catch { return false }
            // Aspect-fill the motion frame into 3:4 on the GPU: the same crop
            // the old engine did per frame on the CPU.
            let natural = (try? await track.load(.naturalSize)) ?? CGSize(width: W, height: H)
            let scale = max(W / natural.width, H / natural.height)
            let layerInstruction = AVMutableVideoCompositionLayerInstruction(assetTrack: compTrack)
            layerInstruction.setTransform(CGAffineTransform(a: scale, b: 0, c: 0, d: scale,
                                                            tx: (W - natural.width * scale) / 2,
                                                            ty: (H - natural.height * scale) / 2),
                                          at: .zero)
            instruction.layerInstructions = [layerInstruction]
        } else {
            // No source video: the empty track carries the timeline, the
            // animation layers carry every pixel (the standard title-card
            // recipe — background art plus text, no asset required).
            guard let compTrack = composition.addMutableTrack(withMediaType: .video,
                                                              preferredTrackID: kCMPersistentTrackID_Invalid) else {
                return false
            }
            compTrack.insertEmptyTimeRange(CMTimeRange(start: .zero,
                                                       duration: CMTime(seconds: length, preferredTimescale: 600)))
        }

        // Layers: background art, dim, then the three-line choreography.
        let parent = CALayer()
        parent.frame = CGRect(x: 0, y: 0, width: W, height: H)
        let videoLayer = CALayer()
        videoLayer.frame = parent.frame
        parent.addSublayer(videoLayer)
        if motion == nil {
            parent.backgroundColor = UIColor.black.cgColor
            if let cover {
                let bg = CALayer()
                bg.frame = parent.frame
                bg.contents = cover
                bg.contentsGravity = .resizeAspectFill
                // Static aspect-fill: the cover sits still under the words.
                parent.addSublayer(bg)
            }
            let dim = CALayer()
            dim.frame = parent.frame
            dim.backgroundColor = UIColor.black.withAlphaComponent(0.45).cgColor
            parent.addSublayer(dim)
        } else {
            // Motion art varies; a light dim keeps the words readable without
            // dulling the picture.
            let dim = CALayer()
            dim.frame = parent.frame
            dim.backgroundColor = UIColor.black.withAlphaComponent(0.25).cgColor
            parent.addSublayer(dim)
        }
        addSegmentLayers(to: parent, lines: lines, first: first, last: last, range: range)

        let videoComposition = AVMutableVideoComposition()
        videoComposition.renderSize = size
        videoComposition.frameDuration = CMTime(value: 1, timescale: 30)
        videoComposition.instructions = [instruction]
        videoComposition.animationTool = AVVideoCompositionCoreAnimationTool(
            postProcessingAsVideoLayer: videoLayer, in: parent)

        guard let session = AVAssetExportSession(asset: composition,
                                                 presetName: AVAssetExportPresetHighestQuality) else {
            ArtworkDiary.note("clip export: no session \(output.lastPathComponent)")
            return false
        }
        session.videoComposition = videoComposition
        session.outputURL = output
        session.outputFileType = .m4v
        do {
            try await session.export(to: output, as: .m4v)
        } catch {
            ArtworkDiary.note("clip export threw \(output.lastPathComponent) \(error.localizedDescription)")
            return false
        }
        let status = session.status
        let size = (try? FileManager.default.attributesOfItem(atPath: output.path)[.size] as? Int) ?? -1
        ArtworkDiary.note("clip exported \(output.lastPathComponent) status=\(status.rawValue) size=\(size) err=\(session.error?.localizedDescription ?? "nil")")
        guard status == .completed, FileManager.default.fileExists(atPath: output.path) else { return false }
        // Trust nothing: a finished export can still be an un-decodable
        // container. Validate track + duration before the file may serve.
        let probe = AVURLAsset(url: output)
        guard let tracks = try? await probe.loadTracks(withMediaType: .video),
              !tracks.isEmpty,
              ((try? await probe.load(.duration).seconds) ?? 0) > 0.5 else {
            ArtworkDiary.note("clip export invalid \(output.lastPathComponent)")
            return false
        }
        return true
    }

    // MARK: - Text

    /// One stack entry: typography, placement, and whether it is the line
    /// itself arriving (cold-start fades) rather than context around it.
    private struct Spec {
        let text: String
        let size: CGFloat
        let weight: String
        let alpha: Float
        let yCenter: CGFloat
        let main: Bool
    }

    /// The measured stack for one line as data, centred on the current
    /// line's home: previous dim above, current white middle, next dim
    /// below, translation tucked under the current line. The tail slide and
    /// the next clip lay out from this same function, so the slide's end
    /// state is pixel-identical to the next clip's opening.
    private static func stackSpecs(lines: [Line], index: Int,
                                   midSlot: CGFloat, width: CGFloat) -> [Spec] {
        let gap: CGFloat = 34
        let lineFont = uiFont(size: 90, weight: "bold")
        let transFont = uiFont(size: 46, weight: "medium")
        let line = lines[index]
        let prevH = index > 0 ? measure(lines[index - 1].text, font: lineFont, width: width) : 0
        let curH = measure(line.text, font: lineFont, width: width)
        let nextH = index + 1 < lines.count ? measure(lines[index + 1].text, font: lineFont, width: width) : 0
        let transH = line.translation.flatMap { $0.isEmpty ? nil : measure($0, font: transFont, width: width) } ?? 0
        let stackH = prevH + curH + nextH + transH
            + (index > 0 ? gap : 0) + (index + 1 < lines.count ? gap : 0) + (transH > 0 ? gap : 0)
        var edge = midSlot + stackH / 2
        var out: [Spec] = []
        if index > 0 {
            out.append(Spec(text: lines[index - 1].text, size: 90, weight: "bold",
                            alpha: 0.4, yCenter: edge - prevH / 2, main: false))
            edge -= prevH + gap
        }
        out.append(Spec(text: line.text, size: 90, weight: "bold",
                        alpha: 1, yCenter: edge - curH / 2, main: true))
        edge -= curH
        if transH > 0, let translation = line.translation, !translation.isEmpty {
            edge -= gap
            out.append(Spec(text: translation, size: 46, weight: "medium",
                            alpha: 0.75, yCenter: edge - transH / 2, main: true))
            edge -= transH
        }
        if index + 1 < lines.count {
            edge -= gap
            out.append(Spec(text: lines[index + 1].text, size: 90, weight: "bold",
                            alpha: 0.4, yCenter: edge - nextH / 2, main: false))
        }
        return out
    }

    /// One window's full choreography: a stack per line, each rising in at
    /// its line and dissolving at the next — one 0.45 s gaussian (ease-in-out)
    /// move per handoff, every one baked inside the file so playback never
    /// cuts. Previous dim above, current white middle, next dim below.
    private static func addSegmentLayers(to parent: CALayer,
                                         lines: [Line],
                                         first: Int,
                                         last: Int,
                                         range: (start: TimeInterval, end: TimeInterval)) {
        let W = size.width, H = size.height
        let inset: CGFloat = 91
        let width = W - inset * 2
        let midSlot = H * (1 - 0.52)
        let gap: CGFloat = 34
        let ease = CAMediaTimingFunction(name: .easeInEaseOut)

        // Cold opens (song start, huge gaps, first bake) fade in where they
        // sit; a window arriving on the back of the previous window's seam
        // slide starts settled — the swap waits for the settle anyway.
        let lead = lines[first].time - range.start
        let playsArrival = (first == 0 || lines[first - 1].time < range.start - 24) && lead > 0.05

        for k in first...last {
            let specs = stackSpecs(lines: lines, index: k, midSlot: midSlot, width: width)
            let step = measure(lines[k].text, font: uiFont(size: 90, weight: "bold"), width: width) + gap
            for spec in specs {
                let layer = textLayer(spec.text, size: spec.size, weight: spec.weight,
                                      alpha: spec.alpha, yCenter: spec.yCenter, width: width, x: inset)
                if k == first, playsArrival, spec.main {
                    animateArrival(layer, at: lead, fromAlpha: spec.size >= 90 ? 0.25 : 0)
                } else if k > first, lines[k].time < range.end {
                    // Hidden until the rise: fillMode .both shows the
                    // from-values before the begin time.
                    let rise = CABasicAnimation(keyPath: "opacity")
                    rise.fromValue = 0
                    rise.toValue = spec.alpha
                    rise.beginTime = AVCoreAnimationBeginTimeAtZero + (lines[k].time - range.start)
                    rise.duration = 0.45
                    rise.timingFunction = ease
                    rise.fillMode = .both
                    rise.isRemovedOnCompletion = false
                    layer.add(rise, forKey: "slide-in-opacity")
                    let up = CABasicAnimation(keyPath: "position.y")
                    up.fromValue = layer.position.y - step
                    up.toValue = layer.position.y
                    up.beginTime = rise.beginTime
                    up.duration = 0.45
                    up.timingFunction = ease
                    up.fillMode = .both
                    up.isRemovedOnCompletion = false
                    layer.add(up, forKey: "slide-in-up")
                }
                if k < last, lines[k + 1].time < range.end {
                    let fade = CABasicAnimation(keyPath: "opacity")
                    fade.fromValue = spec.alpha
                    fade.toValue = 0
                    fade.beginTime = AVCoreAnimationBeginTimeAtZero + (lines[k + 1].time - range.start)
                    fade.duration = 0.45
                    fade.timingFunction = ease
                    fade.fillMode = .both
                    fade.isRemovedOnCompletion = false
                    layer.add(fade, forKey: "slide-out-opacity")
                    let up = CABasicAnimation(keyPath: "position.y")
                    up.fromValue = layer.position.y
                    up.toValue = layer.position.y + step
                    up.beginTime = fade.beginTime
                    up.duration = 0.45
                    up.timingFunction = ease
                    up.fillMode = .both
                    up.isRemovedOnCompletion = false
                    layer.add(up, forKey: "slide-out-up")
                }
                parent.addSublayer(layer)
            }
        }
    }

    private static func uiFont(size: CGFloat, weight: String) -> UIFont {
        weight == "bold" ? .boldSystemFont(ofSize: size) : .systemFont(ofSize: size, weight: .medium)
    }

    /// Wrapped height of one line at a font, the same number `textLayer`
    /// frames with — stack positions built from these can never collide.
    private static func measure(_ text: String, font: UIFont, width: CGFloat) -> CGFloat {
        max(font.lineHeight, ceil((text as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: font], context: nil).height))
    }

    private static func textLayer(_ text: String, size: CGFloat, weight: String,
                                  alpha: Float, yCenter: CGFloat, width: CGFloat, x: CGFloat) -> CATextLayer {
        let font = uiFont(size: size, weight: weight)
        let height = measure(text, font: font, width: width)
        let layer = CATextLayer()
        layer.frame = CGRect(x: x, y: yCenter - height / 2, width: width, height: height)
        layer.string = text
        if let cg = CGFont(font.fontName as CFString) {
            layer.font = cg
        } else {
            layer.font = CGFont((weight == "bold" ? "Helvetica-Bold" : "Helvetica") as CFString)
        }
        layer.fontSize = size
        layer.foregroundColor = UIColor.white.cgColor
        layer.alignmentMode = .left
        layer.isWrapped = true
        layer.truncationMode = .none
        layer.opacity = alpha
        return layer
    }

    /// The old engine's arrival: a 0.35 s fade with cubic ease-out. Position
    /// is never animated — a new line fades in where it sits.
    private static func animateArrival(_ layer: CALayer, at offset: TimeInterval, fromAlpha: Float = 0.25) {
        let fade = CABasicAnimation(keyPath: "opacity")
        fade.fromValue = fromAlpha
        fade.toValue = layer.opacity
        fade.duration = 0.2
        fade.beginTime = AVCoreAnimationBeginTimeAtZero + offset
        fade.timingFunction = CAMediaTimingFunction(name: .easeOut)
        fade.isRemovedOnCompletion = false
        fade.fillMode = .both
        layer.add(fade, forKey: "arrive-opacity")
    }

    private static func dimAt(_ layer: CALayer, to alpha: Float, at offset: TimeInterval) {
        let dim = CABasicAnimation(keyPath: "opacity")
        dim.toValue = alpha
        dim.duration = 0.2
        dim.beginTime = AVCoreAnimationBeginTimeAtZero + max(0, offset)
        dim.isRemovedOnCompletion = false
        dim.fillMode = .both
        layer.add(dim, forKey: "dim")
    }
}
