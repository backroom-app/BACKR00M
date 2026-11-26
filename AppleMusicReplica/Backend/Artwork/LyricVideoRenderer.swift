import AVFoundation
import CoreGraphics
import Foundation
import MediaPlayer
import UIKit

enum LyricVideoRenderer {
    static let size = CGSize(width: 1170, height: 1560)
    static let fps: Int32 = 30
    private static let maxSeconds: TimeInterval = 12 * 60

    enum Background: Sendable {
        case motion(URL)
        case cover(URL?)
        case none

        var key: String {
            switch self {
            case .motion: return "motion"
            case .cover: return "cover"
            case .none: return "none"
            }
        }

        var isMoving: Bool {
            if case .motion = self { return true }
            return false
        }
    }

    nonisolated static func render(lyrics: Lyrics,
                                   duration: TimeInterval,
                                   background: Background,
                                   to destination: URL,
                                   cancel: CancellationHandle) async -> (url: URL?, hadArt: Bool) {
        let lines = timeline(lyrics)
        let seconds = min(max(duration, 1), maxSeconds)
        let frameCount = Int((seconds * Double(fps)).rounded())
        guard frameCount > 1 else { return (nil, false) }

        try? FileManager.default.createDirectory(at: destination.deletingLastPathComponent(),
                                                 withIntermediateDirectories: true)
        let staging = destination.deletingPathExtension().appendingPathExtension("partial.m4v")
        try? FileManager.default.removeItem(at: staging)
        guard let writer = try? AVAssetWriter(outputURL: staging, fileType: .m4v) else {
            return (nil, false)
        }

        let settings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: Int(size.width),
            AVVideoHeightKey: Int(size.height),
            AVVideoCompressionPropertiesKey: [
                AVVideoAverageBitRateKey: 6_000_000,
                AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
                AVVideoMaxKeyFrameIntervalKey: Int(fps) * 2,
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
            ]
        )
        guard writer.canAdd(input) else { return (nil, false) }
        writer.add(input)
        guard writer.startWriting() else { return (nil, false) }
        writer.startSession(atSourceTime: .zero)

        let still: CGImage?
        if let direct = background.coverImage() {
            still = direct
        } else {
            still = await fetchedCover(for: background)
        }
        let frames = MotionFrames(url: background.motionURL())
        if background.isMoving {
            guard await frames.start(), await frames.first() != nil else {
                frames.close()
                ArtworkDiary.note("render skipped \(destination.lastPathComponent) motion yielded no frame")
                return (nil, false)
            }
        }
        let hadArt = still != nil
        let frameDuration = CMTime(value: 1, timescale: fps)

        var appended = 0
        var stop = "complete"
        let bakeable = !background.isMoving
        let scrim = Self.makeScrim()
        var overlays: [Int: CGImage] = [:]
        var lastMotion: CGImage?
        var reused = 0
        var dry = 0
        var tReader = 0.0
        var tDraw = 0.0
        var tEncode = 0.0
        var baked: (index: Int, pixels: [UInt8])?
        var held: CVPixelBuffer?
        var heldIndex = Int.min
        for index in 0..<frameCount {
            if cancel.isCancelled || Task.isCancelled { stop = "cancelled"; break }
            while !input.isReadyForMoreMediaData {
                if cancel.isCancelled || Task.isCancelled { break }
                try? await Task.sleep(nanoseconds: 5_000_000)
            }
            let time = Double(index) / Double(fps)
            let stamp = CMTimeMultiply(frameDuration, multiplier: Int32(index))

            if bakeable {
                let active = activeIndex(lines, at: time) ?? -1
                if heldIndex == active, let held {
                    guard adaptor.append(held, withPresentationTime: stamp) else {
                        stop = "append-failed:\(writer.error?.localizedDescription ?? "-")"
                        break
                    }
                    appended += 1
                    continue
                }
                if baked?.index != active, let pixels = bake(index: active, lines: lines, still: still) {
                    baked = (index: active, pixels: pixels)
                }
                if let baked, let buffer = frameBuffer(from: baked.pixels) {
                    held = buffer
                    heldIndex = active
                    guard adaptor.append(buffer, withPresentationTime: stamp) else {
                        stop = "append-failed:\(writer.error?.localizedDescription ?? "-")"
                        break
                    }
                    appended += 1
                    continue
                }
            }

            guard let pool = adaptor.pixelBufferPool else { stop = "no-pool"; break }
            var buffer: CVPixelBuffer?
            guard CVPixelBufferPoolCreatePixelBuffer(nil, pool, &buffer) == kCVReturnSuccess,
                  let buffer else { stop = "no-buffer"; break }
            let active = activeIndex(lines, at: time)
            var overlay: CGImage?
            if let active {
                let elapsed = time - lines[active].time
                let arrival = max(0, min(1, elapsed / 0.2))
                let sliding = active > 0 && elapsed >= 0 && elapsed < 0.45
                    && lines[active - 1].time >= time - 24
                if arrival >= 1 && !sliding {
                    if overlays[active] == nil {
                        if overlays.count > 3 { overlays.removeAll() }
                        overlays[active] = overlayImage(index: active, lines: lines)
                    }
                    overlay = overlays[active]
                }
            }
            var motionFrame: CGImage?
            let r0 = Date()
            if index % 2 == 0 || lastMotion == nil {
                if let fresh = frames.next() { lastMotion = fresh; motionFrame = fresh }
                else if let last = lastMotion { motionFrame = last; reused += 1 }
                else { dry += 1 }
            } else {
                motionFrame = lastMotion; reused += 1
            }
            tReader += Date().timeIntervalSince(r0)
            let d0 = Date()
            draw(into: buffer,
                 time: time,
                 lines: lines,
                 still: still,
                 motionFrame: motionFrame,
                 overlay: overlay,
                 scrim: scrim)
            tDraw += Date().timeIntervalSince(d0)
            let e0 = Date()
            guard adaptor.append(buffer, withPresentationTime: stamp) else {
                stop = "append-failed:\(writer.error?.localizedDescription ?? "-")"
                break
            }
            tEncode += Date().timeIntervalSince(e0)
            appended += 1
        }

