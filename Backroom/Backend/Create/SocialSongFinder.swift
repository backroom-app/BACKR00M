import Foundation

@MainActor
enum SocialSongFinder {
    private struct NotFound: Error {}

    private static let found = Store<String, MediaItem>(StorePolicy(
        name: "SocialSongs",
        version: 2,
        memoryLimit: 200,
        isFresh: { _, _ in true }
    ))

    static func ready(_ song: ImportedSong) -> MediaItem? {
        switch source(song) {
        case .phone(let item), .kept(let item): item
        case .doubted, .catalog: nil
        }
    }

    static func item(for song: ImportedSong) async -> MediaItem? {
        let key = key(song)
        switch source(song) {
        case .phone(let item), .kept(let item):
            return item
        case .doubted:
            found.invalidate(key)
        case .catalog:
            break
        }
        return try? await found.value(key) { _ in
            let hits = try await ITunesProvider().search("\(song.artist) \(song.title)", limit: SocialSongFind.searchSize)
            guard let index = SocialSongFind.pick(song, among: hits.map { (title: $0.title, artist: $0.artistName) }) else { throw NotFound() }
            return hits[index]
        }
    }

    static func warm(_ songs: [ImportedSong]) async {
        for song in SocialSongFind.warming(songs, ready: { ready($0) != nil }) {
            guard !Task.isCancelled else { return }
            _ = await item(for: song)
        }
    }

    private enum Source {
        case phone(MediaItem)
        case kept(MediaItem)
        case doubted
        case catalog
    }

    private static func source(_ song: ImportedSong) -> Source {
        let local = onPhone(song)
        let kept = found.cached(key(song)).value
        switch SocialSongFind.source(song, onPhone: local != nil, kept: kept.map { (title: $0.title, artist: $0.artistName) }) {
        case .phone: return local.map(Source.phone) ?? .catalog
        case .kept: return kept.map(Source.kept) ?? .catalog
        case .doubted: return .doubted
        case .catalog: return .catalog
        }
    }

    private static func onPhone(_ song: ImportedSong) -> MediaItem? {
        let key = key(song)
        return LocalSearchIndex.shared.songs.first { CatalogMerge.matchKey(title: $0.title, artist: $0.artistName) == key }
    }

    private static func key(_ song: ImportedSong) -> String {
        CatalogMerge.matchKey(title: song.title, artist: song.artist)
    }
}
