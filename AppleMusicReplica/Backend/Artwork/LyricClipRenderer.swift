import AVFoundation
import CoreGraphics
import QuartzCore
import UIKit

enum LyricClipRenderer {
    enum ClipResult {
        case ready(URL)
        case noArt
        case failed
    }

    static func frozenName(trackID: String, bgKey: String, index: Int) -> String {
        "\(safe(trackID))-\(version)-\(bgKey)-\(index)-f.m4v"
    }
    static let size = CGSize(width: 1170, height: 1560)
    static let version = "c9"

    typealias Line = (time: TimeInterval, text: String, translation: String?)


    nonisolated static func safe(_ id: String) -> String {
        id.map { $0.isLetter || $0.isNumber ? $0 : "_" }.reduce(into: "") { $0.append($1) }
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
        "\(safe(trackID))-\(version)-\(bgKey)-s\(index).m4v"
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
        if let motion {
            let probe = AVURLAsset(url: motion)
            guard (try? await probe.loadTracks(withMediaType: .video).first) != nil,
                  ((try? await probe.load(.duration).seconds) ?? 0) > 0.5 else {
                ArtworkDiary.note("clip no-art (motion not ready) \(name)")
                return .noArt
            }
        }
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
        return .ready(staging)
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
        func run<T: Sendable>(_ body: @Sendable () async -> T) async -> T { await body() }
    }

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
            let natural = (try? await track.load(.naturalSize)) ?? CGSize(width: W, height: H)
            let scale = max(W / natural.width, H / natural.height)
            let layerInstruction = AVMutableVideoCompositionLayerInstruction(assetTrack: compTrack)
            layerInstruction.setTransform(CGAffineTransform(a: scale, b: 0, c: 0, d: scale,
                                                            tx: (W - natural.width * scale) / 2,
                                                            ty: (H - natural.height * scale) / 2),
                                          at: .zero)
            instruction.layerInstructions = [layerInstruction]
        } else {
            guard let compTrack = composition.addMutableTrack(withMediaType: .video,
                                                              preferredTrackID: kCMPersistentTrackID_Invalid) else {
                return false
            }
            compTrack.insertEmptyTimeRange(CMTimeRange(start: .zero,
                                                       duration: CMTime(seconds: length, preferredTimescale: 600)))
        }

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
                parent.addSublayer(bg)
            }
            let dim = CALayer()
            dim.frame = parent.frame
            dim.backgroundColor = UIColor.black.withAlphaComponent(0.45).cgColor
            parent.addSublayer(dim)
        } else {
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
        let probe = AVURLAsset(url: output)
        guard let tracks = try? await probe.loadTracks(withMediaType: .video),
              !tracks.isEmpty,
              ((try? await probe.load(.duration).seconds) ?? 0) > 0.5 else {
            ArtworkDiary.note("clip export invalid \(output.lastPathComponent)")
            return false
        }
        return true
    }


    private struct Spec {
        let text: String
        let size: CGFloat
        let weight: String
        let alpha: Float
        let yCenter: CGFloat
        let main: Bool
    }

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
