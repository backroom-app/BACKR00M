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
        ImageStore.decode(data, maxPixel: Int(maxPixel))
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

@MainActor
final class NowPlayingArtworkStore {
    static let shared = NowPlayingArtworkStore()

    nonisolated private static let log = Logger(subsystem: "backroom", category: "NowPlayingArtwork")

    private var failed: Set<String> = []

    private static func key(_ track: MediaItem) -> ImageKey {
        ImageKey(source: .id(track.id), pixels: Int(NowPlayingArtwork.maxPixel), variant: .lockScreen)
    }

    func artwork(for track: MediaItem) -> MPMediaItemArtwork? {
        if let cached = ImageStore.shared.cached(Self.key(track))?.object as? MPMediaItemArtwork {
            return cached
        }
        guard track.artworkURL != nil, !failed.contains(track.id) else { return nil }
        Task {
            if await prepare(for: track) { MusicBackend.shared.player.republishNowPlaying() }
        }
        return nil
    }

    func prepare(for track: MediaItem) async -> Bool {
        let key = Self.key(track)
        guard ImageStore.shared.cached(key) == nil, !ImageStore.shared.isLoading(key),
              let stored = track.artworkURL else { return false }
        let title = track.title
        let built = await ImageStore.shared.load(key) { await Self.build(stored, title: title) }
        if built == nil { failed.insert(track.id) }
        return built != nil
    }

    nonisolated private static func build(_ stored: URL, title: String) async -> ImageResult? {
        let url = ArtworkStore.rebasedArtworkURL(stored) ?? stored
        let image: UIImage
        let origin: ImageOrigin
        if url.isFileURL {
            guard let data = try? Data(contentsOf: url), let decoded = NowPlayingArtwork.downsample(data) else {
                return nil
            }
            image = decoded
            origin = .decode
        } else {
            guard let fetched = await ImageStore.fetchRemote(url, maxPixel: Int(NowPlayingArtwork.maxPixel),
                                                             keepOnDisk: true) else {
                log.error("cover not available: \(url.absoluteString, privacy: .public)")
                return nil
            }
            image = fetched.image
            origin = fetched.origin
        }
        log.info("cover ready for \"\(title, privacy: .public)\"")
        return ImageResult(ImagePayload(object: NowPlayingArtwork.artwork(for: image), cost: ImagePayload.cost(of: image)),
                           from: origin)
    }
}
