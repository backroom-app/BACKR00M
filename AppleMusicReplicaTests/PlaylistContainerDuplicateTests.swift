import XCTest
@testable import Backroom

final class PlaylistContainerDuplicateTests: XCTestCase {
    private func song(_ path: String) -> MediaItem {
        MediaItem(id: "local.\(path)", title: "Song", artistName: "A", albumTitle: "Al",
                  albumArtistName: nil, duration: 1, artworkURL: nil,
                  source: .localFile(fileURL: URL(fileURLWithPath: path)))
    }

    func testSongSavedUnderTwoOldInstallsLoadsOnce() {
        let first = song("/var/mobile/Containers/Data/Application/OLD-1/Documents/x.flac")
        let second = song("/var/mobile/Containers/Data/Application/OLD-2/Documents/x.flac")
        let playlist = UserPlaylist(id: UUID(), name: "P", items: [first, second], createdAt: Date(), updatedAt: Date())
        XCTAssertEqual(PlaylistStore.restoredPlaylists([playlist]).first?.items.count, 1)
    }
}
