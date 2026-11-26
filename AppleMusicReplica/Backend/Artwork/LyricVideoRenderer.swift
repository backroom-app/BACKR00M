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
                                   cancel: CancellationHandle) async -> (url: URL?, hadArt: Bool) {
        let lines = timeline(lyrics)
        let seconds = min(max(duration, 1), maxSeconds)
        let frameCount = Int((seconds * Double(fps)).rounded())
        guard frameCount > 1 else { return (nil, false) }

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
            guard await frames.start(), await frames.first() != nil else {
                frames.close()
                ArtworkDiary.note("render skipped \(destination.lastPathComponent) motion yielded no frame")
                return (nil, false)
            }
        }
        // Whether any art made it under the words. The clip layer refuses to
        // cache a words-on-black bake: the cover often lands a push later,
        // and a cached black clip would serve black until a version bump.
        let hadArt = still != nil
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
        // Motion cost control: the words for a settled line are byte-identical
        // across its frames, so they (plus the static scrim) bake once per
        // line into an overlay that stamps in one blit — CoreText layout drops
        // from thirty times a second to once. The decoder halves too: one
        // fresh motion frame serves two output frames, still smooth behind
        // text. Together these take a line clip from ~1 fps to finishable.
        let scrim = Self.makeScrim()
        var overlays: [Int: CGImage] = [:]
        var lastMotion: CGImage?
        var reused = 0
        var dry = 0
        // Stage split: when a bake crawls, the note says whether the seconds
        // went to the decoder, the drawing, or the encoder — no more guessing.
        var tReader = 0.0
        var tDraw = 0.0
        var tEncode = 0.0
        var baked: (index: Int, pixels: [UInt8])?
        var held: CVPixelBuffer?
        var heldIndex = Int.min
        for index in 0..<frameCount {
            if cancel.isCancelled || Task.isCancelled { stop = "cancelled"; break }
            // Backpressure: the encoder is faster than the drawing, so wait for
            // it rather than buffering a whole song's frames in memory.
            while !input.isReadyForMoreMediaData {
                if cancel.isCancelled || Task.isCancelled { break }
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
            // Settled line, settled words: stamp the cached overlay. Anything
            // animating (arrival ramp, line-change slide) draws live — a few
            // frames per line, worth the truth.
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
            // One fresh motion frame per two output frames; when the decoder
            // yields nothing, hold the last frame instead of black — a wedged
            // decoder then stills the background rather than killing the bake.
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
        // A render that stopped early is WORSE than no render: it is a valid
        // playable file, so nothing downstream can tell it from a finished one.
        // The system loops those two seconds for the whole song, and every
        // frame cut past that point fails — which is how the artwork slot ended
        // up falling back to the plain cover. Publish complete renders only.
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
    /// One lyric frame, composed live on the CPU — no writer, no export. The
    /// static slot's instant path: words over the cover in ~50 ms while the
    /// first clips bake, instead of a wordless cover for seconds. Same
    /// layout and timing as the baked frames, so the swap is invisible.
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

    /// Scrim gradient, hoisted: one instance per render instead of one per
    /// frame. Identical stops to the inline version it replaces.
    private nonisolated static func makeScrim() -> CGGradient? {
        let colors = [UIColor.black.withAlphaComponent(0.62).cgColor,
                      UIColor.black.withAlphaComponent(0.12).cgColor,
                      UIColor.black.withAlphaComponent(0.62).cgColor] as CFArray
        return CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                          colors: colors,
                          locations: [0, 0.5, 1])
    }

    /// The words for one frame's item stack, into the pushed graphics context.
    /// Split out of `compose` so the settled overlay bakes it once per line.
    private nonisolated static func drawWords(_ items: [LyricItem], width: CGFloat) {
        for item in items {
            draw(item.text, at: item.centerY / size.height, width: width, font: item.font,
                 color: UIColor.white.withAlphaComponent(item.alpha))
        }
    }

    /// Scrim + settled words for one line, baked once: the per-frame stamp
    /// for motion backgrounds. The stack is built fully eased, which is what
    /// a settled live frame draws — the pixels match it exactly.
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
            // Same flipped space `compose` draws in, so the stamp lands true.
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

    /// One whole frame — background, scrim and words — into `context`. Split out
    /// of `draw` so it can fill either the pixel buffer directly or a cache that
    /// is then framed into its own buffer (see the render loop).
    private nonisolated static func compose(into context: CGContext,
                                            time: TimeInterval,
                                            lines: [(time: TimeInterval, text: String, translation: String?)],
                                            still: CGImage?,
                                            motionFrame: CGImage?,
                                            overlay: CGImage? = nil,
                                            scrim: CGGradient? = nil) {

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
            // Static aspect-fill: the cover sits still under the words.
            let rect = Self.fill(CGSize(width: still.width, height: still.height), into: size)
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
        // darkened toward the middle where the lines sit. A settled motion
        // frame stamps the cached overlay (scrim + words, byte-identical) —
        // one blit instead of a gradient plus full text layout.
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

        // Typography copied from the in-app lyrics pane (QueueListView's
        // LyricsPane), which was itself matched to a real screenshot: every line
        // the SAME size and weight, flush left, and the difference between "now"
        // and "not now" is opacity alone — never size. On this 1170 px canvas
        // against a 390 pt-wide phone, that pane's 30 pt bold is 90 px, its
        // 15 pt translation is 46 px. Pitch and translation are absolute
        // pixels: 170 px center-to-center clears WRAPPED neighbors (a
        // two-line neighbor needs ~162 px), and the translation sits in a
        // fixed slot at 0.70 so a wrapped current line never runs into it.
        // Measured stack, centred on 0.52: previous above, current in the
        // middle, next below, the translation tucked directly under the
        // current line — each line measured, so wrapped lines take the room
        // they need instead of colliding at a fixed pitch. Line changes
        // slide the stack (gaussian ease-in-out over 0.45 s) instead of
        // cutting, mirroring the motion clips' tail slide; cold starts fade
        // in where they sit, and the middle stays white throughout.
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
    /// One drawable lyric line: absolute line index plus translation flag
    /// (the slide's identity key), typography, and placement from the top.
    private struct LyricItem {
        let line: Int
        let trans: Bool
        let text: String
        let font: UIFont
        let centerY: CGFloat
        let alpha: CGFloat
    }

    /// The measured stack for one line as data: previous dim above, current
    /// white middle, next dim below, translation tucked under the current
    /// line. `eased` drives the current line + translation fade (cold starts
    /// fade in; slides drive opacity themselves).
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

    /// Blend two stacks across a line change: shared lines glide to their new
    /// slot and alpha, departing lines slide up and dissolve, arriving lines
    /// rise from below and fade in. End states equal the settled stacks, so
    /// the slide lands exactly where the baked continuity opens.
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

    /// Wrapped height of one line at a font — the same number `draw`
    /// frames with, so stack positions built from it never collide.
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
    nonisolated static func finish(_ writer: AVAssetWriter) async {
        await withCheckedContinuation { continuation in
            writer.finishWriting { continuation.resume() }
        }
    }

    // MARK: - Frame sources

    /// Sequential decode of the motion asset, looping: the reader is restarted
    /// at EOF, which is what makes the animated cover repeat under the words the
    /// way the animated slot repeats it.
    private final class MotionFrames: @unchecked Sendable {
        private let asset: AVURLAsset?
        private var track: AVAssetTrack?
        private var reader: AVAssetReader?
        private var output: AVAssetReaderTrackOutput?

        init(url: URL?) {
            asset = url.map { AVURLAsset(url: $0) }
        }

        /// Open the reader, loading the video track first. The sync
        /// `tracks(withMediaType:)` returns empty on an asset whose tracks
        /// haven't loaded yet — which is how every motion bake silently got
        /// zero frames (and how the old GPU composition ended up trackless).
        /// Idempotent: the loop's `restart()` reuses the loaded track.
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

        /// The next frame, waiting briefly when the decoder has nothing yet.
        /// A nil here used to kill and rebuild the reader on every call —
        /// under contention the replacement never produced a sample either,
        /// so the bake starved with status stuck at .reading. Now only a
        /// finished or failed reader restarts; a still-reading one is left
        /// alone and the caller retries.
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
            // Still working, just nothing ready: leave the reader alone.
            guard status != .reading else { return nil }
            if let reader, let status {
                ArtworkDiary.note("motion next: status \(status.rawValue) \(reader.error?.localizedDescription ?? "-")")
            }
            // EOF (or a read failure): loop the asset.
            restart()
            return output?.copyNextSampleBuffer().flatMap(CMSampleBuffer.image)
        }

        /// The first frame, waiting up to ~3 s for it. The one-shot probe
        /// raced decoder warmup (five readers opening on one file while the
        /// lock screen itself plays it) and called "no frame" on a reader
        /// that only needed a moment.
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

    /// Cancellation for a render that is minutes of work: the store flips this
    /// when the track changes, so a skipped song stops burning CPU.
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
    private var sweptMasters = false
    /// Cool-until dates for failed clips, by file name. Reads stop a doomed
    /// clip relaunching on every push.
    private var failedAt: [String: Date] = [:]
    /// Short cool-downs (cool-until dates) for words-on-black bakes: the
    /// cover usually arrives within a push or two, so these retry fast.
    private var coolShort: [String: Date] = [:]
    private init() {}

    /// The animated artwork for `track` **as it is right now**: the lyrics
    /// video sliced from the line being sung, or nil when there is nothing
    /// better than the static art (mod off, no synced lyrics, or the render
    /// hasn't finished yet — the caller falls back to the cover).
    ///
    /// Cheap and synchronous on purpose: this runs on every now-playing push.

    func artwork(for track: MediaItem, at time: TimeInterval, lyrics: Lyrics?) -> MPMediaItemAnimatedArtwork? {
        guard ModSettings.shared.lockScreenLyrics,
              let lyrics, lyrics.isSynced else { return nil }
        let lines = LyricVideoRenderer.timeline(lyrics)
        guard !lines.isEmpty else { return nil }
        // Captured by value: the handlers run off this actor, and a MainActor
        // class's stored property may not be read from there.
        let folder = self.folder
        let motion = motionFor(track: track, motion: AnimatedArtworkService.shared.motionAssetURL(for: track))
        let bgKey = motion == nil ? "cover" : "motion"
        let id = "lyricvideo.\(track.id).\(bgKey)"
        let index = min(LyricVideoRenderer.activeIndex(lines, at: time) ?? 0, lines.count - 1)
        var seg = LyricClipRenderer.segment(at: index, lines: lines, duration: track.duration ?? 0)
        // Before the window opens there is honestly nothing to show yet —
        // serving the file early would white-light the opening line through
        // the whole intro.
        guard time >= seg.start - 2 else { return nil }
        // Motion files are per line (short CPU stretches — a 30 s motion
        // window would bake longer than it plays); cover files are per
        // window. Either way the swap lands settled: motion clips hold a
        // static stack, cover windows wait out the seam slide.
        let fileIndex: Int
        if motion != nil {
            fileIndex = index
        } else {
            if seg.first == index, seg.first > 0 {
                let prev = LyricClipRenderer.segment(at: index - 1, lines: lines, duration: track.duration ?? 0)
                let nextURL = folder.appendingPathComponent(
                    LyricClipRenderer.clipName(trackID: track.id, bgKey: bgKey, index: seg.first))
                let nextReady = FileManager.default.fileExists(atPath: nextURL.path)
                // Swap settled AND ready: mid-slide would skip the animation,
                // and swapping to a file still baking shows the card instead.
                if time - lines[index].time < 0.5 || (!nextReady && time < prev.end - 0.5) {
                    seg = prev
                }
            }
            fileIndex = seg.first
        }
        let clip = folder.appendingPathComponent(
            LyricClipRenderer.clipName(trackID: track.id, bgKey: bgKey, index: fileIndex))
        // One stable object per (song, background); the live URL inside goes
        // current as each export lands. The playhead's window plus the next
        // line's stay warm — the system re-requests on every republish and
        // gets the fresh file with no teardown. Cuts happen only at window
        // seams, settled in both files.
        sweepMastersIfNeeded()
        servingID = track.id
        ensureClip(track: track, lines: lines, index: index, motion: motion)
        if index + 1 < lines.count {
            ensureClip(track: track, lines: lines, index: index + 1, motion: motion)
        }
        if motion != nil {
            // CPU line-clips bake slower than the lines arrive in dense
            // songs: keep two lines ahead warm.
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

    /// Bake the frozen twin of a landed window: one settled frame of the
    /// CURRENT line held for the window's length. Chained off every landed
    /// window, so pause finds it ready. Idempotent; republishes on land so a
    /// pause-in-progress picks it up.
    func bakeFrozen(trackID: String, bgKey: String,
                    lines: [LyricClipRenderer.Line], index: Int,
                    duration: TimeInterval) {
        guard duration > 1, index < lines.count else { return }
        let name = LyricClipRenderer.frozenName(trackID: trackID, bgKey: bgKey, index: index)
        let url = folder.appendingPathComponent(name)
        if FileManager.default.fileExists(atPath: url.path) { return }
        // `index` is the line (the freeze's name); the clip is its window
        // (cover) or the line itself (motion).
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
        // The current line settled (past its rise), clamped inside the file.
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
                // The id is stable across the song, so the system re-requests
                // rather than rebuilding: serve the CURRENT clip's frame.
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

    /// The live clip for one song-stream: the artwork id is stable across
    /// lines (a new id is a new asset to the system — teardown and reload),
    /// so the per-line clip URL travels here instead. Written on the main
    /// actor every push, read on the system's background handler queue.
    /// `lastGood` is the newest clip known to exist on disk — the handoff
    /// between clips is a swap of files, and a request landing between the
    /// pointer move and the export finishing still gets a playable video.
    /// The pause picture being served, by artwork id. Pause always mints a
    /// fresh id (per track, background AND line), so the memo is per freeze —
    /// the frozen URL rides the id, never a shared box.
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
    func slotArtwork(for track: MediaItem, at time: TimeInterval,
                     lyrics: Lyrics?, playing: Bool) -> MPMediaItemAnimatedArtwork? {
        if playing { return artwork(for: track, at: time, lyrics: lyrics) }
        return heldArtwork(for: track, at: time, lyrics: lyrics) ?? artwork(for: track, at: time, lyrics: lyrics)
    }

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
    /// One-time sweep: the whole-song masters are obsolete (see
    /// `LyricClipRenderer.sweepMasters`), reclaimed on first clip use.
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

    /// One local cover file per track, fetched once: every line's export
    /// reads it off disk instead of the network. Stateless on purpose —
    /// concurrent fetches of the same bytes race harmlessly through an
    /// atomic write, so this runs off-actor with no lock.
    nonisolated static func coverFile(trackID: String, artURL: URL?, in folder: URL) -> URL? {
        let url = folder.appendingPathComponent("\(LyricClipRenderer.safe(trackID))-cover.jpg")
        if FileManager.default.fileExists(atPath: url.path) { return url }
        guard let artURL, let data = try? Data(contentsOf: artURL) else { return nil }
        try? data.write(to: url, options: .atomic)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    private var servingID: String?
    /// The line number baked into a clip file name (`...-s3.m4v`), for the
    /// motion supersede rule above. Names without one are left alone.
    private static func clipLine(_ name: String) -> Int? {
        guard let tail = name.split(separator: "-").last?.replacingOccurrences(of: ".m4v", with: ""),
              tail.hasPrefix("s"), let n = Int(tail.dropFirst()) else { return nil }
        return n
    }

    private var preloadID: String?
    /// Consecutive real motion failures per track: two in a row and the song
    /// falls back to cover windows — a working cover video beats default art
    /// while the motion pipeline is wedged. Entries expire after a minute, so
    /// a transient wedge recovers on replay.
    private var motionFails: [String: (count: Int, at: Date)] = [:]

    /// The motion asset unless this song just failed it twice — see above.
    /// Applied everywhere a background is chosen, so naming, baking and the
    /// freeze all agree on cover while the fallback holds.
    private func motionFor(track: MediaItem, motion: URL?) -> URL? {
        guard let motion else { return nil }
        if let f = motionFails[track.id], f.count >= 2,
           Date().timeIntervalSince(f.at) < 60 { return nil }
        return motion
    }
    /// The artwork object handed out last, by id. The coordinator pushes
    /// now-playing info constantly; rebuilding the closures each time is pure
    /// waste, and — worse — each fresh object is a fresh asset to the system.
    /// Same id, same object, no reload.
    private var lastArtwork: (id: String, artwork: MPMediaItemAnimatedArtwork, clipBox: LiveClip)?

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
        guard !lines.isEmpty else { return nil }
        let index = LyricVideoRenderer.activeIndex(lines, at: time) ?? 0
        let cut = TimeInterval(index)
        if let cached = stillCache, cached.trackID == track.id, abs(cached.cut - cut) < 0.01 {
            return cached.artwork
        }
        guard stillsInFlight.insert(track.id).inserted else { return nil }
        ArtworkDiary.note("still cut requested \(track.id) at \(String(format: "%.1f", cut))")
        // Words on the next push, not the next export: a live-composed frame
        // (~50 ms on the CPU) when no clip has landed yet; the clip cut
        // replaces it once exports arrive. This is what puts lyrics up in a
        // beat instead of seconds.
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

    /// Ensure the opening clips: line 0 (what the slot needs the moment the
    /// song starts) plus line 1, so the first handoff is already rendered.
    /// Called with no playhead — the per-push path in `artwork()` keeps the
    /// current and next clips warm from there.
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

    /// Whole-song masters are obsolete — clips render just-in-time per line.
    /// Kept because the preload path wants exactly the opening clips.
    func render(track: MediaItem,
                lyrics: Lyrics,
                duration: TimeInterval,
                motion: URL?,
                attempt: Int = 0) {
        renderUnlessReady(track: track, lyrics: lyrics, duration: duration, motion: motion)
    }

    /// Kick the export for one line's clip, unless the file is already on
    /// disk or in flight. Completion republishes so the slot picks the fresh
    /// file up; a miss on the next push re-kicks naturally — no retry timer.
    private func ensureClip(track: MediaItem,
                            lines: [LyricClipRenderer.Line],
                            index: Int,
                            motion: URL?) {
        guard index < lines.count, let duration = track.duration, duration > 1 else { return }
        let motion = motionFor(track: track, motion: motion)
        let bgKey = motion == nil ? "cover" : "motion"
        // Cover files are per window (named by first line), motion files per
        // line: the dedupe name must be the file about to bake, or every line
        // of a window exports the same file concurrently.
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
        // A failed clip re-kicks on every push otherwise — an export attempt
        // five times a second that can never succeed. Cool down instead.
        if let failed = failedAt[name], Date() < failed { return }
        // No-art cools briefly (the cover usually lands a push later);
        // real failures cool long.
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
            // Prefer the local cover file (one fetch per track); without it
            // hand the engine the remote URL — its sized-URL fallback
            // rewrites Apple's crop templates, which a plain data read
            // cannot. A nil still bakes as words on black.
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
                    // The pause picture bakes alongside: one settled frame
                    // held for the clip's length, ready before it is needed.
                    LyricVideoStore.shared.bakeFrozen(trackID: tid, bgKey: motion == nil ? "cover" : "motion",
                                                      lines: lines, index: index, duration: duration)
                case .noArt where !handle.isCancelled:
                    if LyricVideoStore.shared.coolShort.count > 128 { LyricVideoStore.shared.coolShort.removeAll() }
                    LyricVideoStore.shared.coolShort[name] = Date().addingTimeInterval(6)
                case .failed where !handle.isCancelled:
                    if LyricVideoStore.shared.failedAt.count > 128 { LyricVideoStore.shared.failedAt.removeAll() }
                    LyricVideoStore.shared.failedAt[name] = Date().addingTimeInterval(30)
                    ArtworkDiary.note("clip cooling \(name)")
                    // Two real motion failures in a row fall the song back to
                    // cover windows (see motionFails): `motion` here is the
                    // effective background, so cover bakes never count.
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

    /// A skipped track's render is wasted work — minutes of encoding — so it is
    /// stopped as soon as another track starts. The tracks still worth having
    /// (the one playing, the one preloaded) are kept.
    func cancel(exceptTrackIDs keep: Set<String>) {
        let prefixes = (keep + [servingID, preloadID].compactMap { $0 }).map { "\(Self.safe($0))-" }
        for (name, handle) in rendering where !prefixes.contains(where: { name.hasPrefix($0) }) {
            ArtworkDiary.note("clip cancel \(name) keep=\(keep)")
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

    /// The finished clip for the line being sung, if it exists. Motion wins
    /// over the still cover — the artwork id changes with it, exactly once
    /// per song, the moment the motion clip for the current line lands.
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