        frames.close()
        input.markAsFinished()
        guard appended == frameCount, !cancel.isCancelled, !Task.isCancelled else {
            writer.cancelWriting()
            try? FileManager.default.removeItem(at: staging)
            let err = writer.error as NSError?
            ArtworkDiary.note("render aborted \(destination.lastPathComponent) \(appended)/\(frameCount) \(stop) rd=\(String(format: "%.1f", tReader))s dw=\(String(format: "%.1f", tDraw))s en=\(String(format: "%.1f", tEncode))s writer=\(writer.status.rawValue):\(err?.domain ?? "-"):\(err?.code ?? 0)")
            return (nil, hadArt)
        }
        await finish(writer)
        guard writer.status == .completed else {
            try? FileManager.default.removeItem(at: staging)
            ArtworkDiary.note("render failed \(destination.lastPathComponent) status=\(writer.status.rawValue) \(writer.error?.localizedDescription ?? "-")")
            return (nil, hadArt)
        }
        try? FileManager.default.removeItem(at: destination)
        guard (try? FileManager.default.moveItem(at: staging, to: destination)) != nil else { return (nil, hadArt) }
        ArtworkDiary.note("render ok \(destination.lastPathComponent) frames=\(appended) reused=\(reused) dry=\(dry) rd=\(String(format: "%.1f", tReader))s dw=\(String(format: "%.1f", tDraw))s en=\(String(format: "%.1f", tEncode))s")
        return (destination, hadArt)
    }

    /// Whether an m4v on disk is finished, judged by its moov atom — which
    /// AVAssetWriter writes last. One seek and a short read: this runs on the
    /// synchronous provider path. Deliberately blunt, because a false negative
    /// only costs a re-render while a false positive is a dead video.
    nonisolated static func isPlayableM4V(_ url: URL) -> Bool {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return false }
        defer { try? handle.close() }
        guard let size = try? handle.seekToEnd(), size > 0 else { return false }
        let window: UInt64 = 262_144
        let start = size > window ? size - window : 0
        guard (try? handle.seek(toOffset: start)) != nil,
              let data = try? handle.read(upToCount: Int(size - start)) else { return false }
        return data.range(of: Data("moov".utf8)) != nil
    }

    nonisolated private static func fetchedCover(for background: Background) async -> CGImage? {
        guard case .cover(let url) = background, let url else { return nil }
        var request = URLRequest(url: SearchHTTP.artworkSized(url.absoluteString, to: 1400) ?? url)
        request.timeoutInterval = 15
        guard let (data, _) = try? await URLSession.shared.data(for: request) else {
            ArtworkDiary.note("cover fetch FAILED \(url.absoluteString.suffix(48))")
            return nil
        }
        ArtworkDiary.note("cover fetch ok \(data.count) bytes")
        return UIImage(data: data)?.cgImage
    }

    nonisolated static func timeline(_ lyrics: Lyrics) -> [(time: TimeInterval, text: String, translation: String?)] {
        lyrics.lines
            .compactMap { line in
                guard let time = line.time else { return nil }
                let text = line.text.trimmingCharacters(in: .whitespacesAndNewlines)
                return (time, text, line.translation)
            }
            .sorted { $0.time < $1.time }
    }


    nonisolated static func frameImage(lines: [(time: TimeInterval, text: String, translation: String?)],
                                       at time: TimeInterval,
                                       still: CGImage?) -> CGImage? {
        guard let context = CGContext(data: nil,
                                      width: Int(size.width), height: Int(size.height),
                                      bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue
                                        | CGBitmapInfo.byteOrder32Little.rawValue) else { return nil }
        compose(into: context, time: time, lines: lines, still: still, motionFrame: nil)
        return context.makeImage()
    }

    private nonisolated static func draw(into buffer: CVPixelBuffer,
                                         time: TimeInterval,
                                         lines: [(time: TimeInterval, text: String, translation: String?)],
                                         still: CGImage?,
                                         motionFrame: CGImage?,
                                         overlay: CGImage?,
                                         scrim: CGGradient?) {
        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
        guard let base = CVPixelBufferGetBaseAddress(buffer),
              let context = CGContext(data: base,
                                      width: Int(size.width),
                                      height: Int(size.height),
                                      bitsPerComponent: 8,
                                      bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue
                                          | CGBitmapInfo.byteOrder32Little.rawValue) else { return }
        compose(into: context,
                time: time,
                lines: lines,
                still: still,
                motionFrame: motionFrame,
                overlay: overlay,
                scrim: scrim)
    }

    private nonisolated static func makeScrim() -> CGGradient? {
        let colors = [UIColor.black.withAlphaComponent(0.62).cgColor,
                      UIColor.black.withAlphaComponent(0.12).cgColor,
                      UIColor.black.withAlphaComponent(0.62).cgColor] as CFArray
        return CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                          colors: colors,
                          locations: [0, 0.5, 1])
    }

    private nonisolated static func drawWords(_ items: [LyricItem], width: CGFloat) {
        for item in items {
            draw(item.text, at: item.centerY / size.height, width: width, font: item.font,
                 color: UIColor.white.withAlphaComponent(item.alpha))
        }
    }

    private nonisolated static func overlayImage(index: Int,
                                                 lines: [(time: TimeInterval, text: String, translation: String?)]) -> CGImage? {
        let width = size.width - 91 * 2
        let items = stackItems(lines: lines, index: index, width: width, eased: 1)
        let rowBytes = Int(size.width) * 4
        var pixels = [UInt8](repeating: 0, count: rowBytes * Int(size.height))
        return pixels.withUnsafeMutableBytes { raw -> CGImage? in
            guard let context = CGContext(data: raw.baseAddress,
                                          width: Int(size.width),
                                          height: Int(size.height),
                                          bitsPerComponent: 8,
                                          bytesPerRow: rowBytes,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue
                                              | CGBitmapInfo.byteOrder32Little.rawValue) else { return nil }
            context.translateBy(x: 0, y: size.height)
            context.scaleBy(x: 1, y: -1)
            if let scrim = makeScrim() {
                context.drawLinearGradient(scrim,
                                           start: CGPoint(x: 0, y: size.height),
                                           end: CGPoint(x: 0, y: 0),
                                           options: [])
            }
            UIGraphicsPushContext(context)
            drawWords(items, width: width)
            UIGraphicsPopContext()
            return context.makeImage()
        }
    }

    private nonisolated static func compose(into context: CGContext,
                                            time: TimeInterval,
                                            lines: [(time: TimeInterval, text: String, translation: String?)],
                                            still: CGImage?,
                                            motionFrame: CGImage?,
                                            overlay: CGImage? = nil,
                                            scrim: CGGradient? = nil) {

        context.translateBy(x: 0, y: size.height)
        context.scaleBy(x: 1, y: -1)

        let frame = CGRect(origin: .zero, size: size)
        context.setFillColor(UIColor.black.cgColor)
        context.fill(frame)

        if let image = motionFrame {
            let rect = Self.fill(CGSize(width: image.width, height: image.height))
            context.saveGState()
            context.translateBy(x: 0, y: rect.midY * 2)
            context.scaleBy(x: 1, y: -1)
            context.draw(image, in: rect)
            context.restoreGState()
        } else if let still {
            let rect = Self.fill(CGSize(width: still.width, height: still.height), into: size)
            ArtworkDiary.note("frame art \(still.width)x\(still.height) -> rect \(Int(rect.width))x\(Int(rect.height)) at \(Int(rect.minX)),\(Int(rect.minY))")
            context.saveGState()
            context.translateBy(x: 0, y: rect.midY * 2)
            context.scaleBy(x: 1, y: -1)
            context.draw(still, in: rect)
            context.restoreGState()
        }

        if let overlay {
            context.saveGState()
            context.translateBy(x: 0, y: size.height)
            context.scaleBy(x: 1, y: -1)
            context.draw(overlay, in: frame)
            context.restoreGState()
            return
        }
        context.saveGState()
        if let scrim = scrim ?? Self.makeScrim() {
            context.drawLinearGradient(scrim,
                                       start: CGPoint(x: 0, y: size.height),
                                       end: CGPoint(x: 0, y: 0),
                                       options: [])
        }
        context.restoreGState()

        // Text through UIKit: it gives wrapped, centred lines with the system
        // font for free, and `pushContext` is what makes that legal in a raw
        // CGContext.
        UIGraphicsPushContext(context)
        defer { UIGraphicsPopContext() }

        let inset: CGFloat = 91
        let width = size.width - inset * 2
        guard let index = activeIndex(lines, at: time) else { return }
        let current = lines[index]
        let previous = index > 0 ? lines[index - 1] : nil
        let next = index + 1 < lines.count ? lines[index + 1] : nil

        let elapsed = time - current.time
        let slideLen = 0.45
        let sliding = index > 0 && elapsed >= 0 && elapsed < slideLen
            && lines[index - 1].time >= time - 24
        let items: [LyricItem]
        if sliding {
            let progress = CGFloat(0.5 - 0.5 * cos(.pi * elapsed / slideLen))
            items = Self.mergeSlide(old: stackItems(lines: lines, index: index - 1, width: width, eased: 1),
                                    new: stackItems(lines: lines, index: index, width: width, eased: 1),
                                    p: progress)
        } else {
            let arrival = max(0, min(1, elapsed / 0.2))
            items = stackItems(lines: lines, index: index, width: width,
                               eased: 1 - pow(1 - arrival, 3))
        }
        drawWords(items, width: width)
    }

    nonisolated private static func fill(_ art: CGSize, into framed: CGSize? = nil) -> CGRect {
        let box = framed ?? size
        let artAspect = art.width / max(art.height, 1)
        let boxAspect = box.width / max(box.height, 1)
        let target = artAspect > boxAspect
            ? CGSize(width: box.height * artAspect, height: box.height)
            : CGSize(width: box.width, height: box.width / artAspect)
        return CGRect(x: (size.width - target.width) / 2,
                      y: (size.height - target.height) / 2,
                      width: target.width,
                      height: target.height)
    }

    /// A standalone buffer holding one baked frame, to be appended to the
    /// encoder as many times as that line lasts. Deliberately not from the
    /// adaptor's pool: this buffer is held for the length of a line, and a pool
    /// buffer held that long starves the pool.
    nonisolated private static func frameBuffer(from pixels: [UInt8]) -> CVPixelBuffer? {
        var buffer: CVPixelBuffer?
        let attributes: [String: Any] = [
            kCVPixelBufferCGImageCompatibilityKey as String: true,
            kCVPixelBufferCGBitmapContextCompatibilityKey as String: true,
        ]
        guard CVPixelBufferCreate(nil,
                                  Int(size.width),
                                  Int(size.height),
                                  kCVPixelFormatType_32BGRA,
                                  attributes as CFDictionary,
                                  &buffer) == kCVReturnSuccess,
              let buffer else { return nil }
        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
        let rowBytes = Int(size.width) * 4
        guard let base = CVPixelBufferGetBaseAddress(buffer),
              pixels.count == rowBytes * Int(size.height) else { return nil }
        let stride = CVPixelBufferGetBytesPerRow(buffer)
        pixels.withUnsafeBytes { source in
            guard let from = source.baseAddress else { return }
            for row in 0..<Int(size.height) {
                memcpy(base.advanced(by: row * stride), from.advanced(by: row * rowBytes), rowBytes)
            }
        }
        return buffer
    }

    nonisolated private static func bake(index: Int,
                                         lines: [(time: TimeInterval, text: String, translation: String?)],
                                         still: CGImage?) -> [UInt8]? {
        let rowBytes = Int(size.width) * 4
        var pixels = [UInt8](repeating: 0, count: rowBytes * Int(size.height))
        let settled = lines.indices.contains(index) ? lines[index].time + 1 : 0
        let made: Bool = pixels.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(data: raw.baseAddress,
                                          width: Int(size.width),
                                          height: Int(size.height),
                                          bitsPerComponent: 8,
                                          bytesPerRow: rowBytes,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue
                                              | CGBitmapInfo.byteOrder32Little.rawValue) else { return false }
            compose(into: context, time: settled, lines: lines, still: still, motionFrame: nil)
            return true
        }
        return made ? pixels : nil
    }

    private struct LyricItem {
        let line: Int
        let trans: Bool
        let text: String
        let font: UIFont
        let centerY: CGFloat
        let alpha: CGFloat
    }

    private nonisolated static func stackItems(lines: [(time: TimeInterval, text: String, translation: String?)],
                                               index: Int,
                                               width: CGFloat,
                                               eased: CGFloat) -> [LyricItem] {
        let lineFont = UIFont.systemFont(ofSize: 90, weight: .bold)
        let transFont = UIFont.systemFont(ofSize: 46, weight: .medium)
        let gap: CGFloat = 34
        let current = lines[index]
        let prevH = index > 0 ? height(of: lines[index - 1].text, width: width, font: lineFont) : 0
        let curH = height(of: current.text, width: width, font: lineFont)
        let nextH = index + 1 < lines.count ? height(of: lines[index + 1].text, width: width, font: lineFont) : 0
        let transH = current.translation.flatMap { $0.isEmpty ? nil : height(of: $0, width: width, font: transFont) } ?? 0
        var edge = 0.52 * size.height
            - (prevH + curH + nextH + transH
                + (index > 0 ? gap : 0) + (index + 1 < lines.count ? gap : 0)
                + (transH > 0 ? gap : 0)) / 2
        var out: [LyricItem] = []
        if index > 0 {
            out.append(LyricItem(line: index - 1, trans: false, text: lines[index - 1].text,
                                 font: lineFont, centerY: edge + prevH / 2, alpha: 0.4))
            edge += prevH + gap
        }
        out.append(LyricItem(line: index, trans: false, text: current.text,
                             font: lineFont, centerY: edge + curH / 2, alpha: 0.25 + 0.75 * eased))
        edge += curH
        if transH > 0, let translation = current.translation, !translation.isEmpty {
            edge += gap
            out.append(LyricItem(line: index, trans: true, text: translation,
                                 font: transFont, centerY: edge + transH / 2, alpha: 0.75 * eased))
            edge += transH
        }
        if index + 1 < lines.count {
            edge += gap
            out.append(LyricItem(line: index + 1, trans: false, text: lines[index + 1].text,
                                 font: lineFont, centerY: edge + nextH / 2, alpha: 0.4))
        }
        return out
    }

    private nonisolated static func mergeSlide(old: [LyricItem], new: [LyricItem], p: CGFloat) -> [LyricItem] {
        let step: CGFloat = 170
        var leftover: [String: LyricItem] = [:]
        for item in old { leftover["\(item.line)\(item.trans ? "t" : "m")"] = item }
        var out: [LyricItem] = []
        for item in new {
            let key = "\(item.line)\(item.trans ? "t" : "m")"
            if let o = leftover.removeValue(forKey: key) {
                out.append(LyricItem(line: item.line, trans: item.trans, text: item.text, font: item.font,
                                     centerY: o.centerY + (item.centerY - o.centerY) * p,
                                     alpha: o.alpha + (item.alpha - o.alpha) * p))
            } else {
                out.append(LyricItem(line: item.line, trans: item.trans, text: item.text, font: item.font,
                                     centerY: item.centerY + step * (1 - p),
                                     alpha: item.alpha * p))
            }
        }
        for o in leftover.values {
            out.append(LyricItem(line: o.line, trans: o.trans, text: o.text, font: o.font,
                                 centerY: o.centerY - step * p,
                                 alpha: o.alpha * (1 - p)))
        }
        return out
    }

    private nonisolated static func height(of text: String, width: CGFloat, font: UIFont) -> CGFloat {
        guard !text.isEmpty else { return 0 }
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .left
        paragraph.lineBreakMode = .byWordWrapping
        let string = NSAttributedString(string: text,
                                        attributes: [.font: font, .paragraphStyle: paragraph])
        return ceil(string.boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude),
                                        options: [.usesLineFragmentOrigin, .usesFontLeading],
                                        context: nil).height)
    }

    private nonisolated static func draw(_ text: String,
                                         at y: CGFloat,
                                         width: CGFloat,
                                         font: UIFont,
                                         color: UIColor) {
        guard !text.isEmpty else { return }
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .left
        paragraph.lineBreakMode = .byWordWrapping
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font, .foregroundColor: color, .paragraphStyle: paragraph,
        ]
        let string = NSAttributedString(string: text, attributes: attributes)
        let bounds = string.boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude),
                                        options: [.usesLineFragmentOrigin, .usesFontLeading],
                                        context: nil)
        let rect = CGRect(x: (size.width - width) / 2,
                          y: size.height * y - bounds.height / 2,
                          width: width,
                          height: bounds.height)
        string.draw(with: rect, options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
    }

    nonisolated static func activeIndex(_ lines: [(time: TimeInterval, text: String, translation: String?)],
                                        at time: TimeInterval) -> Int? {
        var best: (index: Int, time: TimeInterval)?
        for (index, line) in lines.enumerated() {
            guard line.time <= time + 0.08 else { continue }
            if best == nil || line.time >= best!.time { best = (index, line.time) }
        }
        return best?.index
    }

    nonisolated static func finish(_ writer: AVAssetWriter) async {
        await withCheckedContinuation { continuation in
            writer.finishWriting { continuation.resume() }
        }
    }


    private final class MotionFrames: @unchecked Sendable {
        private let asset: AVURLAsset?
        private var track: AVAssetTrack?
        private var reader: AVAssetReader?
        private var output: AVAssetReaderTrackOutput?

        init(url: URL?) {
            asset = url.map { AVURLAsset(url: $0) }
        }

        func start() async -> Bool {
            if output != nil { return true }
            guard let asset else {
                ArtworkDiary.note("motion start: no url"); return false
            }
            let tracks = (try? await asset.loadTracks(withMediaType: .video)) ?? []
            guard let track = tracks.first else {
                ArtworkDiary.note("motion start: no tracks"); return false
            }
            ArtworkDiary.note("motion start: track \(Int(track.naturalSize.width))x\(Int(track.naturalSize.height))")
            guard let reader = try? AVAssetReader(asset: asset) else {
                ArtworkDiary.note("motion start: no reader"); return false
            }
            let output = AVAssetReaderTrackOutput(
                track: track,
                outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
            )
            output.alwaysCopiesSampleData = true
            guard reader.canAdd(output) else {
                ArtworkDiary.note("motion start: cant add"); return false
            }
            reader.add(output)
            guard reader.startReading() else {
                ArtworkDiary.note("motion start: no start \(reader.status.rawValue) \(reader.error?.localizedDescription ?? "-")")
                return false
            }
            self.track = track
            self.reader = reader
            self.output = output
            return true
        }

        private func restart() {
            guard let asset, let track,
                  let reader = try? AVAssetReader(asset: asset) else { return }
            let output = AVAssetReaderTrackOutput(
                track: track,
                outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
            )
            output.alwaysCopiesSampleData = true
            guard reader.canAdd(output) else { return }
            reader.add(output)
            reader.startReading()
            self.reader = reader
            self.output = output
        }

        func next() -> CGImage? {
            guard output != nil else { return nil }
            if let buffer = output?.copyNextSampleBuffer() {
                if let image = CMSampleBuffer.image(buffer) { return image }
                if let pixels = CMSampleBufferGetImageBuffer(buffer) {
                    ArtworkDiary.note("motion next: buffer without image fmt=\(String(format: "%08X", CVPixelBufferGetPixelFormatType(pixels))) \(CVPixelBufferGetWidth(pixels))x\(CVPixelBufferGetHeight(pixels))")
                } else {
                    ArtworkDiary.note("motion next: buffer without pixels")
                }
                return next()
            }
            let status = reader?.status
            guard status != .reading else { return nil }
            if let reader, let status {
                ArtworkDiary.note("motion next: status \(status.rawValue) \(reader.error?.localizedDescription ?? "-")")
            }
            restart()
            return output?.copyNextSampleBuffer().flatMap(CMSampleBuffer.image)
        }

        func first() async -> CGImage? {
            for _ in 0..<30 {
                if let image = next() { return image }
                if let reader, reader.status != .reading {
                    ArtworkDiary.note("motion first: status \(reader.status.rawValue) \(reader.error?.localizedDescription ?? "-")")
                    return nil
                }
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
            ArtworkDiary.note("motion first: no sample in 3 s")
            return nil
        }

        func close() {
            reader?.cancelReading()
            reader = nil
            output = nil
        }
    }

    final class CancellationHandle: @unchecked Sendable {
        private let flag = Locked(false)
        var isCancelled: Bool { flag.current }
        func cancel() { flag.set(true) }
    }
}

