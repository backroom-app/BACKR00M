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
    /// The pixel size of the bitmap kept per URL — always the LARGEST
    /// rendering fetched so far. Small views reading a big bitmap get a
    /// free GPU downscale; a big view must never read a small bitmap, so
    /// `store` refuses to replace a bigger rendering with a smaller one
    /// and `remember`/`prefetch` refetch when the stored size is too small.
    /// (`NSCache` can evict silently, so `image(for:)` drops the size claim
    /// together with a missing bitmap — otherwise an evicted URL would read
    /// "cached big" forever and never refetch.)
    private var sizes: [URL: Int] = [:]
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
    /// while it arrives. Also drops the size claim for an evicted bitmap
    /// (see `sizes`).
    func image(for url: URL?) -> UIImage? {
        guard let url else { return nil }
        guard let image = images.object(forKey: url as NSURL) else {
            sizes.removeValue(forKey: url)
            return nil
        }
        return image
    }

    /// Pixels of the bitmap actually kept, or 0 when nothing usable is
    /// cached. The single number the whole file decides by.
    func storedPixels(for url: URL) -> Int {
        guard image(for: url) != nil else { return 0 }
        return sizes[url] ?? 0
    }

    /// Whether the cache can serve `url` at `minPixels` without a fetch —
    /// what `ArtworkView`'s retry task asks before standing down.
    func isCached(_ url: URL, minPixels: Int) -> Bool {
        storedPixels(for: url) >= minPixels
    }

    /// Remember a decoded image (the `AsyncImage` path stores what it loaded, so
    /// scrolling back and forth stops re-fetching). Largest wins: a smaller
    /// rendering never replaces the stored one.
    func store(_ image: UIImage, for url: URL?, pixels: Int) {
        guard let url else { return }
        if let current = sizes[url], current >= pixels, self.image(for: url) != nil { return }
        let cost = Int(image.size.width * image.size.height * 4)
        images.setObject(image, forKey: url as NSURL, cost: cost)
        sizes[url] = pixels
    }

    /// Keep whatever `AsyncImage` just displayed, so the next visit draws it
    /// synchronously. Its bytes are already in `URLCache`, so this costs a
    /// decode, not a fetch. Refetches when the stored rendering is smaller
    /// than this view needs (a 48 pt row must not pin a 144 px bitmap that
    /// the 254 pt header then has to upscale).
    func remember(_ url: URL, pixels: Int) async {
        guard storedPixels(for: url) < pixels else { return }
        // One download per URL at a time: search lists show the same album
        // cover on many rows, and each row used to fetch + decode its own.
        if let running = inflight[url], running.pixels >= pixels {
            if let image = await running.task.value { store(image, for: url, pixels: running.pixels) }
            return
        }
        let task = Task.detached(priority: .userInitiated) { await ArtworkCache.fetch(url, pixels: pixels) }
        inflight[url] = (pixels, task)
        let image = await task.value
        if inflight[url]?.task == task { inflight[url] = nil }
        if let image { store(image, for: url, pixels: pixels) }
    }

    private var inflight: [URL: (pixels: Int, task: Task<UIImage?, Never>)] = [:]

    /// Load a list's covers so they appear top to bottom: every download runs
    /// in parallel, but each one resolves only after the cover above it, so a
    /// fast cover lower down waits instead of popping in out of order. Views
    /// asking for the same URL (`remember`) share these tasks, so they reveal
    /// in the same order. Duplicate URLs load once.
    func loadInOrder(_ urls: [URL], pixels: Int) {
        var previous: Task<UIImage?, Never>?
        var seen = Set<URL>()
        for url in urls where !url.isFileURL && seen.insert(url).inserted {
            if storedPixels(for: url) >= pixels { continue }
            if let running = inflight[url], running.pixels >= pixels { previous = running.task; continue }
            let prior = previous
            let task = Task.detached(priority: .userInitiated) { () -> UIImage? in
                let image = await ArtworkCache.fetch(url, pixels: pixels)
                _ = await prior?.value
                return image
            }
            inflight[url] = (pixels, task)
            previous = task
            Task { @MainActor in
                let image = await task.value
                if self.inflight[url]?.task == task { self.inflight[url] = nil }
                if let image { self.store(image, for: url, pixels: pixels) }
            }
        }
    }

    /// Fetch `urls` in parallel, downsampled to `pixels`, and give up after
    /// `deadline` so a slow or dead URL can never hold a screen back. Whatever
    /// arrived by then is in the cache; the rest is left to `AsyncImage`.
    func prefetch(_ urls: [URL], pixels: Int, deadline: TimeInterval = 2.5) async {
        // Size-aware: skip file URLs, in-flight fetches, and anything
        // already cached at (or above) the requested size. A smaller cached
        // rendering does NOT excuse a fetch — it gets replaced below.
        let wanted = urls.filter {
            !$0.isFileURL && storedPixels(for: $0) < pixels && !claimed.contains($0)
        }
        guard !wanted.isEmpty else { return }
        claimed.formUnion(wanted)
        for url in wanted { if storedPixels(for: url) >= pixels { _ = claimed.remove(url) } }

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
            for entry in loaded { store(entry.image, for: entry.url, pixels: pixels) }
        }
        // `claimed` is only an in-flight guard, not a forever ledger: every
        // URL in this batch leaves it now (success or failure), so a later
        // visit — possibly asking for a LARGER rendering — fetches again
        // rather than finding a stale claim and showing the small bitmap
        // forever. Failures therefore retry on the next visit by design.
        claimed.subtract(wanted)
    }

    /// Download + downsample off the main actor. `prefetching`/`claimed` are
    /// main-actor state, which is why the decode happens here and the store
    /// there.
    private nonisolated static func fetch(_ url: URL, pixels: Int) async -> UIImage? {
        var request = URLRequest(url: sizedForFetch(url, pixels: pixels))
        request.timeoutInterval = 8
        request.cachePolicy = .returnCacheDataElseLoad
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode ?? 200 < 400 else { return nil }
        return downsample(data, to: pixels)
    }

    /// Ask the image CDN for (about) the size we draw instead of the large
    /// render the URL names: a 56 pt search row needs 168 px, and catalog
    /// URLs are upsized to 600-1200 px for headers — several times the bytes
    /// and decode work per row. Only Apple (mzstatic) and Deezer (dzcdn)
    /// templates are rewritten, and only ever DOWN; the cache still keys by
    /// the original URL, so a bigger view fetches its own bigger render.
    nonisolated static func sizedForFetch(_ url: URL, pixels: Int) -> URL {
        guard let host = url.host?.lowercased() else { return url }
        let target = max(100, ((pixels + 99) / 100) * 100) // round up to a CDN-friendly size
        var text = url.absoluteString
        let pattern: String
        if host.hasSuffix("mzstatic.com") {
            pattern = "([0-9]{2,5})x([0-9]{2,5})([a-z]{2}\\.(?:jpg|jpeg|png|webp))$"
        } else if host.contains("dzcdn.net") {
            pattern = "/([0-9]{2,5})x([0-9]{2,5})(-)"
        } else {
            return url
        }
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).last,
              let wRange = Range(match.range(at: 1), in: text),
              let current = Int(text[wRange]), current > target,
              let hRange = Range(match.range(at: 2), in: text), let height = Int(text[hRange]),
              let whole = Range(match.range, in: text),
              let tail = Range(match.range(at: 3), in: text) else { return url }
        let prefix = host.contains("dzcdn.net") ? "/" : ""
        let scaledHeight = max(1, Int((Double(height) * Double(target) / Double(current)).rounded()))
        text.replaceSubrange(whole, with: "\(prefix)\(target)x\(scaledHeight)\(text[tail])")
        return URL(string: text) ?? url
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
