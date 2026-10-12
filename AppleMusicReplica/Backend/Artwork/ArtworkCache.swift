import Foundation
import ImageIO
import UIKit

/// Artwork that is already in memory, so a screen never shows a spinner for a
/// picture it has fetched.
///
/// `ArtworkView` draws remote covers with `AsyncImage`, which is a placeholder
/// until the bytes land — right for a scrolling library, wrong for a screen
/// whose whole identity is its pictures. The artist page is a photograph, an
/// avatar row and four rails of covers, all of which arrive in one payload, so
/// cards fading in one at a time is the screen assembling itself in front of
/// the user. Instead the page **prefetches every URL it is about to draw**
/// while its payload is still landing, and `ArtworkView` asks here first: a hit
/// draws on the first frame, and only a miss falls back to `AsyncImage`.
///
/// One rendering is kept per URL, decoded downsampled to a sane pixel size
/// (`CGImageSourceCreateThumbnailAtIndex`, so a 1400 px source never becomes a
/// 7.8 MB bitmap). A request for a smaller size than what is stored is answered
/// from the stored image — SwiftUI scales it down on the GPU for free — which
/// means an inexact size guess costs nothing.
@MainActor
final class ArtworkCache {
    static let shared = ArtworkCache()

    /// Costed by decoded bytes so the system can drop this under pressure; the
    /// point is that a page's worth of art fits comfortably (see the sizes the
    /// artist page asks for: rails at 600 px, the header at 1200).
    private let images: NSCache<NSURL, UIImage> = {
        let cache = NSCache<NSURL, UIImage>()
        cache.countLimit = 400
        cache.totalCostLimit = 120 * 1024 * 1024
        return cache
    }()

    /// URLs already queued or fetched, so a second shelf asking for the same
    /// cover does not fetch it twice.
    private var claimed: Set<URL> = []
    private var prefetching = false

    private init() {}

    /// Point size → the pixels this screen actually has. Both the prefetch and
    /// `ArtworkView` come through here, so their ideas of "the same picture"
    /// agree.
    nonisolated static func pixels(for points: CGFloat) -> Int {
        let scale = max(1, UIScreen.main.scale)
        return max(1, Int((points * scale).rounded()))
    }

    /// Synchronous hit. Nil means "not here" — the caller decides what to show
    /// while it arrives.
    func image(for url: URL?) -> UIImage? {
        guard let url else { return nil }
        return images.object(forKey: url as NSURL)
    }

    /// Remember a decoded image (the `AsyncImage` path stores what it loaded, so
    /// scrolling back and forth stops re-fetching).
    func store(_ image: UIImage, for url: URL?) {
        guard let url else { return }
        let cost = Int(image.size.width * image.size.height * 4)
        images.setObject(image, forKey: url as NSURL, cost: cost)
    }

    /// Keep whatever `AsyncImage` just displayed, so the next visit draws it
    /// synchronously. Its bytes are already in `URLCache`, so this costs a
    /// decode, not a fetch.
    func remember(_ url: URL, pixels: Int) async {
        guard image(for: url) == nil else { return }
        guard let image = await Self.fetch(url, pixels: pixels) else { return }
        store(image, for: url)
    }

    /// Fetch `urls` in parallel, downsampled to `pixels`, and give up after
    /// `deadline` so a slow or dead URL can never hold a screen back. Whatever
    /// arrived by then is in the cache; the rest is left to `AsyncImage`.
    func prefetch(_ urls: [URL], pixels: Int, deadline: TimeInterval = 2.5) async {
        let wanted = urls.filter { !$0.isFileURL && !claimed.contains($0) }
        guard !wanted.isEmpty else { return }
        claimed.formUnion(wanted)
        for url in wanted { if images.object(forKey: url as NSURL) != nil { _ = claimed.remove(url) } }

        let start = Date()
        // Six at a time: enough to fill a screen's worth of cards in one round
        // trip, few enough that the payload's own request is not starved.
        for chunk in stride(from: 0, to: wanted.count, by: 6) {
            if Date().timeIntervalSince(start) > deadline { break }
            let slice = Array(wanted[chunk..<min(chunk + 6, wanted.count)])
            // The fetches run off this actor (and so cannot touch the cache),
            // and their results are stored back here on the main actor.
            var loaded: [(url: URL, image: UIImage)] = []
            await withTaskGroup(of: (url: URL, image: UIImage)?.self) { group in
                for url in slice {
                    group.addTask {
                        guard let image = await ArtworkCache.fetch(url, pixels: pixels) else { return nil }
                        return (url, image)
                    }
                }
                for await result in group {
                    if let result { loaded.append(result) }
                }
            }
            for entry in loaded { store(entry.image, for: entry.url) }
        }
        // A failed batch stays claimed for a while, but a later visit should be
        // able to try again rather than showing the placeholder forever.
        for url in wanted where images.object(forKey: url as NSURL) == nil {
            claimed.remove(url)
        }
    }

    /// Download + downsample off the main actor. `prefetching`/`claimed` are
    /// main-actor state, which is why the decode happens here and the store
    /// there.
    private nonisolated static func fetch(_ url: URL, pixels: Int) async -> UIImage? {
        var request = URLRequest(url: url)
        request.timeoutInterval = 8
        request.cachePolicy = .returnCacheDataElseLoad
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode ?? 200 < 400 else { return nil }
        return downsample(data, to: pixels)
    }

    /// Decode straight to the size we need. `kCGImageSourceShouldCacheImmediately`
    /// forces the decode now (instead of on first draw, which is what makes art
    /// pop in a beat late), and the thumbnail option never materialises the full
    /// bitmap.
    private nonisolated static func downsample(_ data: Data, to pixels: Int) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: pixels,
        ]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        return UIImage(cgImage: cg)
    }
}


/// Diagnostic ledger for the lock-screen artwork.
///
/// MediaPlayer never reports what it does with what we hand it — which
/// now-playing key it took, what size it asked for, whether it ever asked for
/// the video at all — and the screen is the only other witness. This appends
/// those requests to `Documents/artwork-diary.log` in the app container, so a
/// run on the device can be read back from the Mac instead of inferred from it.
enum ArtworkDiary {
    private static let lock = NSLock()
    private static let url = FileManager.default
        .urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("artwork-diary.log")

    /// Cap for the pull: devicectl copies flake on big files, and only the
    /// recent window ever matters. Halves the file instead of truncating it,
    /// so a bake in progress keeps its context.
    static func note(_ message: String) {
        lock.lock()
        defer { lock.unlock() }
        let stamp = String(format: "%.3f", Date().timeIntervalSince1970)
        guard let data = "\(stamp) \(message)\n".data(using: .utf8) else { return }
        if let handle = try? FileHandle(forWritingTo: url) {
            defer { try? handle.close() }
            _ = try? handle.seekToEnd()
            try? handle.write(contentsOf: data)
        } else {
            try? data.write(to: url)
        }
        if let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
           let size = attrs[.size] as? Int, size > 364 * 1024,
           let handle = try? FileHandle(forReadingFrom: url) {
            _ = try? handle.seek(toOffset: UInt64(size - 150 * 1024))
            var tail = try? handle.readToEnd()
            try? handle.close()
            if let t = tail, let nl = t.firstIndex(of: UInt8(ascii: "\n")) {
                tail = t[t.index(after: nl)...]
                try? tail?.write(to: url)
            }
        }
    }
}