private extension LyricVideoRenderer.Background {
    func motionURL() -> URL? {
        if case .motion(let url) = self { return url }
        return nil
    }

    func coverImage() -> CGImage? {
        guard case .cover(let url) = self, let url else { return nil }
        if url.isFileURL, let image = UIImage(contentsOfFile: url.path) { return image.cgImage }
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)?.cgImage
    }
}

private extension CMSampleBuffer {
    /// The sample's pixels as a CGImage — the only representation CoreGraphics
    /// can blit into the writer's own buffer.
    ///
    /// The image OWNS its bytes: the provider's release callback drops the
    /// lock and frees the box holding the sample buffer, so the pixels live
    /// exactly as long as the image. The previous no-op release drew from
    /// memory the asset reader had already recycled — EXC_BAD_ACCESS inside
    /// CGContextDrawImage on every motion render, at whatever frame the pool
    /// happened to reuse first.
    private final class PixelOwner {
        let buffer: CMSampleBuffer
        let pixels: CVPixelBuffer
        init(buffer: CMSampleBuffer, pixels: CVPixelBuffer) {
            self.buffer = buffer
            self.pixels = pixels
            CVPixelBufferLockBaseAddress(pixels, .readOnly)
        }
        deinit { CVPixelBufferUnlockBaseAddress(pixels, .readOnly) }
    }
    static func image(_ buffer: CMSampleBuffer) -> CGImage? {
        guard let pixels = CMSampleBufferGetImageBuffer(buffer) else { return nil }
        let info = Unmanaged.passRetained(PixelOwner(buffer: buffer, pixels: pixels)).toOpaque()
        guard let base = CVPixelBufferGetBaseAddress(pixels),
              let provider = CGDataProvider(dataInfo: info,
                                            data: base,
                                            size: CVPixelBufferGetDataSize(pixels),
                                            releaseData: { info, _, _ in
                                                guard let info else { return }
                                                Unmanaged<PixelOwner>.fromOpaque(info).release()
                                            }) else {
            Unmanaged<PixelOwner>.fromOpaque(info).release()
            return nil
        }
        return CGImage(width: CVPixelBufferGetWidth(pixels),
                       height: CVPixelBufferGetHeight(pixels),
                       bitsPerComponent: 8,
                       bitsPerPixel: 32,
                       bytesPerRow: CVPixelBufferGetBytesPerRow(pixels),
                       space: CGColorSpaceCreateDeviceRGB(),
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipFirst.rawValue
                                                | CGBitmapInfo.byteOrder32Little.rawValue),
                       provider: provider,
                       decode: nil,
                       shouldInterpolate: true,
                       intent: .defaultIntent)
    }
}


