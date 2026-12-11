import Foundation
import UIKit

@MainActor
final class ArtworkCache {
    static let shared = ArtworkCache()

    private var claimed: Set<URL> = []

    private init() {}

    nonisolated static func pixels(for points: CGFloat) -> Int {
        max(1, Int((points * UIScreen.main.scale).rounded()))
    }

    nonisolated static func source(_ url: URL) -> ImageSource {
        .remote(PictureAddress.same(url))
    }

    nonisolated static func key(_ url: URL, pixels: Int) -> ImageKey {
        ImageKey(source: source(url), pixels: PictureAddress.pixels(pixels, for: url), variant: .plain)
    }

    func image(for url: URL?) -> UIImage? {
        guard let url else { return nil }
        return ImageStore.shared.largest(Self.source(url), .plain)?.payload.image
    }

    private func storedPixels(for url: URL) -> Int {
        ImageStore.shared.largestPixels(Self.source(url), .plain) ?? 0
    }

    private func has(_ url: URL, _ pixels: Int) -> Bool {
        storedPixels(for: url) >= PictureAddress.pixels(pixels, for: url)
    }

    func isCached(_ url: URL, minPixels: Int) -> Bool {
        has(url, minPixels)
    }

    func remember(_ url: URL, pixels: Int, keepsOnDisk: Bool = false) async {
        guard !has(url, pixels) else { return }
        if let running = ImageStore.shared.runningAny(Self.source(url), .plain, atLeast: PictureAddress.pixels(pixels, for: url)) {
            _ = await running.value
            return
        }
        _ = await ImageStore.shared.load(Self.key(url, pixels: pixels)) {
            await Self.fetch(url, pixels: pixels, keepsOnDisk: keepsOnDisk)
        }
    }

    func loadInOrder(_ urls: [URL], pixels: Int) {
        var previous: Task<ImagePayload?, Never>?
        var seen = Set<URL>()
        for url in urls where !url.isFileURL && seen.insert(url).inserted {
            if has(url, pixels) { continue }
            if let running = ImageStore.shared.runningAny(Self.source(url), .plain, atLeast: PictureAddress.pixels(pixels, for: url)) {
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

    private static let newChunkCutoff: TimeInterval = 2.5

    func prefetch(_ urls: [URL], pixels: Int) async {
        let wanted = urls.filter {
            !$0.isFileURL && !has($0, pixels) && !claimed.contains($0)
        }
        guard !wanted.isEmpty else { return }
        claimed.formUnion(wanted)
        let start = Date()
        for chunk in stride(from: 0, to: wanted.count, by: 6) {
            if Date().timeIntervalSince(start) > Self.newChunkCutoff { break }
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

    private nonisolated static func fetch(_ url: URL, pixels: Int, keepsOnDisk: Bool = false) async -> ImageResult? {
        var request = URLRequest(url: keepsOnDisk ? url : shrunkForFetch(url, pixels: pixels))
        request.timeoutInterval = 8
        request.cachePolicy = .returnCacheDataElseLoad
        guard let fetched = await ImageStore.fetchRemote(url, request: request, maxPixel: pixels, keepOnDisk: keepsOnDisk) else {
            return nil
        }
        return ImageResult(ImagePayload(fetched.image), from: fetched.origin)
    }

    nonisolated static func shrunkForFetch(_ url: URL, pixels: Int) -> URL {
        guard let host = url.host?.lowercased() else { return url }
        let roundedUpToHundred = max(100, ((pixels + 99) / 100) * 100)
        var text = url.absoluteString
        let pattern: String
        let prefix: String
        if host.hasSuffix("mzstatic.com") {
            pattern = "([0-9]{2,5})x([0-9]{2,5})([a-z]{2}\\.(?:jpg|jpeg|png|webp))$"
            prefix = ""
        } else if host.contains("dzcdn.net") {
            pattern = "/([0-9]{2,5})x([0-9]{2,5})(-)"
            prefix = "/"
        } else {
            return url
        }
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).last,
              let wRange = Range(match.range(at: 1), in: text),
              let current = Int(text[wRange]), current > roundedUpToHundred,
              let hRange = Range(match.range(at: 2), in: text), let height = Int(text[hRange]),
              let whole = Range(match.range, in: text),
              let tail = Range(match.range(at: 3), in: text) else { return url }
        let scaledHeight = max(1, Int((Double(height) * Double(roundedUpToHundred) / Double(current)).rounded()))
        text.replaceSubrange(whole, with: "\(prefix)\(roundedUpToHundred)x\(scaledHeight)\(text[tail])")
        return URL(string: text) ?? url
    }
}

enum ArtworkDiary {
    private static let url = FileManager.default
        .urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("artwork-diary.log")

    /// Cap for the pull: devicectl copies flake on big files.
    private static let maxLogBytes = 364 * 1024
    private static let keptTailBytes = 150 * 1024

    static func note(_ message: String) {
        #if DEBUG
        let stamp = String(format: "%.3f", Date().timeIntervalSince1970)
        Work.io.write { append(stamp: stamp, message: message) }
        #endif
    }

    private static func append(stamp: String, message: String) {
        let data = Data("\(stamp) \(message)\n".utf8)
        if let handle = try? FileHandle(forWritingTo: url) {
            defer { try? handle.close() }
            _ = try? handle.seekToEnd()
            try? handle.write(contentsOf: data)
        } else {
            try? data.write(to: url)
        }
        trimToRecentTail()
    }

    private static func trimToRecentTail() {
        guard let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
              let size = attrs[.size] as? Int, size > maxLogBytes,
              let handle = try? FileHandle(forReadingFrom: url) else { return }
        _ = try? handle.seek(toOffset: UInt64(size - keptTailBytes))
        let tail = try? handle.readToEnd()
        try? handle.close()
        guard let tail, let newline = tail.firstIndex(of: UInt8(ascii: "\n")) else { return }
        try? tail[tail.index(after: newline)...].write(to: url)
    }
}
