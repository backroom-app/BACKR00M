import Foundation
#if canImport(TrackerKit)
import TrackerKit
#endif

enum TrackerArtistMatch {
    static func pick(_ name: String, in artists: [Artist]) -> Artist? {
        let wanted = key(name)
        guard !wanted.isEmpty else { return nil }
        let same = artists.filter { key($0.baseName) == wanted }
        return same.first { $0.name == $0.baseName && $0.isBest }
            ?? same.first { $0.name == $0.baseName }
            ?? same.first
    }

    private static func key(_ raw: String) -> String {
        CatalogMerge.folded(raw).lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
