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

    static func trim(_ folder: URL, limit: Int, keeping: (URL) -> Bool = { _ in false }) {
        let keys: [URLResourceKey] = [.contentModificationDateKey, .fileSizeKey]
        guard let files = try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: keys) else { return }
        let entries = files.map { file in
            let values = try? file.resourceValues(forKeys: Set(keys))
            return Entry(url: file, size: values?.fileSize ?? 0, date: values?.contentModificationDate ?? .distantPast)
        }
        for url in evictions(entries, limit: limit, keeping: keeping) {
            try? FileManager.default.removeItem(at: url)
        }
    }
}
