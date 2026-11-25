import CryptoKit
import ImageIO
import UIKit

enum ImageSource: Hashable, Sendable {
    case file(String)
    case remote(URL)
    case id(String)

    init(_ url: URL) {
        self = url.isFileURL ? .file(url.path) : .remote(url)
    }

    var label: String {
        switch self {
        case .file(let path): (path as NSString).lastPathComponent
        case .remote(let url): url.lastPathComponent
        case .id(let id): String(id.prefix(40))
        }
    }

    var subject: ActivitySubject {
        switch self {
        case .file(let path): .artwork(path)
        case .remote(let url): .url(url)
        case .id(let id): .text(id)
        }
    }
}

enum ImageVariant: String, Sendable {
    case plain
    case blurredBackdrop = "blurred-backdrop"
    case backdropTextures = "backdrop-textures"
    case lockScreen = "lock-screen"
    case bar
}

struct ImageKey: Hashable, Sendable {
    let source: ImageSource
    let pixels: Int
    let variant: ImageVariant
}

struct ImagePayload: @unchecked Sendable {
    let object: AnyObject
    let cost: Int

    init(_ image: UIImage) {
        object = image
        cost = Self.cost(of: image)
    }

    init(object: AnyObject, cost: Int) {
        self.object = object
        self.cost = max(1, cost)
    }

    var image: UIImage? { object as? UIImage }

    static func cost(of image: UIImage) -> Int {
        if let cg = image.cgImage { return max(1, cg.bytesPerRow * cg.height) }
        return max(1, Int(image.size.width * image.scale * image.size.height * image.scale * 4))
    }
}

enum ImageOrigin: String, Sendable {
    case memory, disk, decode

    var shown: String {
        switch self {
        case .memory: "From memory"
        case .disk: "From disk"
        case .decode: "Decoded"
        }
    }
}

struct ImageResult: Sendable {
    let payload: ImagePayload
    let origin: ImageOrigin

    init(_ payload: ImagePayload, from origin: ImageOrigin) {
        self.payload = payload
        self.origin = origin
    }
}

final class ImageStore: @unchecked Sendable {
    static let shared = ImageStore(costLimit: 160 * 1024 * 1024)

    private struct Group: Hashable {
        let source: ImageSource
        let variant: ImageVariant
    }

    private struct Entry {
        let payload: ImagePayload
        var used: UInt64
    }

    private let lock = NSLock()
    private let costLimit: Int
    private var entries: [ImageKey: Entry] = [:]
    private var sizes: [Group: Set<Int>] = [:]
    private var running: [ImageKey: Task<ImagePayload?, Never>] = [:]
    private var totalCost = 0
    private var clock: UInt64 = 0
    private var hits = 0
    private var misses = 0

    init(costLimit: Int) {
        self.costLimit = costLimit
        NotificationCenter.default.addObserver(forName: UIApplication.didReceiveMemoryWarningNotification,
                                               object: nil, queue: nil) { [weak self] _ in
            self?.removeAll()
        }
    }

    func cached(_ key: ImageKey) -> ImagePayload? {
        lock.withLock { counted(touch(key)) }
    }

    var row: CacheRow {
        lock.withLock { CacheRow(name: "Images", entries: entries.count, hits: hits, misses: misses) }
    }

    func image(_ key: ImageKey) -> UIImage? {
        cached(key)?.image
    }

    func largest(_ source: ImageSource, _ variant: ImageVariant) -> (pixels: Int, payload: ImagePayload)? {
        lock.withLock {
            guard let pixels = sizes[Group(source: source, variant: variant)]?.max(),
                  let payload = counted(touch(ImageKey(source: source, pixels: pixels, variant: variant))) else { return nil }
            return (pixels, payload)
        }
    }

    func isLoading(_ key: ImageKey) -> Bool {
        lock.withLock { running[key] != nil }
    }

