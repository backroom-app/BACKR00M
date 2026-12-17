import Foundation

@MainActor
enum SearchGenres {
    struct Card: Hashable, Sendable {
        let name: String
        let count: Int
    }

    private static let memo = VersionedMemo<[Card]>()

    static func peek(version: Int) -> [Card] {
        memo.peek(version: version) ?? []
    }

    static func load(_ songs: [MediaItem], version: Int) async -> [Card] {
        if let kept = memo.peek(version: version) { return kept }
        let counted = await Work.background(.utility) { counts(in: songs) }
        return memo.value(version: version) { counted }
    }

    nonisolated static func counts(in songs: [MediaItem]) -> [Card] {
        var counts: [String: Int] = [:]
        for song in songs {
            guard let genre = song.genre?.trimmingCharacters(in: .whitespacesAndNewlines), !genre.isEmpty else { continue }
            counts[genre, default: 0] += 1
        }
        return counts.map { Card(name: $0.key, count: $0.value) }
            .sorted { $0.count != $1.count ? $0.count > $1.count : $0.name < $1.name }
            .prefix(12)
            .map { $0 }
    }
}
