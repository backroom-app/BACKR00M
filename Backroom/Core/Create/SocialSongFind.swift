import Foundation

enum SocialSongFind {
    enum Source: Equatable {
        case phone
        case kept
        case doubted
        case catalog
    }

    static let searchSize = 5
    static let warmMost = 4

    static func source(_ asked: ImportedSong, onPhone: Bool, kept: (title: String, artist: String)?) -> Source {
        if onPhone { return .phone }
        guard let kept else { return .catalog }
        return ImportMatch.best(asked, among: [kept]) == nil ? .doubted : .kept
    }

    static func pick(_ asked: ImportedSong, among hits: [(title: String, artist: String)]) -> Int? {
        ImportMatch.best(asked, among: Array(hits.prefix(searchSize)))
    }

    static func warming(_ asked: [ImportedSong], ready: (ImportedSong) -> Bool) -> [ImportedSong] {
        var seen = Set<String>()
        var picked: [ImportedSong] = []
        for song in asked where picked.count < warmMost && !ready(song) {
            if seen.insert(CatalogMerge.matchKey(title: song.title, artist: song.artist)).inserted {
                picked.append(song)
            }
        }
        return picked
    }
}
