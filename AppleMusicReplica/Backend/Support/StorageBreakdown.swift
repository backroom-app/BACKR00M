import Foundation

enum StorageCategory: String, CaseIterable, Codable, Sendable {
    case music = "Music files"
    case artwork = "Artwork"
    case lyrics = "Lyrics"
    case caches = "Caches"
    case saved = "Saved data"
    case other = "Other"

    var icon: String {
        switch self {
        case .music: "music.note"
        case .artwork: "photo.on.rectangle"
        case .lyrics: "quote.bubble"
        case .caches: "tray.full"
        case .saved: "doc.text"
        case .other: "ellipsis.circle"
        }
    }
}

struct StorageBreakdown: Codable, Sendable, Equatable {
    struct Row: Sendable, Identifiable {
        var id: StorageCategory { category }
        let category: StorageCategory
        let size: Int64
        let share: Double
    }

    private(set) var sizes: [StorageCategory: Int64] = [:]
    private(set) var total: Int64 = 0
    var free: Int64?

    func size(of category: StorageCategory) -> Int64 {
        sizes[category] ?? 0
    }

    var rows: [Row] {
        StorageCategory.allCases
            .map { Row(category: $0, size: size(of: $0), share: total > 0 ? Double(size(of: $0)) / Double(total) : 0) }
            .sorted { $0.size != $1.size ? $0.size > $1.size : $0.category.rawValue < $1.category.rawValue }
    }

    static func group(_ files: [(path: String, size: Int64)]) -> StorageBreakdown {
        var breakdown = StorageBreakdown()
        for file in files {
            breakdown.sizes[category(of: file.path), default: 0] += file.size
            breakdown.total += file.size
        }
        return breakdown
    }

    private static let lyricExtensions: Set<String> = ["lrc", "ttml"]

    static func category(of path: String) -> StorageCategory {
        let parts = path.split(separator: "/").map(String.init)
        guard let top = parts.first else { return .other }
        let ext = (path as NSString).pathExtension.lowercased()
        let second = parts.count > 2 ? parts[1] : nil
        switch top {
        case "Documents":
            if second == "Artwork" { return .artwork }
            if second == "Lyrics" || lyricExtensions.contains(ext) { return .lyrics }
            if LibraryScanner.supportedExtensions.contains(ext) { return .music }
            if parts.count == 2, ext == "json" { return .saved }
            if parts.contains("backup") { return .saved }
            return .other
        case "Library":
            if second == "Caches" { return .caches }
            if parts.count > 2, parts[1] == "Application Support", parts[2] == "AppData" { return .saved }
            if parts.contains("backup") { return .saved }
            return .other
        default:
            return .other
        }
    }

    static func measure(home: URL = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)) -> StorageBreakdown {
        let keys: [URLResourceKey] = [.isRegularFileKey, .totalFileAllocatedSizeKey, .fileAllocatedSizeKey, .fileSizeKey]
        let base = home.resolvingSymlinksInPath().standardizedFileURL.path
        var files: [(path: String, size: Int64)] = []
        if let walk = FileManager.default.enumerator(at: home, includingPropertiesForKeys: keys) {
            for case let url as URL in walk {
                guard let values = try? url.resourceValues(forKeys: Set(keys)), values.isRegularFile == true else { continue }
                let size = values.totalFileAllocatedSize ?? values.fileAllocatedSize ?? values.fileSize ?? 0
                let full = url.resolvingSymlinksInPath().standardizedFileURL.path
                let path = full.hasPrefix(base) ? String(full.dropFirst(base.count)) : full
                files.append((path, Int64(size)))
            }
        }
        var breakdown = group(files)
        if let values = try? home.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey]) {
            breakdown.free = values.volumeAvailableCapacityForImportantUsage
        }
        return breakdown
    }
}

@MainActor
enum AppStorageSizes {
    private static let key = "app"

    private static let store = Store<String, StorageBreakdown>(StorePolicy(
        name: "AppStorage",
        version: 1,
        memoryLimit: 1,
        isFresh: { _, age in age < 30 },
        shouldSave: { _ in false }
    ))

    static var cached: StorageBreakdown? {
        store.cached(key).value
    }

    static func current(remeasure: Bool = false) async -> StorageBreakdown? {
        if remeasure { store.invalidate(key) }
        return try? await store.value(key, subject: "App storage") { _ in
            await Work.background(.utility) { StorageBreakdown.measure() }
        }
    }
}
