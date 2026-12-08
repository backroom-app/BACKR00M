import XCTest
@testable import Backroom

@MainActor
final class DownloadCancelTests: XCTestCase {
    private func localSong() throws -> MediaItem {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).m4a")
        try Data("audio".utf8).write(to: url)
        return MediaItem(id: "local.\(url.path)", title: "Here", artistName: "A", albumTitle: "Al",
                         albumArtistName: nil, duration: 1, artworkURL: nil, source: .localFile(fileURL: url))
    }

    private func streamedSong() -> MediaItem {
        let id = UUID().uuidString
        return MediaItem(id: "catalog.\(id)", title: "There", artistName: "A", albumTitle: "Al", albumArtistName: nil,
                         duration: 1, artworkURL: nil,
                         source: .catalogTrack(provider: "apple", trackID: id, streamURL: URL(string: "https://example.com/\(id).m4a")!))
    }

    func testARemovedDownloadForgetsItsFinishedJob() async throws {
        let song = try localSong()
        _ = await OfflineDownloadManager.shared.download(song)
        XCTAssertEqual(OfflineDownloadManager.shared.state(for: song.id)?.isCompleted, true)
        OfflineDownloadManager.forgetDownload(remoteID: song.id)
        XCTAssertNil(OfflineDownloadManager.shared.state(for: song.id))
    }

    func testCancellingAnAlbumStopsOnlyWhatIsNotDownloadedYet() throws {
        let done = try localSong()
        let waiting = streamedSong()
        AlbumDownloads.cancel([done, waiting])
        XCTAssertTrue(OfflineDownloadManager.isRemovedFromLibrary(waiting.id))
        XCTAssertFalse(OfflineDownloadManager.isRemovedFromLibrary(done.id))
        OfflineDownloadManager.uncancel(ids: [waiting.id])
    }
}
