import Foundation

enum StatsDaily {
    static let maxBars = 90

    private typealias Counts = [String: (name: String, plays: Int, cover: PlayArt.Cover)]

    private static func bump(_ counts: inout Counts, _ name: String, _ item: MediaItem, apart: String = "") {
        let key = name.lowercased() + apart
        var cover = counts[key]?.cover ?? PlayArt.Cover()
        cover.add(item)
        counts[key] = (counts[key]?.name ?? name, (counts[key]?.plays ?? 0) + 1, cover)
    }

    private static func top(_ counts: Counts) -> [StatsRanked] {
        let ranked = counts.values
            .map { StatsRanked(name: $0.name, plays: $0.plays, artworkURL: $0.cover.url) }
            .sorted { $0.plays != $1.plays ? $0.plays > $1.plays : $0.name < $1.name }
        return Array(ranked.prefix(3))
    }

    static func days(entries: [PlayHistoryEntry],
                     window: StatsWindow,
                     now: Date = Date()) -> [StatsDay] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        let first: Date
        if let cutoff = window.cutoff(from: now) {
            first = cal.startOfDay(for: cutoff)
        } else if let oldest = entries.map(\.playedAt).min() {
            first = cal.startOfDay(for: oldest)
        } else {
            return []
        }
        let span = max(1, (cal.dateComponents([.day], from: first, to: today).day ?? 0) + 1)
        let step = (span + maxBars - 1) / maxBars
        let count = (span + step - 1) / step

        var seconds = [Double](repeating: 0, count: count)
        var artists = [Counts](repeating: [:], count: count)
        var albums = [Counts](repeating: [:], count: count)
        var songs = [Counts](repeating: [:], count: count)

        for entry in entries where entry.playedAt >= first {
            let offset = cal.dateComponents([.day], from: first, to: entry.playedAt).day ?? 0
            let index = offset / step
            guard offset >= 0, index < count else { continue }
            seconds[index] += entry.heardSeconds
            let artist = entry.item.libraryArtist
            if !artist.isEmpty { bump(&artists[index], artist, entry.item) }
            if let album = entry.item.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines), !album.isEmpty {
                bump(&albums[index], album, entry.item)
            }
            bump(&songs[index], entry.item.title, entry.item, apart: PlayArt.apart(entry.item))
        }

        return (0..<count).map { index in
            let start = cal.date(byAdding: .day, value: index * step, to: first) ?? first
            let last = cal.date(byAdding: .day, value: step - 1, to: start) ?? start
            return StatsDay(id: index, start: start, end: min(last, today), seconds: seconds[index],
                            artists: top(artists[index]), albums: top(albums[index]), songs: top(songs[index]))
        }
    }
}
