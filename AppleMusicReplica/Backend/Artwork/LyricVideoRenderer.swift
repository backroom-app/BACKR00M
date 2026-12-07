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
        let seconds = min(max(SongLength.usable(duration) ?? 0, 1), maxSeconds)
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
            while !input.isReadyForMoreMediaData, writer.status == .writing, !cancel.isCancelled, !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 5_000_000)
            }
            if cancel.isCancelled || Task.isCancelled { stop = "cancelled"; break }
            guard writer.status == .writing else { stop = "writer-failed:\(writer.error?.localizedDescription ?? "-")"; break }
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
        await writer.finishWriting()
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
        guard let data = await ArtworkDownload.data(for: request, limit: ArtworkLimits.stillBytes) else {
            ArtworkDiary.note("cover fetch FAILED \(url.absoluteString.suffix(48))")
            return nil
        }
        ArtworkDiary.note("cover fetch ok \(data.count) bytes")
        return ImageStore.decodeLockScreen(data)?.cgImage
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
                                            scrim: CGGradient? = nil,
                                            line: Int? = nil) {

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
        guard let index = line ?? activeIndex(lines, at: time) else { return }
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
            compose(into: context, time: settled, lines: lines, still: still, motionFrame: nil,
                    line: lines.indices.contains(index) ? index : nil)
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

    private final class MotionFrames: @unchecked Sendable {
        private let asset: AVURLAsset?
        private var track: AVAssetTrack?
        private var reader: AVAssetReader?
        private var output: AVAssetReaderTrackOutput?

        init(url: URL?) {
            asset = url.flatMap(Self.opened)
        }

        private static func opened(_ file: URL) -> AVURLAsset? {
            guard AddressCheck.isFile(file, inside: AnimatedArtworkService.motionFolder) else { return nil }
            return AVURLAsset(url: file)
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
            for _ in 0..<Self.maxSkipped {
                guard let buffer = output?.copyNextSampleBuffer() else { return restartWhenDone() }
                if let image = CMSampleBuffer.image(buffer) { return image }
                if let pixels = CMSampleBufferGetImageBuffer(buffer) {
                    ArtworkDiary.note("motion next: buffer without image fmt=\(String(format: "%08X", CVPixelBufferGetPixelFormatType(pixels))) \(CVPixelBufferGetWidth(pixels))x\(CVPixelBufferGetHeight(pixels))")
                } else {
                    ArtworkDiary.note("motion next: buffer without pixels")
                }
            }
            ArtworkDiary.note("motion next: \(Self.maxSkipped) buffers without image")
            return nil
        }

        private static let maxSkipped = 30

        private func restartWhenDone() -> CGImage? {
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
        guard case .cover(let url) = self, let url, url.isFileURL else { return nil }
        return ImageStore.decodeLockScreenFile(atPath: url.path)?.cgImage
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

        private static let held = Locked<(next: Int, owners: [Int: PixelOwner])>((next: 1, owners: [:]))

        static func hold(_ owner: PixelOwner) -> UnsafeMutableRawPointer? {
            let token = held.withLock { state in
                let token = state.next
                state.next += 1
                state.owners[token] = owner
                return token
            }
            return UnsafeMutableRawPointer(bitPattern: token)
        }

        static func drop(_ info: UnsafeMutableRawPointer?) {
            guard let info else { return }
            _ = held.withLock { $0.owners.removeValue(forKey: Int(bitPattern: info)) }
        }
    }
    static func image(_ buffer: CMSampleBuffer) -> CGImage? {
        guard let pixels = CMSampleBufferGetImageBuffer(buffer),
              CVPixelBufferGetPixelFormatType(pixels) == kCVPixelFormatType_32BGRA,
              !CVPixelBufferIsPlanar(pixels) else { return nil }
        let owner = PixelOwner(buffer: buffer, pixels: pixels)
        let width = CVPixelBufferGetWidth(pixels)
        let height = CVPixelBufferGetHeight(pixels)
        let bytesPerRow = CVPixelBufferGetBytesPerRow(pixels)
        guard let base = CVPixelBufferGetBaseAddress(pixels),
              width > 0, height > 0, bytesPerRow >= width * 4 else { return nil }
        let info = PixelOwner.hold(owner)
        guard let provider = CGDataProvider(dataInfo: info,
                                            data: base,
                                            size: bytesPerRow * height,
                                            releaseData: { info, _, _ in PixelOwner.drop(info) }) else {
            PixelOwner.drop(info)
            return nil
        }
        return CGImage(width: width,
                       height: height,
                       bitsPerComponent: 8,
                       bitsPerPixel: 32,
                       bytesPerRow: bytesPerRow,
                       space: CGColorSpaceCreateDeviceRGB(),
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipFirst.rawValue
                                                | CGBitmapInfo.byteOrder32Little.rawValue),
                       provider: provider,
                       decode: nil,
                       shouldInterpolate: true,
                       intent: .defaultIntent)
    }
}
