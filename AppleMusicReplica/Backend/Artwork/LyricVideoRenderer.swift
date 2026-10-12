import AVFoundation
import CoreGraphics
import Foundation
import MediaPlayer
import UIKit

/// The lock screen's animated artwork, with the lyrics baked into it.
///
/// Why a video and not a picture: iOS 26's animated artwork slot takes exactly
/// two things — a preview image and a **local video file** (`MPMediaItemAnimatedArtwork`),
/// and nothing that renders text. So the only way to get time-synced lyrics into
/// the animated slot (rather than the small static-art box the old per-line
/// bitmap used) is to draw the lyrics into frames ourselves. One video per
/// track, rendered once and cached on disk.
///
/// Two properties of the API shape the whole design:
///
/// * **The system owns playback.** It is handed a file URL; there is no seek
///   and no way to say "start at 2:30". It starts the asset when it decides to
///   show it and loops it at the end. So a full-length file cannot follow the
///   playhead by itself — `LyricVideoStore` hands over a copy **sliced from the
///   current line** instead (a passthrough remux, no re-encode), and a seek
///   changes the artwork's id so the system asks again and gets a fresh slice.
/// * **Aspect matters.** The app publishes the 3:4 key
///   (`PlaybackCoordinator.preferredAnimatedArtworkKey` prefers it, 1:1 is the
///   fallback), and `AnimatedArtworkService` already normalises the album's
///   motion asset to 3:4 for it. Rendering 3:4 here means the lyrics land in
///   the *same* presentation as the animated cover the user already sees. Every
///   frame is painted edge to edge — no baked bars for the fullscreen
///   presentation to show.
///
/// What the inputs are: the album's motion asset (looping, from the artwork
/// module), the cover as a fallback, and the synced lines. The pixel size
/// must be exactly 3:4 (1170x1560) to match the animated-slot key the system
/// is given: anything else (including device-native tall frames) fails the
/// slot's aspect check and presents as a small centered box.
enum LyricVideoRenderer {
    /// Exactly 3:4 — the aspect of the animated-slot key. The system checks
    /// the asset against the key: match and it fills, diverge and it boxes.
    static let size = CGSize(width: 1170, height: 1560)
    static let fps: Int32 = 30
    /// 24 hours of song would be absurd; 12 minutes bounds a pathological
    /// duration field without touching anything real.
    private static let maxSeconds: TimeInterval = 12 * 60

    /// What moves behind the words.
    enum Background: Sendable {
        /// The album's motion asset (local file) — the animated cover itself.
        case motion(URL)
        /// The still cover (remote or local) — used before the motion asset
        /// resolves, and for tracks Apple has no motion art for. Drawn with a
        /// slow zoom so it still breathes like the animated slot does.
        case cover(URL?)
        /// Nothing to draw: a flat dark field.
        case none

        var key: String {
            switch self {
            case .motion: return "motion"
            case .cover: return "cover"
            case .none: return "none"
            }
        }

        /// Whether the picture changes on its own between frames. A moving
        /// background cannot be baked; a still one is the same pixels for the
        /// whole line.
        var isMoving: Bool {
            if case .motion = self { return true }
            return false
        }
    }

