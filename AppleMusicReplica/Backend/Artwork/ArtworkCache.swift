import Foundation
import UIKit

@MainActor
final class ArtworkCache {
    static let shared = ArtworkCache()

    private var claimed: Set<URL> = []

    private init() {}

    nonisolated static func pixels(for points: CGFloat) -> Int {
        let scale = max(1, UIScreen.main.scale)
        return max(1, Int((points * scale).rounded()))
    }

    nonisolated private static func key(_ url: URL, pixels: Int) -> ImageKey {
        ImageKey(source: .remote(url), pixels: pixels, variant: .plain)
    }

    func image(for url: URL?) -> UIImage? {
        guard let url else { return nil }
        return ImageStore.shared.largest(.remote(url), .plain)?.payload.image
    }

    func storedPixels(for url: URL) -> Int {
        ImageStore.shared.largest(.remote(url), .plain)?.pixels ?? 0
    }

    func isCached(_ url: URL, minPixels: Int) -> Bool {
        storedPixels(for: url) >= minPixels
    }

    func store(_ image: UIImage, for url: URL?, pixels: Int) {
        guard let url, storedPixels(for: url) < pixels else { return }
        ImageStore.shared.put(ImagePayload(image), for: Self.key(url, pixels: pixels))
    }

    func remember(_ url: URL, pixels: Int) async {
        guard storedPixels(for: url) < pixels else { return }
        if let running = ImageStore.shared.running(.remote(url), .plain, atLeast: pixels) {
            _ = await running.value
            return
        }
        _ = await ImageStore.shared.load(Self.key(url, pixels: pixels)) { await Self.fetch(url, pixels: pixels) }
    }

    func loadInOrder(_ urls: [URL], pixels: Int) {
        var previous: Task<ImagePayload?, Never>?
        var seen = Set<URL>()
        for url in urls where !url.isFileURL && seen.insert(url).inserted {
            if storedPixels(for: url) >= pixels { continue }
            if let running = ImageStore.shared.running(.remote(url), .plain, atLeast: pixels) {
                previous = running
                continue
            }
            let prior = previous
            previous = ImageStore.shared.start(Self.key(url, pixels: pixels)) {
                let result = await Self.fetch(url, pixels: pixels)
                _ = await prior?.value
                return result
            }
        }
    }

    func prefetch(_ urls: [URL], pixels: Int, deadline: TimeInterval = 2.5) async {
        let wanted = urls.filter {
            !$0.isFileURL && storedPixels(for: $0) < pixels && !claimed.contains($0)
        }
        guard !wanted.isEmpty else { return }
        claimed.formUnion(wanted)
        let start = Date()
        for chunk in stride(from: 0, to: wanted.count, by: 6) {
            if Date().timeIntervalSince(start) > deadline { break }
            let slice = Array(wanted[chunk..<min(chunk + 6, wanted.count)])
            await withTaskGroup(of: Void.self) { group in
                for url in slice {
                    group.addTask {
                        _ = await ImageStore.shared.load(Self.key(url, pixels: pixels)) {
                            await Self.fetch(url, pixels: pixels)
                        }
                    }
                }
            }
        }
        claimed.subtract(wanted)
    }

    private nonisolated static func fetch(_ url: URL, pixels: Int) async -> ImageResult? {
        var request = URLRequest(url: sizedForFetch(url, pixels: pixels))
        request.timeoutInterval = 8
        request.cachePolicy = .returnCacheDataElseLoad
        guard let fetched = await ImageStore.fetchRemote(url, request: request, maxPixel: pixels, keepOnDisk: false) else {
            return nil
        }
        return ImageResult(ImagePayload(fetched.image), from: fetched.origin)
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
}

/// Diagnostic ledger for the lock-screen artwork.
///
/// MediaPlayer never reports what it does with what we hand it — which
/// now-playing key it took, what size it asked for, whether it ever asked for
/// the video at all — and the screen is the only other witness. This appends
/// those requests to `Documents/artwork-diary.log` in the app container, so a
/// run on the device can be read back from the Mac instead of inferred from it.
enum ArtworkDiary {
    private static let url = FileManager.default
        .urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("artwork-diary.log")

    /// Cap for the pull: devicectl copies flake on big files, and only the
    /// recent window ever matters. Halves the file instead of truncating it,
    /// so a bake in progress keeps its context.
    static func note(_ message: String) {
        let stamp = String(format: "%.3f", Date().timeIntervalSince1970)
        Work.io.write { append(stamp: stamp, message: message) }
    }

    private static func append(stamp: String, message: String) {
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
