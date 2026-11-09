import CryptoKit
import MediaPlayer
import OSLog
import UIKit

/// Builds the artwork the system draws on the lock screen, in the Dynamic
/// Island, in Control Center and in CarPlay.
///
/// MediaPlayer asks artwork handlers for image data on a BACKGROUND queue, but
/// a closure formed inside `PlaybackCoordinator` (a @MainActor type) is
/// main-actor isolated — Swift 6 then traps the off-main call (EXC_BREAKPOINT
/// in swift_task_isCurrentExecutorWithFlagsImpl). This free-standing enum is
/// nonisolated, so the handler it creates is safe to call from any queue.
///
/// `init(boundsSize:requestHandler:)` is not "here is my image" — it is a
/// promise. `boundsSize` is the largest size (points) the artwork can be
/// rendered at, and the handler is asked for one *specific* size that the
/// system picks per surface: the Dynamic Island asks for one, the lock screen
/// for another, the Control Center tile for a third. Returning a fixed image
/// and ignoring the request is how art ends up missing or blurry.
enum NowPlayingArtwork {
    /// Longest edge we hand the system. The lock-screen tile is ~400 pt, so
    /// 1200 px covers it at 3× with headroom for CarPlay.
    static let maxPixel: CGFloat = 1200

    static func artwork(for image: UIImage) -> MPMediaItemArtwork {
        MPMediaItemArtwork(boundsSize: image.size) { requested in
            render(image, at: requested)
        }
    }

    /// Aspect-fill `image` into exactly `requested` points, never upscaling
    /// past the source's own resolution — upscaling would only add blur, and
    /// the system is free to scale the result itself. Called off the main
    /// thread, so it touches no actor state.
    static func render(_ image: UIImage, at requested: CGSize) -> UIImage {
        let width = max(1, requested.width.rounded())
        let height = max(1, requested.height.rounded())
        let natural = image.size
        guard natural.width > 0, natural.height > 0 else { return image }
        if natural.width == width, natural.height == height { return image }

        let scale = min(1, natural.width / width, natural.height / height)
        let target = CGSize(width: max(1, (width * scale).rounded()),
                            height: max(1, (height * scale).rounded()))

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: target, format: format).image { _ in
            let factor = max(target.width / natural.width, target.height / natural.height)
            let drawn = CGSize(width: natural.width * factor,
                               height: natural.height * factor)
            image.draw(in: CGRect(x: (target.width - drawn.width) / 2,
                                  y: (target.height - drawn.height) / 2,
                                  width: drawn.width,
                                  height: drawn.height))
        }
    }

    /// Decode image data capped at `maxPixel` on the long edge. Covers range
    /// from a 40 KB JPEG to a multi-megabyte embedded PNG; decoding the latter
    /// at full size for a 400 pt tile wastes tens of megabytes.
    static func downsample(_ data: Data, maxPixel: CGFloat = maxPixel) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            return UIImage(data: data)
        }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel,
        ]
        if let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) {
            return UIImage(cgImage: cgImage)
        }
        return UIImage(data: data)
    }
}

/// The animated-artwork counterpart of `NowPlayingArtwork`.
///
/// Built here rather than inside `AnimatedArtworkService` for the same reason as
/// above: MediaPlayer may call these handlers from any queue, and a closure
/// created inside a @MainActor service carries that isolation with it. The
/// handlers also must answer with the *requested* pixel size — the system asks
/// for the shape its current surface wants (3:4 on the lock screen, 1:1
/// elsewhere) and may reject artwork whose aspect is wrong.
enum NowPlayingAnimatedArtwork {
    static func make(id: String, preview: UIImage?, video: URL) -> MPMediaItemAnimatedArtwork {
        MPMediaItemAnimatedArtwork(
            artworkID: id,
            previewImageRequestHandler: { requested in
                guard let preview else { return nil }
                return NowPlayingArtwork.render(preview, at: requested)
            },
            videoAssetFileURLRequestHandler: { _ in
                FileManager.default.fileExists(atPath: video.path) ? video : nil
            }
        )
    }
}

/// Cache backing the lock-screen artwork.
///
/// `updateNowPlayingInfo` writes now-playing info several times a second, so
/// the artwork for the current track is built once and reused. Streaming rows
/// carry *remote* cover URLs (Apple, Deezer, Audius, YouTube) while only local
/// library files carry `file://` URLs — and the old code published artwork only
/// for the latter, which is why the Dynamic Island and lock screen showed no
/// cover at all for anything being streamed or searched. Here a remote cover is
/// fetched once, cached on disk, and then published exactly like a local one.
@MainActor
final class NowPlayingArtworkStore {
    static let shared = NowPlayingArtworkStore()

    private static let log = Logger(subsystem: "music.replica",
                                    category: "NowPlayingArtwork")

    /// Decoded artwork per track id. Covers are megabytes each once decoded, so
    /// this stays small — the disk cache carries everything else.
    private var memory: [String: MPMediaItemArtwork] = [:]
    /// Insertion order, oldest first, for eviction.
    private var order: [String] = []
    private let memoryLimit = 4
    /// Tracks whose cover we already failed to resolve, so a broken URL is not
    /// re-fetched on every now-playing tick.
    private var failed: Set<String> = []
    private var inFlight: Set<String> = []