    func running(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> Task<ImagePayload?, Never>? {
        lock.withLock {
            running.first { $0.key.source == source && $0.key.variant == variant && $0.key.pixels >= pixels }?.value
        }
    }

    func put(_ payload: ImagePayload, for key: ImageKey) {
        lock.withLock { insert(payload, for: key) }
    }

    func remove(_ source: ImageSource) {
        lock.withLock {
            for key in entries.keys where key.source == source { drop(key) }
        }
    }

    func removeAll() {
        lock.withLock {
            entries.removeAll()
            sizes.removeAll()
            totalCost = 0
        }
    }

    func load(_ key: ImageKey,
              priority: TaskPriority = .userInitiated,
              _ work: @escaping @Sendable () async -> ImageResult?) async -> ImagePayload? {
        if let hit = cached(key) { return hit }
        return await start(key, priority: priority, work).value
    }

    @discardableResult
    func start(_ key: ImageKey,
               priority: TaskPriority = .userInitiated,
               _ work: @escaping @Sendable () async -> ImageResult?) -> Task<ImagePayload?, Never> {
        lock.withLock {
            if let existing = running[key] { return existing }
            if let hit = touch(key) { return Task { hit } }
            let task = Task.detached(priority: priority) { [self] () -> ImagePayload? in
                let started = CFAbsoluteTimeGetCurrent()
                let token = Activity.begin(.artwork, key.variant.rawValue, key.source.subject)
                let result = await work()
                Activity.end(token, detail: result?.origin.shown ?? "Not found")
                finish(key, result?.payload)
                if let result { Self.note(key, result.origin, since: started) }
                return result?.payload
            }
            running[key] = task
            return task
        }
    }

    private func finish(_ key: ImageKey, _ payload: ImagePayload?) {
        lock.withLock {
            running[key] = nil
            if let payload { insert(payload, for: key) }
        }
    }

    private func counted(_ payload: ImagePayload?) -> ImagePayload? {
        if payload == nil { misses += 1 } else { hits += 1 }
        return payload
    }

    private func touch(_ key: ImageKey) -> ImagePayload? {
        guard var entry = entries[key] else { return nil }
        clock += 1
        entry.used = clock
        entries[key] = entry
        return entry.payload
    }

    private func insert(_ payload: ImagePayload, for key: ImageKey) {
        drop(key)
        clock += 1
        entries[key] = Entry(payload: payload, used: clock)
        sizes[Group(source: key.source, variant: key.variant), default: []].insert(key.pixels)
        totalCost += payload.cost
        while totalCost > costLimit, entries.count > 1,
              let oldest = entries.min(by: { $0.value.used < $1.value.used })?.key {
            drop(oldest)
        }
    }

    private func drop(_ key: ImageKey) {
        guard let entry = entries.removeValue(forKey: key) else { return }
        totalCost -= entry.payload.cost
        let group = Group(source: key.source, variant: key.variant)
        sizes[group]?.remove(key.pixels)
        if sizes[group]?.isEmpty == true { sizes[group] = nil }
    }

    private static func note(_ key: ImageKey, _ origin: ImageOrigin, since started: CFAbsoluteTime) {
        #if DEBUG
        let ms = Int(((CFAbsoluteTimeGetCurrent() - started) * 1000).rounded())
        TouchLog.log("image \(key.variant.rawValue) \(key.source.label)@\(key.pixels) from \(origin.rawValue) \(ms)ms")
        #endif
    }
}

extension ImageStore {
    nonisolated static func decode(_ data: Data, maxPixel: Int) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return UIImage(data: data) }
        return thumbnail(source, maxPixel: maxPixel) ?? UIImage(data: data)
    }

    nonisolated static func decodeFile(atPath path: String, maxPixel: Int) -> UIImage? {
        guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil) else { return nil }
        return thumbnail(source, maxPixel: maxPixel)
    }

    private nonisolated static func thumbnail(_ source: CGImageSource, maxPixel: Int) -> UIImage? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel,
        ]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return UIImage(cgImage: cg)
    }

    nonisolated static func fetchRemote(_ url: URL,
                                        request: URLRequest? = nil,
                                        maxPixel: Int,
                                        keepOnDisk: Bool) async -> (image: UIImage, origin: ImageOrigin)? {
        if keepOnDisk, let data = diskData(for: url), let image = decode(data, maxPixel: maxPixel) {
            return (image, .disk)
        }
        guard let (data, response) = try? await URLSession.shared.data(for: request ?? URLRequest(url: url)),
              (response as? HTTPURLResponse)?.statusCode ?? 200 < 400,
              let image = decode(data, maxPixel: maxPixel) else { return nil }
        if keepOnDisk {
            Work.later(.utility) { saveDiskData(data, for: url) }
        }
        return (image, .decode)
    }

    private nonisolated static let diskLimit = 64_000_000

    private nonisolated static var diskFolder: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("NowPlayingArtwork", isDirectory: true)
    }

    private nonisolated static func diskURL(for url: URL) -> URL {
        let digest = SHA256.hash(data: Data(url.absoluteString.utf8))
        return diskFolder.appendingPathComponent(digest.map { String(format: "%02x", $0) }.joined())
    }

    nonisolated static func diskData(for url: URL) -> Data? {
        try? Data(contentsOf: diskURL(for: url))
    }

    nonisolated static func saveDiskData(_ data: Data, for url: URL) {
        try? FileManager.default.createDirectory(at: diskFolder, withIntermediateDirectories: true)
        guard (try? data.write(to: diskURL(for: url), options: .atomic)) != nil else { return }
        pruneDisk()
    }

    private nonisolated static func pruneDisk() {
        let fm = FileManager.default
        let keys: [URLResourceKey] = [.contentModificationDateKey, .fileSizeKey]
        guard let files = try? fm.contentsOfDirectory(at: diskFolder, includingPropertiesForKeys: keys,
                                                      options: [.skipsHiddenFiles]) else { return }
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
}
