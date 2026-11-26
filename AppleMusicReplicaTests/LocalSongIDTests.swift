import XCTest
@testable import Backroom

final class LocalSongIDTests: XCTestCase {
    private let documents = "/var/mobile/Containers/Data/Application/AAAA-1111/Documents"
    private let scannedPath = "/private/var/mobile/Containers/Data/Application/AAAA-1111/Documents/Album/Song.mp3"

    private func song(at path: String) -> MediaItem {
        MediaItem(id: "local.\(path)", title: "Song", artistName: "Artist", albumTitle: "Album",
                  albumArtistName: nil, duration: 100, artworkURL: nil,
                  source: .localFile(fileURL: URL(fileURLWithPath: path)),
                  discNumber: nil, trackNumber: nil, genre: nil, year: nil,
                  dateAdded: nil, isExplicit: false, isrc: nil)
    }

    func testRebasingASongTheScannerJustSavedKeepsItsID() {
        let scanned = song(at: scannedPath)
        let rebased = DatabaseStore.rebasedToDocuments(scanned, documents: documents)
        XCTAssertEqual(rebased.id, scanned.id)
    }

    func testRebasingTheSameFileSpelledEitherWayGivesOneID() {
        let viaVar = song(at: String(scannedPath.dropFirst("/private".count)))
        let viaPrivate = song(at: scannedPath)
        XCTAssertEqual(DatabaseStore.rebasedToDocuments(viaVar, documents: documents).id,
                       DatabaseStore.rebasedToDocuments(viaPrivate, documents: documents).id)
    }

    func testRebasingFromAnOldContainerLandsOnTheScannersID() {
        let old = song(at: "/private/var/mobile/Containers/Data/Application/OLD-9999/Documents/Album/Song.mp3")
        XCTAssertEqual(DatabaseStore.rebasedToDocuments(old, documents: documents).id, "local.\(scannedPath)")
    }
}
