import XCTest
@testable import Backroom

final class LibraryFirstScreenTests: XCTestCase {
    private let oldHome = "/var/mobile/Containers/Data/Application/OLD"
    private let newHome = "/var/mobile/Containers/Data/Application/NEW"

    private func library(albums count: Int) -> [MediaItem] {
        (0..<count).flatMap { n -> [MediaItem] in
            (1...3).map { track in
                MediaItem(
                    id: "first-screen-\(n)-\(track)",
                    title: "Song \(track)",
                    artistName: "Artist \(n % 7)",
                    albumTitle: "Album \(String(format: "%03d", (n * 37) % count))",
                    albumArtistName: "Artist \(n % 7)",
                    duration: 180,
                    artworkURL: n % 3 == 0 ? nil
                        : n % 3 == 1 ? URL(fileURLWithPath: "\(oldHome)/Documents/Artwork/\(n).jpg", isDirectory: false)
                        : URL(string: "https://example.com/art/\(n).jpg"),
                    source: .catalogTrack(provider: "test", trackID: "t\(n)-\(track)", streamURL: URL(string: "https://example.com/s/\(n)/\(track)")!),
                    discNumber: 1,
                    trackNumber: track,
                    dateAdded: n % 5 == 0 ? nil : Date(timeIntervalSinceReferenceDate: Double((n * 7919) % 1000) * 60 + Double(track))
                )
            }
        }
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
                XCTAssertEqual(AlbumOrder.arrange(shelf.recent, sort: sort, saved: saved).map(\.id),
                               AlbumOrder.arrange(fullRecent, sort: sort, saved: saved).map(\.id),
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
}
