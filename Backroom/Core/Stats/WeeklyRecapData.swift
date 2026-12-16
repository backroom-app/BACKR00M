import Foundation

struct WeeklyRecapData: Sendable, Equatable {
    struct Album: Sendable, Equatable {
        let title: String
        let artist: String
        let artworkURL: URL?
        let plays: Int
        let seconds: TimeInterval
        var ownArt = false
    }

    struct Track: Sendable, Equatable {
        let item: MediaItem
        let plays: Int
    }

    struct Artist: Sendable, Equatable {
        let name: String
        let plays: Int
    }

    struct Sign: Sendable, Equatable {
        let emoji: String
        let title: String
        let detail: String
    }

    let album: Album
    let tracks: [Track]
    let artists: [Artist]
    let sign: Sign?

    static func of(_ entries: [PlayHistoryEntry], week: DateInterval, calendar: Calendar = .current) -> WeeklyRecapData? {
        let plays = entries.filter { $0.playedAt >= week.start && $0.playedAt < week.end && PlayCount.counts(heard($0)) }
        guard let album = topAlbum(plays) else { return nil }
        return WeeklyRecapData(album: album, tracks: topTracks(plays), artists: topArtists(plays), sign: sign(plays, calendar: calendar))
    }

    static let trackCount = 3
    static let artistCount = 5

    private static func heard(_ entry: PlayHistoryEntry) -> TimeInterval {
        entry.secondsListened ?? entry.item.duration ?? 0
    }

    private static func key(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    private struct Tally {
        var latest: PlayHistoryEntry
        var plays = 0
        var seconds: TimeInterval = 0
    }

    private static func tally(_ plays: [PlayHistoryEntry], by group: (PlayHistoryEntry) -> String?) -> [Tally] {
        var tallies: [String: Tally] = [:]
        for play in plays {
            guard let name = group(play) else { continue }
            var tally = tallies[name] ?? Tally(latest: play)
            tally.plays += 1
            tally.seconds += heard(play)
            if play.playedAt > tally.latest.playedAt { tally.latest = play }
            tallies[name] = tally
        }
        return tallies.sorted {
            if $0.value.plays != $1.value.plays { return $0.value.plays > $1.value.plays }
            if $0.value.seconds != $1.value.seconds { return $0.value.seconds > $1.value.seconds }
            return $0.key < $1.key
        }.map(\.value)
    }

    private static func topAlbum(_ plays: [PlayHistoryEntry]) -> Album? {
        let ranked = tally(plays) { play in
            guard let title = play.item.albumTitle, !title.isEmpty else { return nil }
            return key(title) + "\n" + key(play.item.coverArtist)
        }
        guard let top = ranked.first else { return nil }
        let item = top.latest.item
        var cover = PlayArt.Cover()
        for play in plays.reversed() where play.item.albumTitle == item.albumTitle { cover.add(play.item) }
        return Album(title: item.albumTitle ?? "", artist: item.coverArtist, artworkURL: cover.url ?? item.artworkURL,
                     plays: top.plays, seconds: top.seconds, ownArt: PlayArt.ownsArt(cover.item ?? item))
    }

    private static func topTracks(_ plays: [PlayHistoryEntry]) -> [Track] {
        tally(plays) { key($0.item.title) + "\n" + key($0.item.artistName) + PlayArt.apart($0.item) }
            .prefix(trackCount)
            .map { Track(item: $0.latest.item, plays: $0.plays) }
    }

    private static func topArtists(_ plays: [PlayHistoryEntry]) -> [Artist] {
        tally(plays) { $0.item.artistName.isEmpty ? nil : key($0.item.artistName) }
            .prefix(artistCount)
            .map { Artist(name: $0.latest.item.artistName, plays: $0.plays) }
    }

    private static func sign(_ plays: [PlayHistoryEntry], calendar: Calendar) -> Sign? {
        let total = plays.reduce(0) { $0 + heard($1) }
        guard total > 0 else { return nil }
        func share(_ hours: (Int) -> Bool) -> Int {
            let part = plays.filter { hours(calendar.component(.hour, from: $0.playedAt)) }.reduce(0) { $0 + heard($1) }
            return Int((part / total * 100).rounded())
        }
        let late = share { $0 >= 23 || $0 < 4 }
        if late >= 50 { return Sign(emoji: "🦉", title: "Night Owl", detail: "\(late)% of your listening was after 11 PM") }
        let early = share { $0 >= 5 && $0 < 10 }
        if early >= 40 { return Sign(emoji: "🐦", title: "Early Bird", detail: "\(early)% of your listening was before 10 AM") }
        return nil
    }
}