    /// Render the whole song to `destination`. Returns the file on success, nil
    /// on any failure (the caller keeps the static art — never an error state).
    ///
    /// Runs off the main actor: this is minutes of frame drawing and H.264
    /// encoding, driven from a background task while the song plays.
    nonisolated static func render(lyrics: Lyrics,
                                   duration: TimeInterval,
                                   background: Background,
                                   to destination: URL,
                                   cancel: CancellationHandle) async -> URL? {
        let lines = timeline(lyrics)
        let seconds = min(max(duration, 1), maxSeconds)
        let frameCount = Int((seconds * Double(fps)).rounded())
        guard frameCount > 1 else { return nil }

        try? FileManager.default.createDirectory(at: destination.deletingLastPathComponent(),
                                                 withIntermediateDirectories: true)
        // Written next to the master, never at it, and published by rename. An
        // m4v whose render was cancelled has no moov atom: unplayable, and
        // nothing `fileExists` can tell from a finished file — writing straight
        // to `destination` (the old behaviour) let one skip poison that track
        // for the rest of the session, and every slice cut from it failed.
        let staging = destination.deletingPathExtension().appendingPathExtension("partial.m4v")
        try? FileManager.default.removeItem(at: staging)
        guard let writer = try? AVAssetWriter(outputURL: staging, fileType: .m4v) else {
            return nil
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
        guard writer.canAdd(input) else { return nil }
        writer.add(input)
        guard writer.startWriting() else { return nil }
        writer.startSession(atSourceTime: .zero)

        // The cover IS the background. `Background.coverImage()` reads it with
        // `Data(contentsOf:)`, which fails outright on Apple's crop TEMPLATE
        // URLs — and those templates are what the app rewrites everywhere else.
        // A failed read there is not a missing picture to shrug at: every frame
        // of the song then bakes as words on black, permanently, because the
        // render is cached. So when the plain read comes back empty, fetch the
        // sized URL properly, here, before a single frame is drawn.
        let still: CGImage?
        if let direct = background.coverImage() {
            still = direct
        } else {
            still = await fetchedCover(for: background)
        }
        let frames = MotionFrames(url: background.motionURL())
        // A motion asset that yields no frame bakes as words on black — and
        // a "motion" master, once published, is PREFERRED over the cover
        // one, so a dead motion render is worse than no motion render at all.
        // Probe one frame up front (a local file: milliseconds); without it
        // there is no motion render, and the cover master keeps serving.
        if background.isMoving {
            guard frames.next() != nil else {
                frames.close()
                ArtworkDiary.note("render skipped \(destination.lastPathComponent) motion yielded no frame")
                return nil
            }
        }
        let frameDuration = CMTime(value: 1, timescale: fps)

        var appended = 0
        var stop = "complete"
        // Cover backgrounds are baked once per lyric line and blitted from then
        // on. Between two frames the only change is which line is lit, so
        // redrawing the scrim, the scaled cover and the text layout thirty times
        // a second was pure waste: at ~36 drawn frames/second it put a
        // four-minute song's render at ~3.5 minutes, and every skip cancelled it
        // long before it finished — which is why the artwork slot kept falling
        // back to plain cover art. Motion backgrounds still draw per frame;
        // their picture changes every frame.
        let bakeable = !background.isMoving
        var baked: (index: Int, pixels: [UInt8])?
        var held: CVPixelBuffer?
        var heldIndex = Int.min
        for index in 0..<frameCount {
            if cancel.isCancelled { stop = "cancelled"; break }
            // Backpressure: the encoder is faster than the drawing, so wait for
            // it rather than buffering a whole song's frames in memory.
            while !input.isReadyForMoreMediaData {
                if cancel.isCancelled { break }
                try? await Task.sleep(nanoseconds: 5_000_000)
            }
            let time = Double(index) / Double(fps)
            let stamp = CMTimeMultiply(frameDuration, multiplier: Int32(index))

            // While a line is the one being sung, its frames are byte-identical
            // — so hand the encoder the SAME buffer again rather than baking and
            // copying a new one 30 times a second. This is what takes a
            // four-minute song from thousands of baked-plus-copied frames to a
            // couple of hundred, and it is why the first render no longer makes
            // the user wait a minute for their artwork.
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
            draw(into: buffer,
                 time: time,
                 lines: lines,
                 still: still,
                 motion: frames)
            guard adaptor.append(buffer, withPresentationTime: stamp) else {
                stop = "append-failed:\(writer.error?.localizedDescription ?? "-")"
                break
            }
            appended += 1
        }

        frames.close()
        input.markAsFinished()
        // A render that stopped early is WORSE than no render: it is a valid
        // playable file, so nothing downstream can tell it from a finished one.
        // The system loops those two seconds for the whole song, and every
        // frame cut past that point fails — which is how the artwork slot ended
        // up falling back to the plain cover. Publish complete renders only.
        guard appended == frameCount, !cancel.isCancelled else {
            writer.cancelWriting()
            try? FileManager.default.removeItem(at: staging)
            let err = writer.error as NSError?
            ArtworkDiary.note("render aborted \(destination.lastPathComponent) \(appended)/\(frameCount) \(stop) writer=\(writer.status.rawValue):\(err?.domain ?? "-"):\(err?.code ?? 0)")
            return nil
        }
        await finish(writer)
        guard writer.status == .completed else {
            try? FileManager.default.removeItem(at: staging)
            ArtworkDiary.note("render failed \(destination.lastPathComponent) status=\(writer.status.rawValue) \(writer.error?.localizedDescription ?? "-")")
            return nil
        }
        try? FileManager.default.removeItem(at: destination)
        guard (try? FileManager.default.moveItem(at: staging, to: destination)) != nil else { return nil }
        ArtworkDiary.note("render ok \(destination.lastPathComponent) frames=\(appended)")
        return destination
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

    /// The album art for a cover-backed render, fetched for real: the app's own
    /// crop rewrite, a real timeout, and (if it still comes back empty) a nil
    /// the caller can decide about rather than a silent black rectangle.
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

    /// The lines worth drawing, in order: synced ones only (an unsynced
    /// "lyrics" blob has no timeline to bake).
    nonisolated static func timeline(_ lyrics: Lyrics) -> [(time: TimeInterval, text: String, translation: String?)] {
        lyrics.lines
            .compactMap { line in
                guard let time = line.time else { return nil }
                let text = line.text.trimmingCharacters(in: .whitespacesAndNewlines)
                return (time, text, line.translation)
            }
            .sorted { $0.time < $1.time }
    }

    // MARK: - Frame drawing

    /// One frame: background, then the lyric stack (previous / current / next),
    /// with the current line arriving on a short rise + fade.
    private nonisolated static func draw(into buffer: CVPixelBuffer,
                                         time: TimeInterval,
                                         lines: [(time: TimeInterval, text: String, translation: String?)],
                                         still: CGImage?,
                                         motion: MotionFrames) {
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
                motionFrame: motion.next())
    }

    /// One whole frame — background, scrim and words — into `context`. Split out
    /// of `draw` so it can fill either the pixel buffer directly or a cache that
    /// is then framed into its own buffer (see the render loop).
    private nonisolated static func compose(into context: CGContext,
                                            time: TimeInterval,
                                            lines: [(time: TimeInterval, text: String, translation: String?)],
                                            still: CGImage?,
                                            motionFrame: CGImage?) {

        // A CVPixelBuffer's rows run top-down while a CGContext's own space runs
        // bottom-up: without this transform the entire frame — art and words —
        // lands mirrored top-to-bottom. (Not a guess: the rendered frame only
        // reads as lyrics when flipped back vertically, and the text drawing
        // below was already written for a top-left origin — "UIKit's origin is
        // top-left in this flipped-less context" — which this is what actually
        // makes true.) The scrim gradient is symmetric, so it is unaffected.
        context.translateBy(x: 0, y: size.height)
        context.scaleBy(x: 1, y: -1)

        let frame = CGRect(origin: .zero, size: size)
        context.setFillColor(UIColor.black.cgColor)
        context.fill(frame)

        // Background: the motion asset's own frames (looping), else the cover
        // with a 12-second breathing zoom, so there is always movement.
        if let image = motionFrame {
            // Same CoreGraphics form as the still branch below: `UIImage.draw`
            // in this flipped context once produced frames of nothing, and a
            // motion background has no still to fall back on.
            let rect = Self.fill(CGSize(width: image.width, height: image.height))
            context.saveGState()
            context.translateBy(x: 0, y: rect.midY * 2)
            context.scaleBy(x: 1, y: -1)
            context.draw(image, in: rect)
            context.restoreGState()
        } else if let still {
            // CGFloat all the way: `cos` returns Double, and mixing it into
            // CGRect maths makes `/` ambiguous between the two overloads.
            let phase = CGFloat(0.5 - 0.5 * cos(2 * .pi * time / 12))
            let scale: CGFloat = 1.04 + 0.06 * phase
            let framed = CGSize(width: size.width * scale, height: size.height * scale)
            let rect = Self.fill(CGSize(width: still.width, height: still.height), into: framed)
            ArtworkDiary.note("frame art \(still.width)x\(still.height) -> rect \(Int(rect.width))x\(Int(rect.height)) at \(Int(rect.minX)),\(Int(rect.minY))")
            // CoreGraphics, with its own flip compensation. `UIImage.draw(in:)`
            // inside this flipped context drew nothing at all — a frame of black
            // with words over it, which is indistinguishable from the art never
            // arriving. Drawing the image the CG way in a y-up frame, then
            // restoring, is the form that cannot silently no-op.
            context.saveGState()
            context.translateBy(x: 0, y: rect.midY * 2)
            context.scaleBy(x: 1, y: -1)
            context.draw(still, in: rect)
            context.restoreGState()
        }

        // Scrim: the words have to read over a photograph, so the art is
        // darkened toward the middle where the lines sit.
        context.saveGState()
        let colors = [UIColor.black.withAlphaComponent(0.62).cgColor,
                      UIColor.black.withAlphaComponent(0.12).cgColor,
                      UIColor.black.withAlphaComponent(0.62).cgColor] as CFArray
        if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                     colors: colors,
                                     locations: [0, 0.5, 1]) {
            context.drawLinearGradient(gradient,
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

        // Typography copied from the in-app lyrics pane (QueueListView's
        // LyricsPane), which was itself matched to a real screenshot: every line
        // the SAME size and weight, flush left, and the difference between "now"
        // and "not now" is opacity alone — never size. On this 1170 px canvas
        // against a 390 pt-wide phone, that pane's 30 pt bold is 90 px, its
        // 15 pt translation is 46 px. Pitch and translation are absolute
        // pixels: 170 px center-to-center clears WRAPPED neighbors (a
        // two-line neighbor needs ~162 px), and the translation sits in a
        // fixed slot at 0.70 so a wrapped current line never runs into it.
        let lineSize: CGFloat = 90
        let pitch = 170 / size.height
        let inactive = UIColor.white.withAlphaComponent(0.4)

        // The line that is leaving and the one after it — dim, so the eye
        // lands on what is being sung now.
        if let previous {
            draw(previous.text, at: 0.52 - pitch, width: width,
                 font: .systemFont(ofSize: lineSize, weight: .bold), color: inactive)
        }
        if let next {
            draw(next.text, at: 0.52 + pitch, width: width,
                 font: .systemFont(ofSize: lineSize, weight: .bold), color: inactive)
        }

        // Arrival: 0.35 s of rise + fade from where the last line sat.
        let elapsed = time - current.time
        let arrival = max(0, min(1, elapsed / 0.35))
        let eased = 1 - pow(1 - arrival, 3)
        draw(current.text,
             at: 0.52 + (1 - eased) * 0.03,
             width: width,
             font: .systemFont(ofSize: lineSize, weight: .bold),
             color: UIColor.white.withAlphaComponent(0.25 + 0.75 * eased))
        if let translation = current.translation, !translation.isEmpty {
            draw(translation,
                 at: 0.70,
                 width: width,
                 font: .systemFont(ofSize: 46, weight: .medium),
                 color: UIColor.white.withAlphaComponent(0.75 * eased))
        }
    }

    /// Aspect-fill `art` across the canvas: the art covers the frame edge to
    /// edge and its centre lands on the canvas centre, whatever the two aspect
    /// ratios are. Written out because this was the one place the picture could
    /// vanish — a fill rect computed slightly wrong is a frame of black with
    /// words over it, which is indistinguishable from the art never arriving.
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

    /// The whole frame for one lyric line, as raw pixels in the buffer's own
    /// layout (32-bit BGRA, tightly packed). Baked at the line's SETTLED state,
    /// one second in, so the arrival animation does not freeze half-faded.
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

    /// Wrapped text, flush left at the canvas inset like the lyrics pane; `y` is
    /// a fraction of the canvas height for the line's centre.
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
        // `y` is the line's centre as a fraction from the TOP, which is what the
        // caller's numbers mean now that `compose` flips the context to UIKit's
        // top-left origin. The `1 - y` that used to stand here compensated for
        // the un-flipped, bottom-up space — left in place beside the flip it
        // inverted everything twice and put the UPCOMING line above the current
        // one, with the previous line below it.
        let rect = CGRect(x: (size.width - width) / 2,
                          y: size.height * y - bounds.height / 2,
                          width: width,
                          height: bounds.height)
        string.draw(with: rect, options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
    }

    /// Same rule as the in-app pane and the static art: the LAST line whose
    /// timestamp has passed (tolerant of overlapping/interleaved lines).
    nonisolated static func activeIndex(_ lines: [(time: TimeInterval, text: String, translation: String?)],
                                        at time: TimeInterval) -> Int? {
        var best: (index: Int, time: TimeInterval)?
        for (index, line) in lines.enumerated() {
            guard line.time <= time + 0.08 else { continue }
            if best == nil || line.time >= best!.time { best = (index, line.time) }
        }
        return best?.index
    }

    /// `finishWriting` has no async form on every SDK this app builds against,
    /// so it is wrapped rather than assumed.
    private nonisolated static func finish(_ writer: AVAssetWriter) async {
        await withCheckedContinuation { continuation in
            writer.finishWriting { continuation.resume() }
        }
    }

    // MARK: - Frame sources

    /// Sequential decode of the motion asset, looping: the reader is restarted
    /// at EOF, which is what makes the animated cover repeat under the words the
    /// way the animated slot repeats it.
    private final class MotionFrames: @unchecked Sendable {
        private let asset: AVAsset?
        private var reader: AVAssetReader?
        private var output: AVAssetReaderTrackOutput?

        init(url: URL?) {
            asset = url.map { AVURLAsset(url: $0) }
            restart()
        }

        private func restart() {
            guard let asset,
                  let track = asset.tracks(withMediaType: .video).first,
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

        /// The next frame, or nil when there is no motion asset at all.
        func next() -> CGImage? {
            guard output != nil else { return nil }
            if let buffer = output?.copyNextSampleBuffer() {
                if let image = CMSampleBuffer.image(buffer) { return image }
                return next()
            }
            // EOF (or a read failure): loop the asset.
            restart()
            return output?.copyNextSampleBuffer().flatMap(CMSampleBuffer.image)
        }

        func close() {
            reader?.cancelReading()
            reader = nil
            output = nil
        }
    }

    /// Cancellation for a render that is minutes of work: the store flips this
    /// when the track changes, so a skipped song stops burning CPU.
    final class CancellationHandle: @unchecked Sendable {
        private let lock = NSLock()
        private var value = false
        var isCancelled: Bool {
            lock.lock(); defer { lock.unlock() }
            return value
        }
        func cancel() {
            lock.lock(); value = true; lock.unlock()
        }
    }
}

private extension LyricVideoRenderer.Background {
    func motionURL() -> URL? {
        if case .motion(let url) = self { return url }
        return nil
    }

    /// Decode the cover once, up front. Runs inside the render task, so the
    /// bytes are fetched here rather than handed in (`UIImage` is not
    /// `Sendable`, and the render deliberately holds nothing main-actor).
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

// MARK: - The store

/// Owns the lyric videos: renders them, slices them to the current line, and
/// hands the result to the now-playing slot.
///
/// One whole-song video per (track, background) lives in Caches; the lock
/// screen is given a **slice** that starts at the line being sung, because the
/// system plays the file it is handed from the beginning and never seeks. A
/// seek therefore produces a new slice and a new `artworkID`, which is what
/// makes the system ask again and come back in sync.
@MainActor
final class LyricVideoStore {
    static let shared = LyricVideoStore()

    private let folder: URL = FileManager.default
        .urls(for: .cachesDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("LyricVideo", isDirectory: true)

    /// Renders in flight, keyed by master file name — a song is never rendered
    /// twice, and a skipped song stops immediately (see `cancel`).
    private var rendering: [String: LyricVideoRenderer.CancellationHandle] = [:]
    /// Consecutive FAILED renders per master file name (success clears).
    /// Backs the bounded in-song retry: a transient writer failure must not
    /// waste the whole song waiting for a track change that may never come.
    var renderFailures: [String: Int] = [:]
    private init() {}

    /// The animated artwork for `track` **as it is right now**: the lyrics
    /// video sliced from the line being sung, or nil when there is nothing
    /// better than the static art (mod off, no synced lyrics, or the render
    /// hasn't finished yet — the caller falls back to the cover).
    ///
    /// Cheap and synchronous on purpose: this runs on every now-playing push.
    /// The (master, cut, id) the slot would serve right now: the master that
    /// exists, the line the playhead is on held by the drift rule, and the id
    /// those two make. Shared by `artwork` and the coordinator's
    /// change-detection, so both agree on what "current" means — including
    /// the drift anchor refresh, which must happen on every push whether or
    /// not a new object is built.
    private func resolvedServing(track: MediaItem, at time: TimeInterval, lyrics: Lyrics) -> (master: URL, cut: TimeInterval, id: String)? {
        guard let master = masterFile(track: track, lyrics: lyrics) else { return nil }
        let lines = LyricVideoRenderer.timeline(lyrics)
        guard !lines.isEmpty else { return nil }
        let index = LyricVideoRenderer.activeIndex(lines, at: time)
        let cutStart = resolvedCut(track: track,
                                   natural: index.map { lines[$0].time } ?? 0,
                                   at: time)
        servedCut = (trackID: track.id, start: cutStart, playhead: time, at: Date())
        let backgroundKey = master.deletingPathExtension().lastPathComponent
            .components(separatedBy: "-").last ?? ""
        let id = "lyricvideo.\(track.id).\(backgroundKey)"
        return (master, cutStart, id)
    }

    func artwork(for track: MediaItem, at time: TimeInterval, lyrics: Lyrics?) -> MPMediaItemAnimatedArtwork? {
        guard ModSettings.shared.lockScreenLyrics,
              let lyrics, lyrics.isSynced,
              let serving = resolvedServing(track: track, at: time, lyrics: lyrics) else { return nil }
        if let last = lastArtwork, last.id == serving.id {
            // Same song, new line: the id is stable so the system keeps the
            // player alive — the handlers serve the fresh cut on re-request.
            last.cutBox.set(serving.cut)
            return last.artwork
        }
        // Captured by value: the handlers run off this actor, and a MainActor
        // class's stored property may not be read from there.
        let folder = self.folder

        servingID = track.id
        ArtworkDiary.note("anim provider: lyric video id=\(serving.id) cut=\(String(format: "%.1f", serving.cut))")
        let cutBox = LiveCut(start: serving.cut)
        let artwork = Self.makeArtwork(id: serving.id, master: serving.master, folder: folder, cut: cutBox)
        lastArtwork = (serving.id, artwork, cutBox)
        return artwork
    }

    /// Built in a `nonisolated` context on purpose — the same trap
    /// `LyricLockScreenService.makeArtwork` documents: MediaPlayer calls these
    /// handlers on a BACKGROUND queue, and a closure formed inside a
    /// `@MainActor` method inherits that isolation, so calling it off-main
    /// trips `dispatch_assert_queue`. Nonisolated enclosing context, nonisolated
    /// closures, no actor to betray.
    nonisolated private static func makeArtwork(id: String,
                                                master: URL,
                                                folder: URL,
                                                cut: LiveCut) -> MPMediaItemAnimatedArtwork {
        MPMediaItemAnimatedArtwork(
            artworkID: id,
            previewImageRequestHandler: { size, completion in
                // The id is stable across the song, so the system re-requests
                // rather than rebuilding: serve the CURRENT cut's frame.
                let at = cut.get()
                ArtworkDiary.note("anim preview asked \(Int(size.width))x\(Int(size.height)) id=\(id) cut=\(String(format: "%.1f", at))")
                let done = Completion<UIImage?>(completion)
                Task.detached(priority: .userInitiated) {
                    // Straight off the master at the cut: a remux takes seconds,
                    // and this still is what the slot shows while the video is
                    // being prepared. Making the still wait for the export is
                    // how the box ended up showing the fallback art.
                    done.finish(previewFrame(of: master, at: at))
                }
            },
            videoAssetFileURLRequestHandler: { size, completion in
                let from = cut.get()
                ArtworkDiary.note("anim video asked \(Int(size.width))x\(Int(size.height)) id=\(id) cut=\(String(format: "%.1f", from))")
                let done = Completion<URL?>(completion)
                Task.detached(priority: .userInitiated) {
                    done.finish(await slice(master: master, from: from, into: folder))
                }
            }
        )
    }

    /// The live cut for one song-stream: the artwork id is stable across
    /// lines (a new id is a new asset to the system — teardown and reload),
    /// so the per-line cut travels here instead. Written on the main actor
    /// every push, read on the system's background handler queue.
    private final class LiveCut: @unchecked Sendable {
        private let lock = NSLock()
        private var cut: TimeInterval
        init(start: TimeInterval) { self.cut = start }
        func set(_ value: TimeInterval) { lock.lock(); cut = value; lock.unlock() }
        func get() -> TimeInterval { lock.lock(); defer { lock.unlock() }; return cut }
    }

    /// MediaPlayer's completion blocks are not `Sendable`, yet they have to be
    /// called from whichever queue the slice finishes on — that is the whole
    /// point of a request handler. This box carries one across the boundary and
    /// stands for the API's own contract: the handler is called exactly once.
    private final class Completion<Value>: @unchecked Sendable {
        private let call: (Value) -> Void
        init(_ call: @escaping (Value) -> Void) { self.call = call }
        func finish(_ value: Value) { call(value) }
    }

    /// True when the lyric video *should* own the animated slot — the feature
    /// is on and the song has synced lines — whether or not the render has
    /// landed yet. The provider needs that distinction: it is what keeps the
    /// wordless animated cover out of the slot while the render runs, which is
    /// what used to put album art with no words on the lock screen (full
    /// screen) a beat before the lyrics arrived.
    func ownsAnimatedSlot(lyrics: Lyrics?) -> Bool {
        guard ModSettings.shared.lockScreenLyrics, let lyrics, lyrics.isSynced else { return false }
        return !LyricVideoRenderer.timeline(lyrics).isEmpty
    }

    /// The cut currently handed to the system, and when it was handed over.
    ///
    /// Re-cutting per lyric line is a new artwork id every few seconds, which
    /// is a NEW ASSET to the system: it reloads, and what the user watches is
    /// the still while it does. A cut is therefore replaced only when the
    /// playhead has left the served asset's own timeline — a seek, or a resume
    /// after a long pause; the two things the system cannot follow itself.
    private var servedCut: (trackID: String, start: TimeInterval, playhead: TimeInterval, at: Date)?

    /// How far the playhead may drift from the served cut's timeline before it
    /// counts as a jump. Covers clock jitter, and nothing else.
    private static let cutDriftTolerance: TimeInterval = 2.5

    /// The still handed to the boxed artwork slot, and the cut it depicts.
    /// The track the system is being served right now, and the one being
    /// preloaded. The store's own notion of live work, unioned into every
    /// `cancel` call: a skip may kill the render of a song the user has left,
    /// never the one they are listening to.
    private var servingID: String?
    private var preloadID: String?
    /// The artwork object handed out last, by id. The coordinator pushes
    /// now-playing info constantly; rebuilding the closures each time is pure
    /// waste, and — worse — each fresh object is a fresh asset to the system.
    /// Same id, same object, no reload.
    private var lastArtwork: (id: String, artwork: MPMediaItemAnimatedArtwork, cutBox: LiveCut)?

    private var stillCache: (trackID: String, cut: TimeInterval, artwork: MPMediaItemArtwork)?
    /// Tracks with a still being cut right now.
    private var stillsInFlight: Set<String> = []

    /// The still for the boxed artwork slot: the video's OWN frame at the
    /// current line, so what the system draws when it is not animating is the
    /// same picture it animates — cover and words in one image, at the same
    /// aspect. The per-line black canvas this replaced was not a still of
    /// anything, and it is what the user was left looking at.
    ///
    /// This runs on every now-playing push, several times a second, so it
    /// answers from cache or not at all: a miss cuts the frame off-main and the
    /// next push (200 ms later — the info is republished continuously) picks it
    /// up. The cut only moves on a jump, so the cache almost always holds.
    func stillArtwork(for track: MediaItem,
                      at time: TimeInterval,
                      lyrics: Lyrics?) -> MPMediaItemArtwork? {
        guard ModSettings.shared.lockScreenLyrics, let lyrics, lyrics.isSynced else { return nil }
        let lines = LyricVideoRenderer.timeline(lyrics)
        guard !lines.isEmpty, let master = masterFile(track: track, lyrics: lyrics) else { return nil }
        let index = LyricVideoRenderer.activeIndex(lines, at: time)
        let cut = index.map { lines[$0].time } ?? 0
        if let cached = stillCache, cached.trackID == track.id, abs(cached.cut - cut) < 0.01 {
            return cached.artwork
        }
        guard stillsInFlight.insert(track.id).inserted else { return nil }
        ArtworkDiary.note("still cut requested \(track.id) at \(String(format: "%.1f", cut))")
        Task.detached(priority: .utility) {
            let image = Self.previewFrame(of: master, at: cut)
            await MainActor.run {
                LyricVideoStore.shared.stillsInFlight.remove(track.id)
                guard let image else {
                    ArtworkDiary.note("still cut FAILED \(track.id)")
                    return
                }
                ArtworkDiary.note("still cut ok \(track.id) at \(String(format: "%.1f", cut))")
                LyricVideoStore.shared.stillCache = (trackID: track.id,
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

    /// The cut to serve: the line being sung, unless the system already holds
    /// an asset that is still in step with the playhead.
    private func resolvedCut(track: MediaItem, natural: TimeInterval, at time: TimeInterval) -> TimeInterval {
        guard let served = servedCut, served.trackID == track.id else { return natural }
        // Drift is measured against the playhead at the moment the cut was
        // served, NOT against the cut line itself. A slice starts at a line, so
        // it is behind the playhead by up to a line's length by construction —
        // and treating that offset as drift re-cut the video on every line
        // longer than the tolerance. That is a new artwork id every couple of
        // seconds, which the system answers by reloading the asset: the jump
        // back to an older lyric, plus a fresh slice file each time.
        let expected = served.playhead + Date().timeIntervalSince(served.at)
        if abs(time - expected) <= Self.cutDriftTolerance { return served.start }
        return natural
    }

    /// Render only when this song has no usable video yet FOR THIS BACKGROUND.
    ///
    /// `render` is idempotent per background key — same file on disk is a
    /// no-op, same render in flight is a no-op — so this must not bail when a
    /// master for the OTHER key exists. That early return is what kept every
    /// song on its cover render forever: the cover render always lands first
    /// (preload, or lyrics arriving before the motion asset localises), and
    /// the motion call always came second, into the teeth of the guard. The
    /// upgrade swaps the artwork id once, the moment the motion master lands;
    /// motion availability only ever goes false→true per session, so there is
    /// exactly one swap, and after it the art moves under the words for good.
    func renderUnlessReady(track: MediaItem,
                           lyrics: Lyrics,
                           duration: TimeInterval,
                           motion: URL?) {
        guard ModSettings.shared.lockScreenLyrics, lyrics.isSynced else { return }
        render(track: track, lyrics: lyrics, duration: duration, motion: motion)
    }

    /// Render the whole song in the background, if it isn't already done or in
    /// flight. `motion` is preferred when the artwork module has localised the
    /// album's motion asset; the cover render keeps the lyrics early and is
    /// replaced by the motion one the moment it exists.
    func render(track: MediaItem,
                lyrics: Lyrics,
                duration: TimeInterval,
                motion: URL?,
                attempt: Int = 0) {
        guard ModSettings.shared.lockScreenLyrics, lyrics.isSynced else { return }
        let background: LyricVideoRenderer.Background = motion.map { .motion($0) } ?? .cover(track.artworkURL)
        let master = masterURL(track: track, key: background.key)
        if FileManager.default.fileExists(atPath: master.path) {
            if LyricVideoRenderer.isPlayableM4V(master), Self.matchesExpectedLength(master, track: track) { return }
            try? FileManager.default.removeItem(at: master)
            try? FileManager.default.removeItem(at: Self.lengthSidecar(master))
        }
        if rendering[master.lastPathComponent] != nil { return }

        let handle = LyricVideoRenderer.CancellationHandle()
        let key = master.lastPathComponent
        rendering[key] = handle
        ArtworkDiary.note("render started \(key) bg=\(background.key) attempt=\(attempt)")
        Task.detached(priority: .utility) {
            let result = await LyricVideoRenderer.render(lyrics: lyrics,
                                                         duration: duration,
                                                         background: background,
                                                         to: master,
                                                         cancel: handle)
            await MainActor.run {
                LyricVideoStore.shared.rendering[key] = nil
                // The slot can now show lyrics *and* motion: publish so the
                // system picks the new asset up (new id → new slice).
                if result != nil {
                    // Record what this video is supposed to be. Written only
                    // after a complete render, so its absence or disagreement
                    // marks an unfinished one.
                    try? "\(duration)".write(to: Self.lengthSidecar(master),
                                              atomically: true,
                                              encoding: .utf8)
                    LyricVideoStore.shared.renderFailures[key] = nil
                    MusicBackend.shared.player.republishNowPlaying()
                } else if !handle.isCancelled,
                          LyricVideoStore.shared.renderFailures[key, default: 0] < 2,
                          LyricLockScreenService.shared.syncedLyrics(for: track) != nil {
                    // A failed render with the song still playing: try again
                    // shortly, instead of waiting for a track change that may
                    // never come (a same-track replay re-kicks nothing). Not a
                    // user cancel — those arrive with the handle cancelled —
                    // and bounded: two retries, thirty seconds apart, then
                    // silence until the next play.
                    let failures = LyricVideoStore.shared.renderFailures[key, default: 0] + 1
                    if LyricVideoStore.shared.renderFailures.count > 64 { LyricVideoStore.shared.renderFailures.removeAll() }
                    LyricVideoStore.shared.renderFailures[key] = failures
                    ArtworkDiary.note("render retry \(key) attempt=\(failures) in 30s")
                    Task.detached(priority: .utility) {
                        try? await Task.sleep(nanoseconds: 30_000_000_000)
                        await MainActor.run {
                            guard LyricLockScreenService.shared.syncedLyrics(for: track) != nil else { return }
                            LyricVideoStore.shared.render(track: track,
                                                          lyrics: lyrics,
                                                          duration: duration,
                                                          motion: motion,
                                                          attempt: failures)
                        }
                    }
                }
            }
        }
    }

    /// A skipped track's render is wasted work — minutes of encoding — so it is
    /// stopped as soon as another track starts. The tracks still worth having
    /// (the one playing, the one preloaded) are kept.
    func cancel(exceptTrackIDs keep: Set<String>) {
        let prefixes = (keep + [servingID, preloadID].compactMap { $0 }).map { "\(Self.safe($0))-" }
        for (name, handle) in rendering where !prefixes.contains(where: { name.hasPrefix($0) }) {
            handle.cancel()
            rendering[name] = nil
        }
    }

    /// Render the *next* queue track while the current one plays.
    ///
    /// This is the "preload" half: the lyrics are fetched here, and the
    /// background is the cover — deliberately not the album's motion asset,
    /// which is single-slot for the *playing* track and would swap the art the
    /// user is looking at. When that song actually starts, its motion asset
    /// resolves and its own render replaces this one (a different file, a new
    /// artwork id, no visible seam).
    func preloadNext(track: MediaItem) {
        preloadID = track.id
        guard ModSettings.shared.lockScreenLyrics, let duration = track.duration, duration > 1 else { return }
        Task {
            guard let lyrics = await LyricsService.lyrics(for: track), lyrics.isSynced else { return }
            render(track: track, lyrics: lyrics, duration: duration, motion: nil)
        }
    }

    // MARK: - Files

    /// The finished whole-song video for the best available background, if it
    /// exists. Motion wins over the still cover.
    private func masterFile(track: MediaItem, lyrics: Lyrics) -> URL? {
        // Motion first: it is the animated cover the user already knows. The
        // cover version exists only while that render is still running (or for
        // albums Apple has no motion art for), and lyrics showing up early
        // beats lyrics showing up perfect.
        for key in ["motion", "cover"] {
            let candidate = masterURL(track: track, key: key)
            guard FileManager.default.fileExists(atPath: candidate.path) else { continue }
            guard LyricVideoRenderer.isPlayableM4V(candidate),
                  Self.matchesExpectedLength(candidate, track: track) else {
                // Two ways a file here is not a video of this song: no moov
                // atom at all (a render killed mid-flight), or a VALID file
                // that stops early — which nothing else can tell from a
                // finished render, and which the system happily loops for the
                // whole song. Either way: discard, so the render runs again.
                ArtworkDiary.note("master discarded \(candidate.lastPathComponent) playable=\(LyricVideoRenderer.isPlayableM4V(candidate))")
                try? FileManager.default.removeItem(at: candidate)
                try? FileManager.default.removeItem(at: Self.lengthSidecar(candidate))
                continue
            }
            return candidate
        }
        return nil
    }

    /// Where a master's true length is written when the render completes.
    /// A stopped render is a playable file, so length cannot be read off the
    /// file by anything synchronous — but it can be read off this.
    nonisolated private static func lengthSidecar(_ master: URL) -> URL {
        master.appendingPathExtension("len")
    }

    /// Whether this master is a video of the length this song needs.
    nonisolated private static func matchesExpectedLength(_ master: URL, track: MediaItem) -> Bool {
        guard let expected = track.duration, expected > 1 else { return true }
        guard let text = try? String(contentsOf: lengthSidecar(master), encoding: .utf8),
              let value = TimeInterval(text.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            return false
        }
        return abs(value - expected) <= 1.5
    }

    /// Bumped whenever a change lands that makes previously rendered files
    /// wrong to serve. Everything already on disk is a COMPLETE, playable file
    /// — the length sidecar agrees with it — so nothing else would ever replace
    /// it, and a player would keep showing a video made by the old code. The
    /// version lives in the file name, which is also what keys the artwork id,
    /// so a new render is a new asset to the system too.
    private static let renderVersion = "v6"

    private func masterURL(track: MediaItem, key: String) -> URL {
        folder.appendingPathComponent("\(Self.safe(track.id))-\(Self.renderVersion)-\(key).m4v")
    }

    nonisolated private static func safe(_ id: String) -> String {
        id.map { $0.isLetter || $0.isNumber ? $0 : "_" }.reduce(into: "") { $0.append($1) }
    }

    /// Cut the tail from `from` onwards. Passthrough: no re-encode, so a slice
    /// of a three-minute video costs a fraction of a second — fast enough to
    /// happen inside the system's request handler on a seek.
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
        // Publish by rename, as with the master: this URL is handed to the
        // system and loaded whenever it likes, so a half-written file here is a
        // video that silently never starts.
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

    /// Drop slices (and abandoned partials) only once they are old.
    ///
    /// The old rule kept the newest slice and deleted the rest — which pulled
    /// the file out from under the system mid-playback, every line, since the
    /// id changed every line. The system holds the URL for as long as it is
    /// showing that artwork, so age is the only safe criterion.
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

    /// One frame of the master at `time` — the still the system shows while the
    /// video loads.
    nonisolated private static func previewFrame(of master: URL, at time: TimeInterval) -> UIImage? {
        let asset = AVURLAsset(url: master)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.requestedTimeToleranceBefore = .zero
        generator.requestedTimeToleranceAfter = CMTime(seconds: 1, preferredTimescale: 600)
        // The URL here is sometimes a SLICE — a few seconds long, starting at
        // the cut — while `time` is the absolute playhead. Asking a three-second
        // file for a frame at 88.8s fails outright, and that request is the lock
        // screen's poster frame: 99 NILs in one session, which is why the
        // animated slot showed nothing at all. Clamp into the file we actually
        // have, so the poster comes from the last line the slice contains
        // rather than from nothing.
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
