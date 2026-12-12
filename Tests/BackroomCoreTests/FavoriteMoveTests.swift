import Foundation
import Testing
@testable import BackroomCore

struct FavoriteMoveTests {
    private func star(_ favorites: FavoriteMove.Favorites, _ id: String) -> FavoriteMove.Favorites {
        var next = favorites
        let key = SongKey.stable(id)
        next.order.removeAll { SongKey.stable($0) == key }
        if next.keys.remove(key) == nil {
            next.keys.insert(key)
            next.order.insert(id, at: 0)
        }
        return next
    }

    private func isFavorite(_ favorites: FavoriteMove.Favorites, _ id: String) -> Bool {
        favorites.keys.contains(SongKey.stable(id))
    }

    @Test func downloadedFavoriteFollowsTheFile() {
        let local = "local./private/var/mobile/Containers/Data/Application/A/Documents/Queen/Opera/01 Song.m4a"
        var favorites = star(.init(keys: [], order: []), "module.yt:1")
        favorites = FavoriteMove.downloaded(favorites, streamIDs: ["module.yt:1"], as: local)
        #expect(isFavorite(favorites, local), "the downloaded row of a starred streamed song shows a filled star")
        #expect(!isFavorite(favorites, "module.yt:1"), "the stream id is no longer a favorite of its own")
        let starredAgain = star(favorites, local)
        #expect(starredAgain.keys.isEmpty, "a tap on the downloaded row's star unstars it, never adds a second favorite: \(starredAgain.keys)")
        #expect(favorites.keys.count == 1 && favorites.order == [local], "one favorite, listed once: \(favorites.order)")
    }

    @Test func placeKept() {
        let local = "local./private/var/mobile/Documents/B/b.mp3"
        let before = FavoriteMove.Favorites(keys: ["catalog.9", "module.yt:1", "local.Documents/A/a.mp3"],
                                            order: ["catalog.9", "module.yt:1", "local./x/Documents/A/a.mp3"])
        let after = FavoriteMove.downloaded(before, streamIDs: ["module.yt:1"], as: local)
        #expect(after.order == ["catalog.9", local, "local./x/Documents/A/a.mp3"], "the favorite keeps its place in the order: \(after.order)")
        #expect(after.keys == ["catalog.9", SongKey.stable(local), "local.Documents/A/a.mp3"], "only the downloaded song's key changes: \(after.keys)")
    }

    @Test func doubledFavoriteBecomesOne() {
        let local = "local./private/var/mobile/Documents/B/b.mp3"
        let before = FavoriteMove.Favorites(keys: ["catalog.7", "catalog.9", SongKey.stable(local)],
                                            order: [local, "catalog.9", "catalog.7"])
        let after = FavoriteMove.downloaded(before, streamIDs: ["catalog.7", "track.7"], as: local)
        #expect(after.keys == ["catalog.9", SongKey.stable(local)], "a song starred as stream and as file is one favorite: \(after.keys)")
        #expect(after.order == [local, "catalog.9"], "it keeps the first of its places: \(after.order)")
        let trackOnly = FavoriteMove.Favorites(keys: ["track.7"], order: ["track.7"])
        #expect(FavoriteMove.downloaded(trackOnly, streamIDs: ["catalog.7", "track.7"], as: local).order == [local],
                "a favorite under the catalog track id moves too")
    }

    @Test func notAFavorite() {
        let before = FavoriteMove.Favorites(keys: ["catalog.9"], order: ["catalog.9"])
        #expect(FavoriteMove.downloaded(before, streamIDs: ["module.yt:1"], as: "local./a/b.mp3") == before,
                "a download of a song that is not a favorite changes no favorite")
        let unordered = FavoriteMove.Favorites(keys: ["module.yt:1"], order: [])
        let moved = FavoriteMove.downloaded(unordered, streamIDs: ["module.yt:1"], as: "local./a/b.mp3")
        #expect(moved.keys == ["local./a/b.mp3"] && moved.order.isEmpty, "a favorite with no place in the order moves without gaining one: \(moved)")
    }

    @Test func copy() {
        let stream = MediaItem(id: "module.yt:1", title: "Song", artistName: "Queen", albumTitle: "Opera",
                               source: .moduleTrack(moduleID: "yt", trackID: "1"))
        let file = URL(fileURLWithPath: "/var/mobile/Documents/Queen/Opera/01 Song.m4a")
        let copy = FavoriteMove.copy(of: stream, at: file)
        #expect(copy.id == SongKey.localID(path: file.path) && copy.source == .localFile(fileURL: file),
                "the downloaded copy is the library file's row: \(copy.id)")
        #expect(copy.title == "Song" && copy.artistName == "Queen" && copy.albumTitle == "Opera", "it keeps the song's details")
    }
}
