import MediaPlayer
import OSLog
import UIKit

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
    static let maxPixel = 1200

    static func artwork(for image: UIImage, dimmed: Bool = false) -> MPMediaItemArtwork {
        MPMediaItemArtwork(boundsSize: image.size) { requested in
            render(image, at: requested, dimmed: dimmed)
        }
    }

    static func render(_ image: UIImage, at requested: CGSize, dimmed: Bool = false) -> UIImage {
        let width = max(1, requested.width.rounded())
        let height = max(1, requested.height.rounded())
        let natural = image.size
        guard natural.width > 0, natural.height > 0 else { return image }
        if natural.width == width, natural.height == height, !dimmed { return image }

        let scale = min(1, natural.width / width, natural.height / height)
        let target = CGSize(width: max(1, (width * scale).rounded()),
                            height: max(1, (height * scale).rounded()))

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: target, format: format).image { context in
            context.cgContext.setFillColor(gray: 0, alpha: 1)
            context.cgContext.fill(CGRect(origin: .zero, size: target))
            let factor = max(target.width / natural.width, target.height / natural.height)
            let drawn = CGSize(width: natural.width * factor,
                               height: natural.height * factor)
            image.draw(in: CGRect(x: (target.width - drawn.width) / 2,
                                  y: (target.height - drawn.height) / 2,
                                  width: drawn.width,
                                  height: drawn.height),
                       blendMode: .normal, alpha: dimmed ? Design.Shared.goneCoverOpacity : 1)
        }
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

    private var misses = CoverMisses()

    private static func key(_ cover: SongCover.Shown) -> ImageKey? {
        guard let url = cover.url else { return nil }
        let source = cover.dimmed ? ImageSource.id(url.absoluteString + ".dim") : ImageSource(url)
        return ImageKey(source: source, pixels: NowPlayingArtwork.maxPixel, variant: .lockScreen)
    }

    func artwork(for track: MediaItem) -> MPMediaItemArtwork? {
        let cover = MusicBackend.shared.player.displayCover(for: track)
        guard let key = Self.key(cover) else { return nil }
        if let cached = ImageStore.shared.cached(key)?.object as? MPMediaItemArtwork {
            return cached
        }
        guard misses.mayTry(cover.url?.absoluteString ?? "", now: Date()) else { return nil }
        Task {
            if await prepare(for: track) { MusicBackend.shared.player.republishNowPlaying() }
        }
        return nil
    }

    func prepare(for track: MediaItem) async -> Bool {
        let cover = MusicBackend.shared.player.displayCover(for: track)
        guard let stored = cover.url, let key = Self.key(cover) else { return false }
        guard ImageStore.shared.cached(key) == nil, !ImageStore.shared.isLoading(key) else { return false }
        let title = track.title
        let dimmed = cover.dimmed
        let built = await ImageStore.shared.load(key) { await Self.build(stored, dimmed: dimmed, title: title) }
        if built == nil { misses.missed(stored.absoluteString, now: Date()) } else { misses.found(stored.absoluteString) }
        return built != nil
    }

    nonisolated private static func build(_ stored: URL, dimmed: Bool, title: String) async -> ImageResult? {
        let url = ArtworkStore.rebasedArtworkURL(stored) ?? stored
        let image: UIImage
        let origin: ImageOrigin
        if url.isFileURL {
            guard let decoded = ImageStore.decodeFile(atPath: url.path, maxPixel: NowPlayingArtwork.maxPixel) else {
                log.error("cover not available: \(url.lastPathComponent, privacy: .private)")
                return nil
            }
            image = decoded
            origin = .decode
        } else {
            guard let fetched = await ImageStore.fetchRemote(url, maxPixel: NowPlayingArtwork.maxPixel,
                                                             keepOnDisk: true) else {
                log.error("cover not available: \(url.absoluteString, privacy: .private)")
                return nil
            }
            image = fetched.image
            origin = fetched.origin
        }
        log.info("cover ready for \"\(title, privacy: .private)\"")
        return ImageResult(ImagePayload(object: NowPlayingArtwork.artwork(for: image, dimmed: dimmed), cost: ImagePayload.cost(of: image)),
                           from: origin)
    }
}
