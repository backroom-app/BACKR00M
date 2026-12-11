import Foundation

enum FolderTrim {
    struct Entry: Equatable {
        let url: URL
        let size: Int
        let date: Date
    }

    static func evictions(_ entries: [Entry], limit: Int, keeping: (URL) -> Bool = { _ in false }) -> [URL] {
        var total = entries.reduce(0) { $0 + $1.size }
        guard total > limit else { return [] }
        var gone: [URL] = []
        for entry in entries.sorted(by: { $0.date < $1.date }) where total > limit && !keeping(entry.url) {
            gone.append(entry.url)
            total -= entry.size
        }
        return gone
    }

    static func room(for size: Int, in entries: [Entry], limit: Int, keeping: (URL) -> Bool = { _ in false }) -> [URL]? {
        guard size >= 0, size <= limit else { return nil }
        let gone = evictions(entries, limit: limit - size, keeping: keeping)
        let left = entries.reduce(0) { gone.contains($1.url) ? $0 : $0 + $1.size }
        return left <= limit - size ? gone : nil
    }

    static func trim(_ folder: URL, limit: Int, keeping: (URL) -> Bool = { _ in false }) {
        for url in evictions(entries(in: folder), limit: limit, keeping: keeping) {
            try? FileManager.default.removeItem(at: url)
        }
    }

    static func makeRoom(for size: Int, in folder: URL, limit: Int, keeping: (URL) -> Bool = { _ in false }) -> Bool {
        guard let gone = room(for: size, in: entries(in: folder), limit: limit, keeping: keeping) else { return false }
        for url in gone {
            try? FileManager.default.removeItem(at: url)
        }
        return true
    }

    private static func entries(in folder: URL) -> [Entry] {
        let keys: [URLResourceKey] = [.contentModificationDateKey, .fileSizeKey]
        guard let files = try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: keys) else { return [] }
        return files.map { file in
            let values = try? file.resourceValues(forKeys: Set(keys))
            return Entry(url: file, size: values?.fileSize ?? 0, date: values?.contentModificationDate ?? .distantPast)
        }
    }
}