    private static var folder: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("NowPlayingArtwork", isDirectory: true)
    }

    /// Disk-cache cap. Every distinct remote cover URL lands here as a full
    /// multi-megabyte file and is never revisited, so without a cap the folder
    /// grows one cover per streamed album for as long as the device lives
    /// (the OS only reclaims Caches under storage pressure). 64 MB holds
    /// roughly 40-60 covers — far more than a listening day touches, so the
    /// re-download cost of eviction is rare — while keeping the worst case
    /// flat instead of unbounded. Evicted oldest-first by modification date,
    /// i.e. least-recently-fetched.
    private static let diskLimit = 64_000_000

    /// Enforce `diskLimit` on the cover folder. Runs once per NEW cover
    /// written (writes are rare — one per distinct URL), so the stat pass is
    /// negligible; nothing here touches the bounded in-memory store.
    private static func pruneDiskCache() {
        let fm = FileManager.default
        let keys: [URLResourceKey] = [.contentModificationDateKey, .fileSizeKey]
        guard let files = try? fm.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: keys, options: [.skipsHiddenFiles]
        ) else { return }
        var entries: [(url: URL, size: Int, date: Date)] = []
        var total = 0
        for file in files {
            let values = try? file.resourceValues(forKeys: Set(keys))
            let size = values?.fileSize ?? 0
            total += size
            entries.append((file, size, values?.contentModificationDate ?? .distantPast))
        }
        guard total > diskLimit else { return }
        for entry in entries.sorted(by: { $0.date < $1.date }) where total > diskLimit {
            try? fm.removeItem(at: entry.url)
            total -= entry.size
        }
    }

    /// Stable, filename-safe key for a cover URL. `hashValue` is seeded per
    /// process, so it would miss the cache on every launch.
    private func diskURL(for url: URL) -> URL {
        let digest = SHA256.hash(data: Data(url.absoluteString.utf8))
        let name = digest.map { String(format: "%02x", $0) }.joined()
        return Self.folder.appendingPathComponent(name)
    }

    private func store(_ artwork: MPMediaItemArtwork, for id: String) {
        memory[id] = artwork
        order.removeAll { $0 == id }
        order.append(id)
        while order.count > memoryLimit {
            memory[order.removeFirst()] = nil
        }
    }

    private func touch(_ id: String) {
        order.removeAll { $0 == id }
        order.append(id)
    }

    /// Shared with `ArtworkLoader`: a remote cover fetched for the backdrop /
    /// Now Playing is kept on disk here, so a relaunch doesn't fetch it again.
    func cachedCoverData(for url: URL) -> Data? {
        try? Data(contentsOf: diskURL(for: url))
    }

    func storeCoverData(_ data: Data, for url: URL) {
        try? FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
        guard (try? data.write(to: diskURL(for: url), options: .atomic)) != nil else { return }
        Self.pruneDiskCache()
    }

    /// Synchronous lookup used while publishing now-playing info. Local covers
    /// decode here (once per track); remote covers only return if `prepare`
    /// has already cached them, so this never blocks on the network.
    func artwork(for track: MediaItem) -> MPMediaItemArtwork? {
        if let cached = memory[track.id] {
            touch(track.id)
            return cached
        }
        guard let url = ArtworkStore.rebasedArtworkURL(track.artworkURL),
              !failed.contains(track.id) else { return nil }

        let image: UIImage?
        if url.isFileURL {
            image = UIImage(contentsOfFile: url.path)
        } else if let data = try? Data(contentsOf: diskURL(for: url)) {
            image = NowPlayingArtwork.downsample(data)
        } else {
            return nil // remote and not cached yet — `prepare` will fetch it
        }

        guard let image else {
            failed.insert(track.id)
            return nil
        }
        let artwork = NowPlayingArtwork.artwork(for: image)
        store(artwork, for: track.id)
        return artwork
    }

    /// Fetch and cache artwork that is not ready yet. Returns `true` when a
    /// cover became available, so the caller can republish now-playing info.
    func prepare(for track: MediaItem) async -> Bool {
        if memory[track.id] != nil { return false }
        guard let url = ArtworkStore.rebasedArtworkURL(track.artworkURL) else { return false }
        if url.isFileURL { return artwork(for: track) != nil }
        guard !inFlight.contains(track.id) else { return false }

        inFlight.insert(track.id)
        defer { inFlight.remove(track.id) }

        if let data = try? Data(contentsOf: diskURL(for: url)),
           let image = NowPlayingArtwork.downsample(data) {
            store(NowPlayingArtwork.artwork(for: image), for: track.id)
            return true
        }

        guard let (data, response) = try? await URLSession.shared.data(from: url) else {
            Self.log.error("cover download failed: \(url.absoluteString, privacy: .public)")
            failed.insert(track.id)
            return false
        }
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            Self.log.error("cover HTTP \(http.statusCode) for \(url.absoluteString, privacy: .public)")
            failed.insert(track.id)
            return false
        }
        guard let image = NowPlayingArtwork.downsample(data) else {
            Self.log.error("cover not decodable: \(url.absoluteString, privacy: .public)")
            failed.insert(track.id)
            return false
        }
        try? FileManager.default.createDirectory(at: Self.folder,
                                                 withIntermediateDirectories: true)
        try? data.write(to: diskURL(for: url), options: .atomic)
        Self.pruneDiskCache()
        store(NowPlayingArtwork.artwork(for: image), for: track.id)
        Self.log.info("cover ready for \"\(track.title, privacy: .public)\"")
        return true
    }
}
