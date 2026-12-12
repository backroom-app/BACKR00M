import ImageIO
import UIKit
import UniformTypeIdentifiers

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
    case made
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
    case disk, decode

    var shown: String {
        switch self {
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

final class ImageStore: Sendable {
    static let shared: ImageStore = {
        let store = ImageStore(costLimit: 160 * 1024 * 1024)
        Task { @MainActor in CacheBook.add(store) { Covers.cacheRow() } }
        return store
    }()

    private struct Group: Hashable {
        let source: ImageSource
        let variant: ImageVariant

        init(source: ImageSource, variant: ImageVariant) {
            self.source = source
            self.variant = variant
        }

        init(_ key: ImageKey) {
            self.init(source: key.source, variant: key.variant)
        }
    }

    private struct Entry {
        let payload: ImagePayload
        var used: UInt64
    }

    private struct Flight {
        let id: UInt64
        let task: Task<ImagePayload?, Never>
    }

    private struct State {
        var entries: [ImageKey: Entry] = [:]
        var sizes: [Group: Set<Int>] = [:]
        var inFlight: [ImageKey: Flight] = [:]
        var totalCost = 0
        var clock: UInt64 = 0
        var hits = 0
        var misses = 0

        mutating func counted(_ payload: ImagePayload?) -> ImagePayload? {
            if payload != nil { hits += 1 }
            return payload
        }

        mutating func touch(_ key: ImageKey) -> ImagePayload? {
            guard var entry = entries[key] else { return nil }
            clock += 1
            entry.used = clock
            entries[key] = entry
            return entry.payload
        }

        mutating func insert(_ payload: ImagePayload, for key: ImageKey, costLimit: Int) {
            drop(key)
            clock += 1
            entries[key] = Entry(payload: payload, used: clock)
            sizes[Group(key), default: []].insert(key.pixels)
            totalCost += payload.cost
            while totalCost > costLimit, entries.count > 1,
                  let oldest = entries.min(by: { $0.value.used < $1.value.used })?.key {
                drop(oldest)
            }
        }

        mutating func drop(_ key: ImageKey) {
            guard let entry = entries.removeValue(forKey: key) else { return }
            totalCost -= entry.payload.cost
            let group = Group(key)
            sizes[group]?.remove(key.pixels)
            if sizes[group]?.isEmpty == true { sizes[group] = nil }
        }
    }

    private let costLimit: Int
    private let state = Locked(State())

    init(costLimit: Int) {
        self.costLimit = costLimit
        NotificationCenter.default.addObserver(forName: UIApplication.didReceiveMemoryWarningNotification,
                                               object: nil, queue: nil) { [weak self] _ in
            self?.removeAll()
        }
    }

    func cached(_ key: ImageKey) -> ImagePayload? {
        state.withLock { s in
            let hit = s.touch(key)
            return s.counted(hit)
        }
    }

    var row: CacheRow {
        state.withLock { CacheRow(name: "Images", entries: $0.entries.count, hits: $0.hits, misses: $0.misses) }
    }

    func image(_ key: ImageKey) -> UIImage? {
        cached(key)?.image
    }

    func largest(_ source: ImageSource, _ variant: ImageVariant) -> (pixels: Int, payload: ImagePayload)? {
        state.withLock { s in
            guard let pixels = s.sizes[Group(source: source, variant: variant)]?.max() else { return nil }
            let hit = s.touch(ImageKey(source: source, pixels: pixels, variant: variant))
            guard let payload = s.counted(hit) else { return nil }
            return (pixels, payload)
        }
    }

    func reusable(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> ImagePayload? {
        state.withLock { s in
            guard let sizes = s.sizes[Group(source: source, variant: variant)],
                  let size = ArtworkLimits.reusableSize(sizes, for: pixels) else { return nil }
            return s.counted(s.touch(ImageKey(source: source, pixels: size, variant: variant)))
        }
    }

    func largestPixels(_ source: ImageSource, _ variant: ImageVariant) -> Int? {
        state.withLock { $0.sizes[Group(source: source, variant: variant)]?.max() }
    }

    func isLoading(_ key: ImageKey) -> Bool {
        state.withLock { $0.inFlight[key] != nil }
    }

    func running(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> Task<ImagePayload?, Never>? {
        state.withLock {
            $0.inFlight.filter { $0.key.source == source && $0.key.variant == variant && ArtworkLimits.isReusable($0.key.pixels, for: pixels) }
                .min { $0.key.pixels < $1.key.pixels }?.value.task
        }
    }

    func runningAny(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> Task<ImagePayload?, Never>? {
        state.withLock {
            $0.inFlight.first { $0.key.source == source && $0.key.variant == variant && $0.key.pixels >= pixels }?.value.task
        }
    }

    func put(_ payload: ImagePayload, for key: ImageKey) {
        let costLimit = costLimit
        state.withLock { $0.insert(payload, for: key, costLimit: costLimit) }
    }

    func remove(_ source: ImageSource) {
        state.withLock { s in
            for key in s.entries.keys where key.source == source { s.drop(key) }
            for key in s.inFlight.keys where key.source == source { s.inFlight[key] = nil }
        }
    }

    private func removeAll() {
        state.withLock { s in
            s.entries.removeAll()
            s.sizes.removeAll()
            s.totalCost = 0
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
        state.withLock { s in
            if let existing = s.inFlight[key] { return existing.task }
            let found = s.touch(key)
            if let hit = s.counted(found) { return Task { hit } }
            s.misses += 1
            s.clock += 1
            let id = s.clock
            let task = Task.detached(priority: priority) { [self] () -> ImagePayload? in
                let started = CFAbsoluteTimeGetCurrent()
                let token = Activity.begin(.artwork, key.variant.rawValue, key.source.subject)
                let result = await work()
                Activity.end(token, detail: result?.origin.shown ?? "Not found")
                finish(key, id, result?.payload)
                if let result { Self.note(key, result.origin, since: started) }
                return result?.payload
            }
            s.inFlight[key] = Flight(id: id, task: task)
            return task
        }
    }

    private func finish(_ key: ImageKey, _ id: UInt64, _ payload: ImagePayload?) {
        let costLimit = costLimit
        state.withLock { s in
            guard s.inFlight[key]?.id == id else { return }
            s.inFlight[key] = nil
            if let payload { s.insert(payload, for: key, costLimit: costLimit) }
        }
    }

    private static func note(_ key: ImageKey, _ origin: ImageOrigin, since started: CFAbsoluteTime) {
        #if DEBUG
        let ms = Int(((CFAbsoluteTimeGetCurrent() - started) * 1000).rounded())
        TouchLog.log("image \(key.variant.rawValue) \(key.source.label)@\(key.pixels) from \(origin.rawValue) \(ms)ms")
        #endif
    }
}

extension ImageStore {
    static func decode(_ data: Data, maxPixel: Int) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil), isWithinCeiling(source) else { return nil }
        return thumbnail(source, maxPixel: maxPixel)
    }

    static func colors(of data: Data, side: Int) -> [UInt8]? {
        decode(data, maxPixel: side)?.cgImage.flatMap { colors(of: $0, side: side) }
    }

    static func colors(ofFile path: String, side: Int, decodedAt pixels: Int) -> [UInt8]? {
        decodeFile(atPath: path, maxPixel: pixels)?.cgImage.flatMap { colors(of: $0, side: side) }
    }

    private static func colors(of image: CGImage, side: Int) -> [UInt8]? {
        var bytes = [UInt8](repeating: 0, count: side * side * 4)
        let drawn = bytes.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(data: raw.baseAddress, width: side, height: side, bitsPerComponent: 8,
                                          bytesPerRow: side * 4, space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        return drawn ? bytes : nil
    }

    static func decodeFile(atPath path: String, maxPixel: Int) -> UIImage? {
        guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
              isWithinCeiling(source) else { return nil }
        return thumbnail(source, maxPixel: maxPixel)
    }

    static func decodeLockScreen(_ data: Data) -> UIImage? {
        CGImageSourceCreateWithData(data as CFData, nil).flatMap(lockScreenThumbnail)
    }

    static func decodeLockScreenFile(atPath path: String) -> UIImage? {
        CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil).flatMap(lockScreenThumbnail)
    }

    private static func lockScreenThumbnail(_ source: CGImageSource) -> UIImage? {
        let size = pixelSize(source)
        guard ArtworkLimits.canDecode(width: size?.width, height: size?.height) else { return nil }
        return thumbnail(source, maxPixel: ArtworkLimits.lockScreenSide(width: size?.width, height: size?.height))
    }

    static func canDecode(_ data: Data) -> Bool {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return false }
        return isWithinCeiling(source)
    }

    static func savableCover(_ data: Data?) -> Data? {
        guard let data, data.count <= ArtworkLimits.stillBytes, canDecode(data) else { return nil }
        return data
    }

    static func pickedCover(_ data: Data?) -> Data? {
        guard let data, canDecode(data), let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let size = pixelSize(source)
        if ArtworkLimits.keepsPickedCover(width: size?.width, height: size?.height, bytes: data.count) { return data }
        return thumbnail(source, maxPixel: ArtworkLimits.pickedCoverSide)?.jpegData(compressionQuality: 0.9)
    }

    @MainActor
    static func pastedCover() -> (@Sendable () async -> Data?)? {
        let board = UIPasteboard.general
        if let data = board.types.lazy.filter({ UTType($0)?.conforms(to: .image) == true })
            .compactMap({ board.data(forPasteboardType: $0) }).first(where: ImageStore.canDecode) {
            return { data }
        }
        guard let image = board.image,
              ArtworkLimits.canDecode(width: Int((image.size.width * image.scale).rounded(.up)),
                                      height: Int((image.size.height * image.scale).rounded(.up))) else { return nil }
        return { ImageStore.pastedPicture(image) }
    }

    static func pastedPicture(_ image: UIImage) -> Data? {
        let width = Int((image.size.width * image.scale).rounded(.up))
        let height = Int((image.size.height * image.scale).rounded(.up))
        guard let side = ArtworkLimits.pickedCoverSize(width: width, height: height) else { return nil }
        let size = CGSize(width: side.width, height: side.height)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.9) { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }

    static func pixelSize(atPath path: String) -> (width: Int, height: Int)? {
        guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil) else { return nil }
        return pixelSize(source)
    }

    private static func pixelSize(_ source: CGImageSource) -> (width: Int, height: Int)? {
        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? Int,
              let height = properties[kCGImagePropertyPixelHeight] as? Int else { return nil }
        return (width, height)
    }

    private static func isWithinCeiling(_ source: CGImageSource) -> Bool {
        let size = pixelSize(source)
        return ArtworkLimits.canDecode(width: size?.width, height: size?.height)
    }

    private static func thumbnail(_ source: CGImageSource, maxPixel: Int) -> UIImage? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel,
        ]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return UIImage(cgImage: cg)
    }

    static func fetchRemote(_ url: URL,
                                        request: URLRequest? = nil,
                                        maxPixel: Int,
                                        keepOnDisk: Bool) async -> (image: UIImage, origin: ImageOrigin)? {
        if keepOnDisk, let data = diskData(for: url), let image = decode(data, maxPixel: maxPixel) {
            return (image, .disk)
        }
        guard let data = await ArtworkDownload.data(for: request ?? URLRequest(url: url), limit: ArtworkLimits.stillBytes),
              let image = decode(data, maxPixel: maxPixel) else { return nil }
        if keepOnDisk {
            Work.later(.utility) { saveDiskData(data, for: url) }
        }
        return (image, .decode)
    }

    private static let diskLimit = 64_000_000

    private static var diskFolder: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("NowPlayingArtwork", isDirectory: true)
    }

    private static func diskURL(for url: URL) -> URL {
        diskFolder.appendingPathComponent(Hashing.sha256Hex(url.absoluteString))
    }

    private static func diskData(for url: URL) -> Data? {
        try? Data(contentsOf: diskURL(for: url))
    }

    private static func saveDiskData(_ data: Data, for url: URL) {
        try? FileManager.default.createDirectory(at: diskFolder, withIntermediateDirectories: true)
        guard (try? data.write(to: diskURL(for: url), options: .atomic)) != nil else { return }
        pruneDisk()
    }

    private static func pruneDisk() {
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