@MainActor
final class LyricVideoStore {
    static let shared = LyricVideoStore()

    private let folder: URL = FileManager.default
        .urls(for: .cachesDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("LyricVideo", isDirectory: true)

    private var rendering: [String: LyricVideoRenderer.CancellationHandle] = [:]
    private var sweptMasters = false
    private var failedAt: [String: Date] = [:]
    private var coolShort: [String: Date] = [:]
    private init() {}


    func artwork(for track: MediaItem, at time: TimeInterval, lyrics: Lyrics?) -> MPMediaItemAnimatedArtwork? {
        guard ModSettings.shared.lockScreenLyrics,
              let lyrics, lyrics.isSynced else { return nil }
        let lines = LyricVideoRenderer.timeline(lyrics)
        guard !lines.isEmpty else { return nil }
        let folder = self.folder
        let motion = motionFor(track: track, motion: AnimatedArtworkService.shared.motionAssetURL(for: track))
        let bgKey = motion == nil ? "cover" : "motion"
        let id = "lyricvideo.\(track.id).\(bgKey)"
        let index = min(LyricVideoRenderer.activeIndex(lines, at: time) ?? 0, lines.count - 1)
        var seg = LyricClipRenderer.segment(at: index, lines: lines, duration: track.duration ?? 0)
        guard time >= seg.start - 2 else { return nil }
        let fileIndex: Int
        if motion != nil {
            fileIndex = index
        } else {
            if seg.first == index, seg.first > 0 {
                let prev = LyricClipRenderer.segment(at: index - 1, lines: lines, duration: track.duration ?? 0)
                let nextURL = folder.appendingPathComponent(
                    LyricClipRenderer.clipName(trackID: track.id, bgKey: bgKey, index: seg.first))
                let nextReady = FileManager.default.fileExists(atPath: nextURL.path)
                if time - lines[index].time < 0.5 || (!nextReady && time < prev.end - 0.5) {
                    seg = prev
                }
            }
            fileIndex = seg.first
        }
        let clip = folder.appendingPathComponent(
            LyricClipRenderer.clipName(trackID: track.id, bgKey: bgKey, index: fileIndex))
        sweepMastersIfNeeded()
        servingID = track.id
        ensureClip(track: track, lines: lines, index: index, motion: motion)
        if index + 1 < lines.count {
            ensureClip(track: track, lines: lines, index: index + 1, motion: motion)
        }
        if motion != nil {
            if index + 2 < lines.count {
                ensureClip(track: track, lines: lines, index: index + 2, motion: motion)
            }
        } else if seg.last + 1 < lines.count {
            ensureClip(track: track, lines: lines, index: seg.last + 1, motion: motion)
        }
        if let last = lastArtwork, last.id == id {
            last.clipBox.set(clip)
            return last.artwork
        }
        ArtworkDiary.note("anim provider: lyric video id=\(id) line=\(index)")
        let clipBox = LiveClip(start: clip)
        let artwork = Self.makeArtwork(id: id, clip: clipBox)
        lastArtwork = (id, artwork, clipBox)
        return artwork
    }

    /// Built in a `nonisolated` context on purpose — the same trap
    /// `LyricLockScreenService.makeArtwork` documents: MediaPlayer calls these
    /// handlers on a BACKGROUND queue, and a closure formed inside a
    /// `@MainActor` method inherits that isolation, so calling it off-main
    /// trips `dispatch_assert_queue`. Nonisolated enclosing context, nonisolated
    /// closures, no actor to betray.
    /// The frozen twin of the current line's clip, for pause: fullscreen and
    /// motionless. Served only when baked — the bake is chained off every
    /// landed clip, so by pause time it is there; on a miss the bake kicks
    /// and the caller holds the live clip meanwhile.
    func heldArtwork(for track: MediaItem, at time: TimeInterval, lyrics: Lyrics?) -> MPMediaItemAnimatedArtwork? {
        guard ModSettings.shared.lockScreenLyrics,
              let lyrics, lyrics.isSynced else { return nil }
        let lines = LyricVideoRenderer.timeline(lyrics)
        guard !lines.isEmpty else { return nil }
        let motion = motionFor(track: track, motion: AnimatedArtworkService.shared.motionAssetURL(for: track))
        let bgKey = motion == nil ? "cover" : "motion"
        let index = min(LyricVideoRenderer.activeIndex(lines, at: time) ?? 0, lines.count - 1)
        let url = folder.appendingPathComponent(
            LyricClipRenderer.frozenName(trackID: track.id, bgKey: bgKey, index: index))
        guard FileManager.default.fileExists(atPath: url.path) else {
            bakeFrozen(trackID: track.id, bgKey: bgKey, lines: lines,
                       index: index, duration: track.duration ?? 0)
            return nil
        }
        let id = "lyricvideo.\(track.id).\(bgKey).held\(index)"
        if let last = lastHeld, last.id == id { return last.artwork }
        ArtworkDiary.note("anim provider: held id=\(id) line=\(index)")
        let artwork = Self.makeHeldArtwork(id: id, url: url)
        lastHeld = (id, artwork)
        return artwork
    }

    func bakeFrozen(trackID: String, bgKey: String,
                    lines: [LyricClipRenderer.Line], index: Int,
                    duration: TimeInterval) {
        guard duration > 1, index < lines.count else { return }
        let name = LyricClipRenderer.frozenName(trackID: trackID, bgKey: bgKey, index: index)
        let url = folder.appendingPathComponent(name)
        if FileManager.default.fileExists(atPath: url.path) { return }
        let fileIndex: Int
        let length: TimeInterval
        let lineOffset: TimeInterval
        if bgKey == "cover" {
            let seg = LyricClipRenderer.segment(at: index, lines: lines, duration: duration)
            fileIndex = seg.first
            length = seg.end - seg.start
            lineOffset = lines[index].time - seg.start
        } else {
            let range = LyricClipRenderer.motionLineRange(lines: lines, index: index, duration: duration)
            fileIndex = index
            length = range.end - range.start
            lineOffset = lines[index].time - range.start
        }
        let clipURL = folder.appendingPathComponent(
            LyricClipRenderer.clipName(trackID: trackID, bgKey: bgKey, index: fileIndex))
        let at = min(length - 0.2, max(0.6, lineOffset + 0.6))
        guard FileManager.default.fileExists(atPath: clipURL.path),
              let image = Self.previewFrame(of: clipURL, at: at)?.cgImage else { return }
        ArtworkDiary.note("frozen kick \(name)")
        Work.later(.utility) {
            guard await LyricClipRenderer.freezeFrame(image: image, length: length, to: url) else { return }
            ArtworkDiary.note("frozen ok \(name)")
            await MainActor.run { MusicBackend.shared.player.republishNowPlaying() }
        }
    }

    /// The pause picture: a frozen frame served AS VIDEO, so pause stays
    /// fullscreen with nothing moving. Same handler contract as the live cut
    /// (nonisolated, exactly-once completions); the URL is fixed per freeze.
    nonisolated private static func makeHeldArtwork(id: String, url: URL) -> MPMediaItemAnimatedArtwork {
        MPMediaItemAnimatedArtwork(
            artworkID: id,
            previewImageRequestHandler: { size, completion in
                ArtworkDiary.note("anim preview asked \(Int(size.width))x\(Int(size.height)) id=\(id)")
                let done = Completion<UIImage?>(completion)
                Work.later(.userInitiated) {
                    done.finish(previewFrame(of: url, at: 0.5))
                }
            },
            videoAssetFileURLRequestHandler: { size, completion in
                ArtworkDiary.note("anim video asked \(Int(size.width))x\(Int(size.height)) id=\(id)")
                let done = Completion<URL?>(completion)
                Work.later(.userInitiated) {
                    done.finish(existing(url))
                }
            }
        )
    }

    nonisolated private static func makeArtwork(id: String,
                                                clip: LiveClip) -> MPMediaItemAnimatedArtwork {
        MPMediaItemAnimatedArtwork(
            artworkID: id,
            previewImageRequestHandler: { size, completion in
                let url = existing(clip.get()) ?? existing(clip.lastGood())
                ArtworkDiary.note("anim preview asked \(Int(size.width))x\(Int(size.height)) id=\(id)")
                let done = Completion<UIImage?>(completion)
                Work.later(.userInitiated) {
                    guard let url else { done.finish(nil); return }
                    done.finish(previewFrame(of: url, at: 0.5))
                }
            },
            videoAssetFileURLRequestHandler: { size, completion in
                let url = existing(clip.get()) ?? existing(clip.lastGood())
                let bytes = url.flatMap { (try? FileManager.default.attributesOfItem(atPath: $0.path)[.size] as? Int) } ?? -1
                ArtworkDiary.note("anim video asked \(Int(size.width))x\(Int(size.height)) id=\(id) serve=\(url?.lastPathComponent ?? "nil"):\(bytes)")
                let done = Completion<URL?>(completion)
                Work.later(.userInitiated) {
                    done.finish(url)
                }
            }
        )
    }

    private var lastHeld: (id: String, artwork: MPMediaItemAnimatedArtwork)?

    private final class LiveClip: @unchecked Sendable {
        private let urls: Locked<(current: URL?, good: URL?)>
        init(start: URL) { urls = Locked((current: start, good: nil)) }
        func set(_ url: URL) {
            urls.withLock { state in
                state.current = url
                if FileManager.default.fileExists(atPath: url.path) { state.good = url }
            }
        }
        func get() -> URL? { urls.current.current }
        func lastGood() -> URL? { urls.current.good }
    }

    private final class Completion<Value>: @unchecked Sendable {
        private let call: (Value) -> Void
        init(_ call: @escaping (Value) -> Void) { self.call = call }
        func finish(_ value: Value) { call(value) }
    }

    func slotArtwork(for track: MediaItem, at time: TimeInterval,
                     lyrics: Lyrics?, playing: Bool) -> MPMediaItemAnimatedArtwork? {
        if playing { return artwork(for: track, at: time, lyrics: lyrics) }
        return heldArtwork(for: track, at: time, lyrics: lyrics) ?? artwork(for: track, at: time, lyrics: lyrics)
    }

    func ownsAnimatedSlot(lyrics: Lyrics?) -> Bool {
        guard ModSettings.shared.lockScreenLyrics, let lyrics, lyrics.isSynced else { return false }
        return !LyricVideoRenderer.timeline(lyrics).isEmpty
    }

    private var servedCut: (trackID: String, start: TimeInterval, playhead: TimeInterval, at: Date)?

    private static let cutDriftTolerance: TimeInterval = 2.5

    private func sweepMastersIfNeeded() {
        guard !sweptMasters else { return }
        sweptMasters = true
        let folder = folder
        Work.later(.utility) { LyricClipRenderer.sweepMasters(in: folder) }
    }

    /// A clip URL is only servable when the file is actually there: handing
    /// the system a path whose export is still running poisons the asset —
    /// the slot falls back, and the whole now-playing session (controls
    /// included) can go with it.
    nonisolated private static func existing(_ url: URL?) -> URL? {
        guard let url, FileManager.default.fileExists(atPath: url.path) else { return nil }
        return url
    }

    nonisolated static func coverFile(trackID: String, artURL: URL?, in folder: URL) -> URL? {
        let url = folder.appendingPathComponent("\(LyricClipRenderer.safe(trackID))-cover.jpg")
        if FileManager.default.fileExists(atPath: url.path) { return url }
        guard let artURL, let data = try? Data(contentsOf: artURL) else { return nil }
        try? data.write(to: url, options: .atomic)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    private var servingID: String?
    private static func clipLine(_ name: String) -> Int? {
        guard let tail = name.split(separator: "-").last?.replacingOccurrences(of: ".m4v", with: ""),
              tail.hasPrefix("s"), let n = Int(tail.dropFirst()) else { return nil }
        return n
    }

    private var preloadID: String?
    private var motionFails: [String: (count: Int, at: Date)] = [:]

    private func motionFor(track: MediaItem, motion: URL?) -> URL? {
        guard let motion else { return nil }
        if let f = motionFails[track.id], f.count >= 2,
           Date().timeIntervalSince(f.at) < 60 { return nil }
        return motion
    }
    private var lastArtwork: (id: String, artwork: MPMediaItemAnimatedArtwork, clipBox: LiveClip)?

    private var stillCache: (trackID: String, cut: TimeInterval, artwork: MPMediaItemArtwork)?
    private var stillsInFlight: Set<String> = []

    func stillArtwork(for track: MediaItem,
                      at time: TimeInterval,
                      lyrics: Lyrics?) -> MPMediaItemArtwork? {
        guard ModSettings.shared.lockScreenLyrics, let lyrics, lyrics.isSynced else { return nil }
        let lines = LyricVideoRenderer.timeline(lyrics)
        guard !lines.isEmpty else { return nil }
        let index = LyricVideoRenderer.activeIndex(lines, at: time) ?? 0
        let cut = TimeInterval(index)
        if let cached = stillCache, cached.trackID == track.id, abs(cached.cut - cut) < 0.01 {
            return cached.artwork
        }
        guard stillsInFlight.insert(track.id).inserted else { return nil }
        ArtworkDiary.note("still cut requested \(track.id) at \(String(format: "%.1f", cut))")
        let seg = LyricClipRenderer.segment(at: index, lines: lines, duration: track.duration ?? 0)
        guard time >= seg.start - 2 else { return nil }
        let clip = clipFile(track: track, at: time, lyrics: lyrics)
        let tid = track.id
        let artURL = track.artworkURL
        let folder = self.folder
        Work.later(.utility) {
            let image: UIImage?
            if let clip {
                image = Self.previewFrame(of: clip, at: 0.5)
            } else {
                let jpg = Self.coverFile(trackID: tid, artURL: artURL, in: folder)
                let still: CGImage? = jpg.flatMap { url in
                    guard let src = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
                    return CGImageSourceCreateImageAtIndex(src, 0, nil)
                }
                image = LyricVideoRenderer.frameImage(lines: lines, at: time, still: still)
                    .map { UIImage(cgImage: $0) }
                if image != nil { ArtworkDiary.note("still live \(tid) at \(String(format: "%.1f", cut))") }
            }
            await MainActor.run {
                LyricVideoStore.shared.stillsInFlight.remove(tid)
                guard let image else {
                    ArtworkDiary.note("still cut FAILED \(tid)")
                    return
                }
                ArtworkDiary.note("still cut ok \(tid) at \(String(format: "%.1f", cut))")
                LyricVideoStore.shared.stillCache = (trackID: tid,
                                                     cut: cut,
                                                     artwork: Self.box(image))
                MusicBackend.shared.player.republishNowPlaying()
            }
        }
        return nil
    }

    /// Wraps a still for `MPMediaItemPropertyArtwork`. `nonisolated` for the
    /// same reason every other artwork factory here is: MediaPlayer calls the
    /// handler on a background queue, and a closure formed on the main actor
    /// inherits that isolation and traps when invoked off it.
    nonisolated private static func box(_ image: UIImage) -> MPMediaItemArtwork {
        MPMediaItemArtwork(boundsSize: image.size) { _ in image }
    }

    private func resolvedCut(track: MediaItem, natural: TimeInterval, at time: TimeInterval) -> TimeInterval {
        guard let served = servedCut, served.trackID == track.id else { return natural }
        let expected = served.playhead + Date().timeIntervalSince(served.at)
        if abs(time - expected) <= Self.cutDriftTolerance { return served.start }
        return natural
    }

    func renderUnlessReady(track: MediaItem,
                           lyrics: Lyrics,
                           duration: TimeInterval,
                           motion: URL?) {
        guard ModSettings.shared.lockScreenLyrics, lyrics.isSynced else { return }
        let lines = LyricVideoRenderer.timeline(lyrics)
        guard !lines.isEmpty else { return }
        sweepMastersIfNeeded()
        ensureClip(track: track, lines: lines, index: 0, motion: motion)
        if lines.count > 1 {
            ensureClip(track: track, lines: lines, index: 1, motion: motion)
        }
        let seg = LyricClipRenderer.segment(at: 0, lines: lines, duration: duration)
        if seg.last + 1 < lines.count {
            ensureClip(track: track, lines: lines, index: seg.last + 1, motion: motion)
        }
    }

    func render(track: MediaItem,
                lyrics: Lyrics,
                duration: TimeInterval,
                motion: URL?,
                attempt: Int = 0) {
        renderUnlessReady(track: track, lyrics: lyrics, duration: duration, motion: motion)
    }

    private func ensureClip(track: MediaItem,
                            lines: [LyricClipRenderer.Line],
                            index: Int,
                            motion: URL?) {
        guard index < lines.count, let duration = track.duration, duration > 1 else { return }
        let motion = motionFor(track: track, motion: motion)
        let bgKey = motion == nil ? "cover" : "motion"
        let fileIndex = motion == nil
            ? LyricClipRenderer.segment(at: index, lines: lines, duration: duration).first
            : index
        let name = LyricClipRenderer.clipName(trackID: track.id, bgKey: bgKey, index: fileIndex)
        let url = folder.appendingPathComponent(name)
        if FileManager.default.fileExists(atPath: url.path) { return }
        if rendering[name] != nil { return }
        // One motion bake per song, latest line wins: parallel readers on one
        // file wedged the decoder (samples never arrived, no error), so an
        // older in-flight motion clip yields to the newer kick. Cover windows
        // bake fine in parallel and are left alone.
        if motion != nil, let mine = Self.clipLine(name) {
            let prefix = "\(Self.safe(track.id))-"
            for (key, h) in rendering where key != name && key.hasPrefix(prefix) && key.contains("-motion-") {
                if let other = Self.clipLine(key), other < mine {
                    ArtworkDiary.note("clip supersede \(key)")
                    h.cancel()
                    rendering[key] = nil
                }
            }
        }
        if let failed = failedAt[name], Date() < failed { return }
        if let short = coolShort[name], Date() < short { return }
        servingID = track.id
        let handle = LyricVideoRenderer.CancellationHandle()
        rendering[name] = handle
        ArtworkDiary.note("clip kick \(name) \(UIApplication.shared.applicationState == .active ? "fg" : "bg")")
        let folder = self.folder
        let tid = track.id
        let artURL = track.artworkURL
        Work.later(.utility) {
            guard !handle.isCancelled else {
                ArtworkDiary.note("clip cancelled-at-birth \(name)")
                return
            }
            let coverURL = motion == nil
                ? (Self.coverFile(trackID: tid, artURL: artURL, in: folder) ?? artURL)
                : nil
            let result = await LyricClipRenderer.exportClip(trackID: tid,
                                                            lines: lines,
                                                            index: index,
                                                            duration: duration,
                                                            coverURL: coverURL,
                                                            motion: motion,
                                                            folder: folder,
                                                            cancel: handle)
            await MainActor.run {
                LyricVideoStore.shared.rendering[name] = nil
                switch result {
                case .ready:
                    MusicBackend.shared.player.republishNowPlaying()
                    LyricVideoStore.shared.bakeFrozen(trackID: tid, bgKey: motion == nil ? "cover" : "motion",
                                                      lines: lines, index: index, duration: duration)
                case .noArt where !handle.isCancelled:
                    if LyricVideoStore.shared.coolShort.count > 128 { LyricVideoStore.shared.coolShort.removeAll() }
                    LyricVideoStore.shared.coolShort[name] = Date().addingTimeInterval(6)
                case .failed where !handle.isCancelled:
                    if LyricVideoStore.shared.failedAt.count > 128 { LyricVideoStore.shared.failedAt.removeAll() }
                    LyricVideoStore.shared.failedAt[name] = Date().addingTimeInterval(30)
                    ArtworkDiary.note("clip cooling \(name)")
                    if motion != nil {
                        let f = LyricVideoStore.shared.motionFails[tid] ?? (count: 0, at: Date())
                        LyricVideoStore.shared.motionFails[tid] = (count: f.count + 1, at: Date())
                        if f.count + 1 == 2 {
                            ArtworkDiary.note("motion fallback cover \(tid)")
                        }
                    }
                case .noArt, .failed:
                    break
                }
            }
        }
    }

    func cancel(exceptTrackIDs keep: Set<String>) {
        let prefixes = (keep + [servingID, preloadID].compactMap { $0 }).map { "\(Self.safe($0))-" }
        for (name, handle) in rendering where !prefixes.contains(where: { name.hasPrefix($0) }) {
            ArtworkDiary.note("clip cancel \(name) keep=\(keep)")
            handle.cancel()
            rendering[name] = nil
        }
    }

    func preloadNext(track: MediaItem) {
        preloadID = track.id
        guard ModSettings.shared.lockScreenLyrics, let duration = track.duration, duration > 1 else { return }
        Task {
            guard let lyrics = await LyricsService.lyrics(for: track), lyrics.isSynced else { return }
            render(track: track, lyrics: lyrics, duration: duration, motion: nil)
        }
    }


    private func clipFile(track: MediaItem, at time: TimeInterval, lyrics: Lyrics) -> URL? {
        let lines = LyricVideoRenderer.timeline(lyrics)
        guard !lines.isEmpty else { return nil }
        let motion = motionFor(track: track, motion: AnimatedArtworkService.shared.motionAssetURL(for: track))
        let bgKey = motion == nil ? "cover" : "motion"
        let index = min(LyricVideoRenderer.activeIndex(lines, at: time) ?? 0, lines.count - 1)
        let fileIndex = motion == nil
            ? LyricClipRenderer.segment(at: index, lines: lines, duration: track.duration ?? 0).first
            : index
        let candidate = folder.appendingPathComponent(
            LyricClipRenderer.clipName(trackID: track.id, bgKey: bgKey, index: fileIndex))
        guard FileManager.default.fileExists(atPath: candidate.path),
              LyricVideoRenderer.isPlayableM4V(candidate) else { return nil }
        return candidate
    }

    nonisolated private static func lengthSidecar(_ master: URL) -> URL {
        master.appendingPathExtension("len")
    }

    nonisolated private static func matchesExpectedLength(_ master: URL, track: MediaItem) -> Bool {
        guard let expected = track.duration, expected > 1 else { return true }
        guard let text = try? String(contentsOf: lengthSidecar(master), encoding: .utf8),
              let value = TimeInterval(text.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            return false
        }
        return abs(value - expected) <= 1.5
    }

    private static let renderVersion = "v6"

    private func masterURL(track: MediaItem, key: String) -> URL {
        folder.appendingPathComponent("\(Self.safe(track.id))-\(Self.renderVersion)-\(key).m4v")
    }

    nonisolated private static func safe(_ id: String) -> String {
        id.map { $0.isLetter || $0.isNumber ? $0 : "_" }.reduce(into: "") { $0.append($1) }
    }

    nonisolated private static func slice(master: URL, from: TimeInterval, into folder: URL) async -> URL? {
        guard from > 0.3 else { return master }
        let asset = AVURLAsset(url: master)
        guard let duration = try? await asset.load(.duration), duration.seconds > from + 0.5 else {
            return master
        }
        let name = "cut-\(safe(master.deletingPathExtension().lastPathComponent))-\(Int(from.rounded())).m4v"
        let output = folder.appendingPathComponent(name)
        if FileManager.default.fileExists(atPath: output.path) { return output }
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let staging = folder.appendingPathComponent(name.replacingOccurrences(of: ".m4v", with: ".partial.m4v"))
        try? FileManager.default.removeItem(at: staging)

        guard let session = AVAssetExportSession(asset: asset,
                                                 presetName: AVAssetExportPresetPassthrough) else {
            return master
        }
        session.outputURL = staging
        session.outputFileType = .m4v
        session.timeRange = CMTimeRange(start: CMTime(seconds: from, preferredTimescale: 600),
                                        duration: CMTimeSubtract(duration,
                                                                 CMTime(seconds: from, preferredTimescale: 600)))
        do {
            try await session.export(to: staging, as: .m4v)
        } catch {
            try? FileManager.default.removeItem(at: staging)
            return master
        }
        try? FileManager.default.removeItem(at: output)
        guard (try? FileManager.default.moveItem(at: staging, to: output)) != nil else { return master }
        pruneCuts(for: master, keeping: output, in: folder)
        return output
    }

    nonisolated private static func pruneCuts(for master: URL, keeping output: URL, in folder: URL) {
        let prefix = "cut-\(safe(master.deletingPathExtension().lastPathComponent))-"
        let cutoff = Date().addingTimeInterval(-300)
        guard let entries = try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: [.contentModificationDateKey]) else { return }
        for entry in entries {
            let name = entry.lastPathComponent
            let stale = (try? entry.resourceValues(forKeys: [.contentModificationDateKey]))?
                .contentModificationDate.map { $0 < cutoff } ?? false
            guard stale else { continue }
            if entry != output && (name.hasPrefix(prefix) || name.contains(".partial.m4v")) {
                try? FileManager.default.removeItem(at: entry)
            }
        }
    }

    nonisolated private static func previewFrame(of master: URL, at time: TimeInterval) -> UIImage? {
        let asset = AVURLAsset(url: master)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.requestedTimeToleranceBefore = .zero
        generator.requestedTimeToleranceAfter = CMTime(seconds: 1, preferredTimescale: 600)
        let length = CMTimeGetSeconds(asset.duration)
        let latest = length.isFinite && length > 0 ? max(0, length - 0.05) : time
        let at = CMTime(seconds: min(max(time, 0), latest), preferredTimescale: 600)
        guard let cg = try? generator.copyCGImage(at: at, actualTime: nil) else {
            ArtworkDiary.note("preview frame NIL at \(String(format: "%.1f", time)) of \(master.lastPathComponent) len=\(String(format: "%.1f", length))")
            return nil
        }
        return UIImage(cgImage: cg)
    }
}
