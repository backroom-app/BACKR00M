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
        SocialSongFind.ready(song, onPhone: onPhone(song), kept: found.cached(key(song)).value)
    }

    static func item(for song: ImportedSong) async -> MediaItem? {
        let key = key(song)
        return await SocialSongFind.item(song, onPhone: onPhone(song), kept: found.cached(key).value, drop: { found.invalidate(key) }) {
            try? await found.value(key) { _ in
                let hits = try await ITunesProvider().search("\(song.artist) \(song.title)", limit: SocialSongFind.searchSize)
                guard let item = SocialSongFind.chosen(song, among: hits) else { throw NotFound() }
                return item
            }
        }
    }

    static func warm(_ songs: [ImportedSong]) async {
        for song in SocialSongFind.warming(songs, ready: { ready($0) != nil }) {
            guard !Task.isCancelled else { return }
            _ = await item(for: song)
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
