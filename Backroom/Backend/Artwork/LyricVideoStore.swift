import AVFoundation
import CoreGraphics
import Foundation
import MediaPlayer
import UIKit

@MainActor
final class LyricVideoStore {
    static let shared = LyricVideoStore()

    nonisolated private static let clipFolder = FileManager.default
        .urls(for: .cachesDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("LyricVideo", isDirectory: true)
    private let folder: URL = LyricVideoStore.clipFolder

    private var rendering: [String: LyricVideoRenderer.CancellationHandle] = [:]
    private var freezing: Set<String> = []
    private var sweptTracks: Set<String> = []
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
                    LyricClipRenderer.clipName(trackID: track.id, bgKey: bgKey, index: seg.first, lines: lines))
                let nextReady = FileManager.default.fileExists(atPath: nextURL.path)
                if time - lines[index].time < 0.5 || (!nextReady && time < prev.end - 0.5) {
                    seg = prev
                }
            }
            fileIndex = seg.first
        }
        let clip = folder.appendingPathComponent(
            LyricClipRenderer.clipName(trackID: track.id, bgKey: bgKey, index: fileIndex, lines: lines))
        sweepMastersIfNeeded(keeping: track.id)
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
            LyricClipRenderer.frozenName(trackID: track.id, bgKey: bgKey, index: index, lines: lines))
        guard FileManager.default.fileExists(atPath: url.path) else {
            bakeFrozen(trackID: track.id, bgKey: bgKey, lines: lines,
                       index: index, duration: track.duration ?? 0)
            return nil
        }
        let id = "lyricvideo.\(track.id).\(bgKey).held\(index).\(LyricClipRenderer.fingerprint(lines))"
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
        let name = LyricClipRenderer.frozenName(trackID: trackID, bgKey: bgKey, index: index, lines: lines)
        let url = folder.appendingPathComponent(name)
        if FileManager.default.fileExists(atPath: url.path) { return }
        if freezing.contains(name) { return }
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
            LyricClipRenderer.clipName(trackID: trackID, bgKey: bgKey, index: fileIndex, lines: lines))
        let at = min(length - 0.2, max(0.6, lineOffset + 0.6))
        guard FileManager.default.fileExists(atPath: clipURL.path) else { return }
        freezing.insert(name)
        ArtworkDiary.note("frozen kick \(name)")
        Work.later(.utility) {
            let image = Self.previewFrame(of: clipURL, at: at)?.cgImage
            let made: Bool
            if let image {
                made = await LyricClipRenderer.freezeFrame(image: image, length: length, to: url)
            } else {
                made = false
            }
            await MainActor.run {
                LyricVideoStore.shared.freezing.remove(name)
                guard made else { return }
                ArtworkDiary.note("frozen ok \(name)")
                MusicBackend.shared.player.republishNowPlaying()
            }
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
        let time = time + LyricsService.timingOffset(for: track.id)
        if playing { return artwork(for: track, at: time, lyrics: lyrics) }
        return heldArtwork(for: track, at: time, lyrics: lyrics) ?? artwork(for: track, at: time, lyrics: lyrics)
    }

    func ownsAnimatedSlot(lyrics: Lyrics?) -> Bool {
        guard ModSettings.shared.lockScreenLyrics, let lyrics, lyrics.isSynced else { return false }
        return !LyricVideoRenderer.timeline(lyrics).isEmpty
    }

    private static let folderLimit = 200_000_000

    private func sweepMastersIfNeeded(keeping trackID: String) {
        let firstSweep = sweptTracks.isEmpty
        guard sweptTracks.insert(trackID).inserted else { return }
        let folder = folder
        let kept = [trackID, servingID, preloadID].compactMap { $0 }.map { "\(LyricClipRenderer.safe($0))-" }
        let limit = Self.folderLimit
        Work.later(.utility) {
            if firstSweep { LyricClipRenderer.sweepMasters(in: folder) }
            FolderTrim.trim(folder, limit: limit) { url in kept.contains { url.lastPathComponent.hasPrefix($0) } }
        }
    }

    /// A clip URL is only servable when the file is actually there: handing
    /// the system a path whose export is still running poisons the asset —
    /// the slot falls back, and the whole now-playing session (controls
    /// included) can go with it.
    nonisolated private static func existing(_ url: URL?) -> URL? {
        guard let url, FileManager.default.fileExists(atPath: url.path) else { return nil }
        return url
    }

    nonisolated static func coverFile(trackID: String, artURL: URL?, in folder: URL) async -> URL? {
        let stem = "\(LyricClipRenderer.safe(trackID))-cover"
        let url = folder.appendingPathComponent("\(stem)-\(SongCover.tag(artURL)).jpg")
        for name in (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
        where name.hasPrefix(stem) && name.hasSuffix(".jpg") && name != url.lastPathComponent {
            try? FileManager.default.removeItem(at: folder.appendingPathComponent(name))
        }
        if FileManager.default.fileExists(atPath: url.path) {
            let size = ImageStore.pixelSize(atPath: url.path)
            if ArtworkLimits.isLockScreenCover(width: size?.width, height: size?.height) { return url }
            try? FileManager.default.removeItem(at: url)
        }
        guard let artURL else { return nil }
        let image: UIImage?
        if artURL.isFileURL {
            image = ImageStore.decodeLockScreenFile(atPath: artURL.path)
        } else {
            var request = URLRequest(url: SearchHTTP.artworkSized(artURL.absoluteString, to: 1400) ?? artURL)
            request.timeoutInterval = 15
            image = await ArtworkDownload.data(for: request, limit: ArtworkLimits.stillBytes)
                .flatMap { ImageStore.decodeLockScreen($0) }
        }
        guard let image,
              ArtworkLimits.isLockScreenCover(width: Int(image.size.width * image.scale),
                                              height: Int(image.size.height * image.scale)),
              let jpeg = image.jpegData(compressionQuality: 0.9) else { return nil }
        try? jpeg.write(to: url, options: .atomic)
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
        let time = time + LyricsService.timingOffset(for: track.id)
        let index = LyricVideoRenderer.activeIndex(lines, at: time) ?? 0
        let cut = TimeInterval(index)
        if let cached = stillCache, cached.trackID == track.id, abs(cached.cut - cut) < 0.01 {
            return cached.artwork
        }
        let seg = LyricClipRenderer.segment(at: index, lines: lines, duration: track.duration ?? 0)
        guard time >= seg.start - 2 else { return nil }
        guard stillsInFlight.insert(track.id).inserted else { return nil }
        ArtworkDiary.note("still cut requested \(track.id) at \(String(format: "%.1f", cut))")
        let clip = clipFile(track: track, at: time, lyrics: lyrics)
        let tid = track.id
        let artURL = track.artworkURL
        let folder = self.folder
        Work.later(.utility) {
            let image: UIImage?
            if let clip {
                image = Self.previewFrame(of: clip.url, at: clip.at)
            } else {
                let jpg = await Self.coverFile(trackID: tid, artURL: artURL, in: folder)
                let still: CGImage? = jpg.flatMap { url in
                    ImageStore.decodeLockScreenFile(atPath: url.path)?.cgImage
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

    func renderUnlessReady(track: MediaItem,
                           lyrics: Lyrics,
                           duration: TimeInterval,
                           motion: URL?) {
        guard ModSettings.shared.lockScreenLyrics, lyrics.isSynced else { return }
        let lines = LyricVideoRenderer.timeline(lyrics)
        guard !lines.isEmpty else { return }
        sweepMastersIfNeeded(keeping: track.id)
        ensureClip(track: track, lines: lines, index: 0, motion: motion)
        if lines.count > 1 {
            ensureClip(track: track, lines: lines, index: 1, motion: motion)
        }
        let seg = LyricClipRenderer.segment(at: 0, lines: lines, duration: duration)
        if seg.last + 1 < lines.count {
            ensureClip(track: track, lines: lines, index: seg.last + 1, motion: motion)
        }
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
        let name = LyricClipRenderer.clipName(trackID: track.id, bgKey: bgKey, index: fileIndex, lines: lines)
        let url = folder.appendingPathComponent(name)
        if FileManager.default.fileExists(atPath: url.path) { return }
        if rendering[name] != nil { return }
        // One motion bake per song, latest line wins: parallel readers on one
        // file wedged the decoder (samples never arrived, no error), so an
        // older in-flight motion clip yields to the newer kick. Cover windows
        // bake fine in parallel and are left alone.
        if motion != nil, let mine = Self.clipLine(name) {
            let prefix = "\(LyricClipRenderer.safe(track.id))-"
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
            let coverURL: URL?
            if motion == nil {
                coverURL = await Self.coverFile(trackID: tid, artURL: artURL, in: folder) ?? artURL
            } else {
                coverURL = nil
            }
            let result = await LyricClipRenderer.exportClip(trackID: tid,
                                                            lines: lines,
                                                            index: index,
                                                            duration: duration,
                                                            coverURL: coverURL,
                                                            motion: motion,
                                                            folder: folder,
                                                            cancel: handle)
            await MainActor.run {
                if LyricVideoStore.shared.rendering[name] === handle {
                    LyricVideoStore.shared.rendering[name] = nil
                }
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
        let prefixes = (keep + [servingID, preloadID].compactMap { $0 }).map { "\(LyricClipRenderer.safe($0))-" }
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
            renderUnlessReady(track: track, lyrics: lyrics, duration: duration, motion: motionFor(track: track, motion: AnimatedArtworkService.shared.motionAssetURL(for: track)))
        }
    }


    private func clipFile(track: MediaItem, at time: TimeInterval, lyrics: Lyrics) -> (url: URL, at: TimeInterval)? {
        let lines = LyricVideoRenderer.timeline(lyrics)
        guard !lines.isEmpty else { return nil }
        let motion = motionFor(track: track, motion: AnimatedArtworkService.shared.motionAssetURL(for: track))
        let bgKey = motion == nil ? "cover" : "motion"
        let index = min(LyricVideoRenderer.activeIndex(lines, at: time) ?? 0, lines.count - 1)
        let duration = track.duration ?? 0
        let fileIndex: Int
        let start: TimeInterval
        if motion == nil {
            let seg = LyricClipRenderer.segment(at: index, lines: lines, duration: duration)
            fileIndex = seg.first
            start = seg.start
        } else {
            fileIndex = index
            start = LyricClipRenderer.motionLineRange(lines: lines, index: index, duration: duration).start
        }
        let candidate = folder.appendingPathComponent(
            LyricClipRenderer.clipName(trackID: track.id, bgKey: bgKey, index: fileIndex, lines: lines))
        guard FileManager.default.fileExists(atPath: candidate.path),
              LyricVideoRenderer.isPlayableM4V(candidate) else { return nil }
        return (candidate, max(0.5, lines[index].time - start + 0.6))
    }

    nonisolated private static func previewFrame(of master: URL, at time: TimeInterval) -> UIImage? {
        guard AddressCheck.isFile(master, inside: clipFolder) else { return nil }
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
