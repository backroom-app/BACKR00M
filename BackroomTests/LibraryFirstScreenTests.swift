import XCTest
@testable import Backroom

final class LibraryFirstScreenTests: XCTestCase {
    private let oldHome = "/var/mobile/Containers/Data/Application/OLD"
    private let newHome = "/var/mobile/Containers/Data/Application/NEW"

    private func artwork(_ n: Int) -> URL? {
        switch n % 3 {
        case 0: return nil
        case 1: return URL(fileURLWithPath: "\(oldHome)/Documents/Artwork/\(n).jpg", isDirectory: false)
        default: return URL(string: "https://example.com/art/\(n).jpg")
        }
    }

    private func added(_ n: Int, _ track: Int) -> Date? {
        guard n % 5 != 0 else { return nil }
        let minutes = Double((n * 7919) % 1000)
        return Date(timeIntervalSinceReferenceDate: minutes * 60 + Double(track))
    }

    private func song(_ n: Int, _ track: Int, of count: Int) -> MediaItem {
        let artist = "Artist \(n % 7)"
        let albumTitle = "Album " + String(format: "%03d", (n * 37) % count)
        let stream = URL(string: "https://example.com/s/\(n)/\(track)")!
        let source = TrackSource.catalogTrack(provider: "test", trackID: "t\(n)-\(track)", streamURL: stream)
        return MediaItem(
            id: "first-screen-\(n)-\(track)",
            title: "Song \(track)",
            artistName: artist,
            albumTitle: albumTitle,
            albumArtistName: artist,
            duration: 180,
            artworkURL: artwork(n),
            source: source,
            discNumber: 1,
            trackNumber: track,
            dateAdded: added(n, track)
        )
    }

    private func library(albums count: Int) -> [MediaItem] {
        var items: [MediaItem] = []
        for n in 0..<count {
            for track in 1...3 { items.append(song(n, track, of: count)) }
        }
        return items
    }

    private func scratchFile() -> SavedFile<LibraryFirstScreen> {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        return SavedFile(url: folder.appendingPathComponent("Library First Screen.json"),
                         backupURL: folder.appendingPathComponent("backup/Library First Screen.json"),
                         format: .json)
    }

    func testSnapshotRoundTripsThroughSavedFile() throws {
        let albums = MediaLibrary.group(intoAlbums: library(albums: 40))
        let file = scratchFile()
        let saved = LibraryFirstScreen(albums: albums, home: oldHome)
        file.save(saved)
        file.flush()
        let reread = SavedFile<LibraryFirstScreen>(url: file.url, backupURL: file.backupURL, format: .json).value
        XCTAssertEqual(reread, saved)
    }

    func testSnapshotGivesTheSameGridAsTheFullLoad() throws {
        for count in [1, 12, 250] {
            let full = MediaLibrary.group(intoAlbums: library(albums: count))
            let fullRecent = MediaLibrary.recentIndices(full).map { full[$0] }
            let data = try JSONEncoder().encode(LibraryFirstScreen(albums: full, home: oldHome))
            let shelf = try XCTUnwrap(try JSONDecoder().decode(LibraryFirstScreen.self, from: data).shelf(home: newHome))

            XCTAssertEqual(shelf.albums.map(\.id), full.map(\.id))
            XCTAssertEqual(shelf.albums.map(\.title), full.map(\.title))
            XCTAssertEqual(shelf.albums.map(\.artistName), full.map(\.artistName))
            XCTAssertEqual(shelf.recent.map(\.id), fullRecent.map(\.id))
            XCTAssertEqual(shelf.albums.map { $0.artworkURL?.absoluteString },
                           full.map { $0.artworkURL?.absoluteString.replacingOccurrences(of: oldHome, with: newHome) })
            for sort in [AlbumSort.recentlyAdded, .title, .artist, .custom] {
                let saved = fullRecent.reversed().map(\.id)
                let keys = { (album: LocalAlbum) in AlbumSortKeys(id: album.id, title: album.title, artist: album.artistName, year: nil) }
                XCTAssertEqual(AlbumOrder.arrange(shelf.recent, sort: sort, saved: saved, keys: keys).map(\.id),
                               AlbumOrder.arrange(fullRecent, sort: sort, saved: saved, keys: keys).map(\.id),
                               "\(count) albums, \(sort)")
            }
        }
    }

    func testOldVersionFallsBack() throws {
        let full = MediaLibrary.group(intoAlbums: library(albums: 5))
        var json = try XCTUnwrap(try JSONSerialization.jsonObject(
            with: JSONEncoder().encode(LibraryFirstScreen(albums: full))) as? [String: Any])
        json["version"] = LibraryFirstScreen.currentVersion + 1
        let stale = try JSONDecoder().decode(LibraryFirstScreen.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(stale.shelf())
        XCTAssertNil(LibraryFirstScreen(albums: []).shelf())
    }

    func testFirstScreenAlbumsKnowTheirYear() throws {
        var songs = library(albums: 6)
        for i in songs.indices { songs[i].year = 1990 + i % 6 }
        let full = MediaLibrary.group(intoAlbums: songs)
        let data = try JSONEncoder().encode(LibraryFirstScreen(albums: full, home: oldHome))
        let shelf = try XCTUnwrap(try JSONDecoder().decode(LibraryFirstScreen.self, from: data).shelf(home: newHome))
        XCTAssertEqual(shelf.albums.map(\.year), full.map(\.year))
        XCTAssertFalse(full.allSatisfy { $0.year == nil })
    }

    func testCoverPathKeepsItsPrivateSpellingAcrossTheSave() {
        let spelled = URL(fileURLWithPath: "/private\(oldHome)/Documents/Artwork/a.jpg", isDirectory: false)
        let key = LibraryFirstScreen.artworkKey(spelled, home: oldHome)
        XCTAssertEqual(LibraryFirstScreen.artworkURL(key, home: newHome)?.path, "/private\(newHome)/Documents/Artwork/a.jpg")
        let short = URL(fileURLWithPath: "\(oldHome)/Documents/Artwork/b.jpg", isDirectory: false)
        XCTAssertEqual(LibraryFirstScreen.artworkURL(LibraryFirstScreen.artworkKey(short, home: oldHome), home: newHome)?.path,
                       "\(newHome)/Documents/Artwork/b.jpg")
        XCTAssertEqual(LibraryFirstScreen.artworkURL("~/Documents/Artwork/c.jpg", home: newHome)?.path,
                       "\(newHome)/Documents/Artwork/c.jpg")
    }
}
