import XCTest
@testable import Backroom

@MainActor
final class StreamedFavoriteTests: XCTestCase {
    func testStreamedAlbumRowResolvesItsItemForFavoriting() {
        let id = "catalog.streamed-\(UUID().uuidString)"
        let track = MediaItem(
            id: id,
            title: "Streamed Song",
            artistName: "Artist",
            albumTitle: "Album",
            albumArtistName: "Artist",
            duration: 180,
            artworkURL: nil,
            source: .catalogTrack(provider: "apple", trackID: id, streamURL: URL(string: "https://example.com/a.m4a")!),
            trackNumber: 1
        )
        LibraryState(writer: .disk).apply(.remember([track]))
        XCTAssertEqual(FavoritesStore.shared.item(forSourceID: id)?.id, id)
    }
}

final class SourceStateTests: XCTestCase {
    private func track(_ id: String, _ source: TrackSource) -> MediaItem {
        MediaItem(id: id, title: "Song", artistName: "Artist", albumTitle: "Album",
                  albumArtistName: "Artist", duration: 180, artworkURL: nil, source: source)
    }

    private let downloaded: Set<String> = ["/Documents/Artist/Album/downloaded.mp3"]

    func testOwnImportIsLocalOnly() {
        let own = track("local.own", .localFile(fileURL: URL(fileURLWithPath: "/Documents/Artist/Album/own.mp3")))
        XCTAssertEqual(own.sourceState(downloadedPaths: downloaded), .localOnly)
    }

    func testDownloadedCopyIsStreamed() {
        let copy = track("local.copy", .localFile(fileURL: URL(fileURLWithPath: "/Documents/Artist/Album/downloaded.mp3")))
        XCTAssertEqual(copy.sourceState(downloadedPaths: downloaded), .streamed)
    }

    func testStreamRowIsStreamed() {
        let stream = track("catalog.1", .catalogTrack(provider: "apple", trackID: "1",
                                                      streamURL: URL(string: "https://example.com/a.m4a")!))
        XCTAssertEqual(stream.sourceState(downloadedPaths: downloaded), .streamed)
    }

    func testAlbumIsLocalOnlyOnlyWhenEveryTrackIs() {
        let own = track("local.own", .localFile(fileURL: URL(fileURLWithPath: "/Documents/Artist/Album/own.mp3")))
        let copy = track("local.copy", .localFile(fileURL: URL(fileURLWithPath: "/Documents/Artist/Album/downloaded.mp3")))
        let allOwn = LocalAlbum(id: "a", title: "Album", artistName: "Artist", artworkURL: nil, tracks: [own])
        let mixed = LocalAlbum(id: "b", title: "Album", artistName: "Artist", artworkURL: nil, tracks: [own, copy])
        XCTAssertEqual(allOwn.sourceState(downloadedPaths: downloaded), .localOnly)
        XCTAssertEqual(mixed.sourceState(downloadedPaths: downloaded), .streamed)
    }
}
