import Foundation

extension CatalogMerge {
    struct Merged: Sendable {
        let rows: [MediaItem]
        let alternates: [String: [MediaItem]]
    }

    static func merge(_ items: [MediaItem]) -> Merged {
        var slots: [String: Int] = [:]
        var groups: [[MediaItem]] = []
        for item in items {
            let key = matchKey(item)
            if let slot = slots[key] {
                groups[slot].append(item)
            } else {
                slots[key] = groups.count
                groups.append([item])
            }
        }
        var rows: [MediaItem] = []
        var alternates: [String: [MediaItem]] = [:]
        for group in groups {
            var seenSources = Set<String>()
            let unique = bestDescribedFirst(group).filter { seenSources.insert($0.sourceIdentity).inserted }
            let primary = unique[0]
            rows.append(primary)
            if unique.count > 1 { alternates[primary.id] = audioOrder(Array(unique.dropFirst())) }
        }
        return Merged(rows: rows, alternates: alternates)
    }

    private static func bestDescribedFirst(_ items: [MediaItem]) -> [MediaItem] {
        items.enumerated()
            .sorted { ($0.element.metadataPriority, $0.offset) < ($1.element.metadataPriority, $1.offset) }
            .map(\.element)
    }

    static func audioOrder(_ items: [MediaItem]) -> [MediaItem] {
        bestDescribedFirst(items).enumerated().sorted { lhs, rhs in
            let left = lhs.element.audioQuality, right = rhs.element.audioQuality
            return left != right ? left > right : lhs.offset < rhs.offset
        }.map(\.element)
    }

    static func matchKey(_ item: MediaItem) -> String {
        matchKey(title: item.title, artist: item.artistName)
    }

    static func matchKey(_ album: OnlineAlbum) -> String {
        matchKey(title: album.title, artist: album.artistName)
    }

    static func album(for song: MediaItem, in albums: [OnlineAlbum]) -> OnlineAlbum? {
        guard let title = song.albumTitle, !title.isEmpty else { return nil }
        let key = matchKey(title: title, artist: song.artistName)
        let matches = albums.filter { matchKey($0) == key }
        return matches.first { $0.title.caseInsensitiveCompare(title) == .orderedSame } ?? matches.first
    }
}
