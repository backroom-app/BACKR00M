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
    static let shared = ImageStore(costLimit: 160 * 1024 * 1024)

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

    private struct Flight {
        let ticket: NewestByKey<ImageKey>.Ticket
        let task: Task<ImagePayload?, Never>
    }

    private struct Flights {
        var running: [ImageKey: Flight] = [:]
        var asks = NewestByKey<ImageKey>()

        mutating func end(_ key: ImageKey) {
            running[key] = nil
            asks.forget(key)
        }
    }

    private enum Begun {
        case held(ImagePayload)
        case running(Task<ImagePayload?, Never>)
    }

    private let shelf: Shelf<ImageKey, ImagePayload>
    private let sizes: Locked<[Group: Set<Int>]>
    private let flights = Locked(Flights())

    init(costLimit: Int) {
        let sizes = Locked([Group: Set<Int>]())
        self.sizes = sizes
        shelf = Shelf("Images", limit: .max, costLimit: costLimit, dropped: { key in
            sizes.withLock { ImageStore.unlist(key.pixels, from: Group(key), in: &$0) }
        })
        NotificationCenter.default.addObserver(forName: UIApplication.didReceiveMemoryWarningNotification,
                                               object: nil, queue: nil) { [weak self] _ in
            self?.shelf.removeAll()
        }
    }

    func cached(_ key: ImageKey) -> ImagePayload? {
        shelf.value(key)
    }

    func image(_ key: ImageKey) -> UIImage? {
        cached(key)?.image
    }

    func largest(_ source: ImageSource, _ variant: ImageVariant) -> (pixels: Int, payload: ImagePayload)? {
        let group = Group(source: source, variant: variant)
        guard let listed = sizes.withLock({ $0[group] }) else { return nil }
        var found: ImagePayload?
        let pick = SizePick.largest(listed) { pixels in
            found = shelf.value(ImageKey(source: source, pixels: pixels, variant: variant))
            return found != nil
        }
        unlist(pick.gone, from: group)
        guard let pixels = pick.size, let found else { return nil }
        return (pixels, found)
    }

    func reusable(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> ImagePayload? {
        let group = Group(source: source, variant: variant)
        guard let listed = sizes.withLock({ $0[group] }) else { return nil }
        var found: ImagePayload?
        let pick = SizePick.first(listed, next: { ArtworkLimits.reusableSize($0, for: pixels) }) { size in
            found = shelf.value(ImageKey(source: source, pixels: size, variant: variant))
            return found != nil
        }
        unlist(pick.gone, from: group)
        return pick.size == nil ? nil : found
    }

    func largestPixels(_ source: ImageSource, _ variant: ImageVariant) -> Int? {
        let group = Group(source: source, variant: variant)
        guard let listed = sizes.withLock({ $0[group] }) else { return nil }
        let pick = SizePick.largest(listed) { shelf.peek(ImageKey(source: source, pixels: $0, variant: variant)) != nil }
        unlist(pick.gone, from: group)
        return pick.size
    }

    func isLoading(_ key: ImageKey) -> Bool {
        flights.withLock { $0.running[key] != nil }
    }

    func running(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> Task<ImagePayload?, Never>? {
        flights.withLock {
            $0.running.filter { $0.key.source == source && $0.key.variant == variant && ArtworkLimits.isReusable($0.key.pixels, for: pixels) }
                .min { $0.key.pixels < $1.key.pixels }?.value.task
        }
    }

    func runningAny(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> Task<ImagePayload?, Never>? {
        flights.withLock {
            $0.running.first { $0.key.source == source && $0.key.variant == variant && $0.key.pixels >= pixels }?.value.task
        }
    }

    func put(_ payload: ImagePayload, for key: ImageKey) {
        keep(payload, for: key)
    }

    func remove(_ source: ImageSource) {
        flights.withLock { flights in
            for key in flights.running.keys where key.source == source { flights.end(key) }
            shelf.removeAll { key, _ in key.source == source }
        }
    }

    func load(_ key: ImageKey,
              priority: TaskPriority = .userInitiated,
              _ work: @escaping @Sendable () async -> ImageResult?) async -> ImagePayload? {
        switch begin(key, priority: priority, work) {
        case .held(let hit): return hit
        case .running(let task): return await task.value
        }
    }

    @discardableResult
    func start(_ key: ImageKey,
               priority: TaskPriority = .userInitiated,
               _ work: @escaping @Sendable () async -> ImageResult?) -> Task<ImagePayload?, Never> {
        switch begin(key, priority: priority, work) {
        case .held(let hit): Task { hit }
        case .running(let task): task
        }
    }

    private func begin(_ key: ImageKey,
                       priority: TaskPriority,
                       _ work: @escaping @Sendable () async -> ImageResult?) -> Begun {
        flights.withLock { flights in
            if let existing = flights.running[key] { return .running(existing.task) }
            if let hit = shelf.value(key) { return .held(hit) }
            let ticket = flights.asks.next(key)
            let task = Task.detached(priority: priority) { [self] () -> ImagePayload? in
                let started = CFAbsoluteTimeGetCurrent()
                let token = Activity.begin(.artwork, key.variant.rawValue, key.source.subject)
                let result = await work()
                Activity.end(token, detail: result?.origin.shown ?? "Not found")
                finish(key, ticket, result?.payload)
                if let result { Self.note(key, result.origin, since: started) }
                return result?.payload
            }
            flights.running[key] = Flight(ticket: ticket, task: task)
            return .running(task)
        }
    }

    private func finish(_ key: ImageKey, _ ticket: NewestByKey<ImageKey>.Ticket, _ payload: ImagePayload?) {
        flights.withLock { flights in
            guard flights.asks.holds(ticket) else { return }
            flights.end(key)
            if let payload { keep(payload, for: key) }
        }
    }

    private func keep(_ payload: ImagePayload, for key: ImageKey) {
        shelf.put(payload, for: key, cost: payload.cost)
        sizes.withLock { $0[Group(key), default: []].insert(key.pixels) }
    }

    private func unlist(_ gone: [Int], from group: Group) {
        guard !gone.isEmpty else { return }
        sizes.withLock { sizes in
            for pixels in gone where shelf.peek(ImageKey(source: group.source, pixels: pixels, variant: group.variant)) == nil {
                Self.unlist(pixels, from: group, in: &sizes)
            }
        }
    }

    private static func unlist(_ pixels: Int, from group: Group, in sizes: inout [Group: Set<Int>]) {
        sizes[group]?.remove(pixels)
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
