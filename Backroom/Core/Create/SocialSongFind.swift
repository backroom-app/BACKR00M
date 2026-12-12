import Foundation

enum SocialSongFind {
    enum Source: Equatable {
        case phone
        case kept
        case doubted
        case catalog
    }

    @MainActor
    protocol Shelf {
        func cached(_ key: String) -> StoreLookup<MediaItem>
        func restore(_ key: String) async -> MediaItem?
        func put(_ value: MediaItem, for key: String)
        func invalidate(_ key: String)
    }

    static let searchSize = 5
    static let warmMost = 4

    static func key(_ song: ImportedSong) -> String {
        CatalogMerge.matchKey(title: song.title, artist: song.artist)
    }

    static func query(_ song: ImportedSong) -> String {
        "\(song.artist) \(song.title)"
    }

    static func onPhone(_ song: ImportedSong, among songs: [MediaItem]) -> MediaItem? {
        let key = key(song)
        return songs.first { CatalogMerge.matchKey(title: $0.title, artist: $0.artistName) == key }
    }

    @MainActor
    static func ready(_ asked: ImportedSong, phone: [MediaItem], shelf: some Shelf) -> MediaItem? {
        ready(asked, onPhone: onPhone(asked, among: phone), kept: shelf.cached(key(asked)).value)
    }

    @MainActor
    static func item(_ asked: ImportedSong, phone: [MediaItem], shelf: some Shelf, search: (String, Int) async throws -> [MediaItem]) async -> MediaItem? {
        let key = key(asked)
        let onPhone = onPhone(asked, among: phone)
        var kept = shelf.cached(key).value
        if onPhone == nil, kept == nil { kept = await shelf.restore(key) }
        return await item(asked, onPhone: onPhone, kept: kept, drop: { shelf.invalidate(key) }) {
            guard let hits = try? await search(query(asked), searchSize), let found = chosen(asked, among: hits) else { return nil }
            shelf.put(found, for: key)
            return found
        }
    }

    static func source(_ asked: ImportedSong, onPhone: Bool, kept: (title: String, artist: String)?) -> Source {
        if onPhone { return .phone }
        guard let kept else { return .catalog }
        return ImportMatch.best(asked, among: [kept]) == nil ? .doubted : .kept
    }

    static func pick(_ asked: ImportedSong, among hits: [(title: String, artist: String)]) -> Int? {
        ImportMatch.best(asked, among: Array(hits.prefix(searchSize)))
    }

    static func chosen(_ asked: ImportedSong, among hits: [MediaItem]) -> MediaItem? {
        pick(asked, among: hits.map(names)).map { hits[$0] }
    }

    static func ready(_ asked: ImportedSong, onPhone: MediaItem?, kept: MediaItem?) -> MediaItem? {
        switch source(asked, onPhone: onPhone != nil, kept: kept.map(names)) {
        case .phone: onPhone
        case .kept: kept
        case .doubted, .catalog: nil
        }
    }

    @MainActor
    static func item(_ asked: ImportedSong, onPhone: MediaItem?, kept: MediaItem?, drop: () -> Void, search: () async -> MediaItem?) async -> MediaItem? {
        switch source(asked, onPhone: onPhone != nil, kept: kept.map(names)) {
        case .phone: return onPhone
        case .kept: return kept
        case .doubted:
            drop()
            return await search()
        case .catalog:
            return await search()
        }
    }

    private static func names(_ item: MediaItem) -> (title: String, artist: String) {
        (item.title, item.artistName)
    }

    static func warming(_ asked: [ImportedSong], ready: (ImportedSong) -> Bool) -> [ImportedSong] {
        var seen = Set<String>()
        var picked: [ImportedSong] = []
        for song in asked where picked.count < warmMost && !ready(song) {
            if seen.insert(key(song)).inserted {
                picked.append(song)
            }
        }
        return picked
    }
}
