import Foundation

extension Store: SocialSongFind.Shelf where Key == String, Value == MediaItem {}

@MainActor
enum SocialSongFinder {
    private static let found = Store<String, MediaItem>(StorePolicy(
        name: "SocialSongs",
        version: 2,
        memoryLimit: 200,
        isFresh: { _, _ in true }
    ))

    private static var phoneSongs: [MediaItem] {
        let state = LibraryState.shared
        return state.albumIDs.compactMap { state.albums[$0] }.flatMap(\.tracks)
    }

    static func ready(_ song: ImportedSong) -> MediaItem? {
        SocialSongFind.ready(song, phone: phoneSongs, shelf: found)
    }

    static func item(for song: ImportedSong) async -> MediaItem? {
        await SocialSongFind.item(song, phone: phoneSongs, shelf: found, search: ITunesProvider().search)
    }

    static func warm(_ songs: [ImportedSong]) async {
        for song in SocialSongFind.warming(songs, ready: { ready($0) != nil }) {
            guard !Task.isCancelled else { return }
            _ = await item(for: song)
        }
    }
}
