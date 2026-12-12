import Foundation
import Testing
@testable import BackroomCore

struct ArchivePickTests {
    private let documents = "/var/mobile/Containers/Data/Application/A/Documents"

    private func song(_ id: String, _ path: String?) -> MediaItem {
        MediaItem(id: id, title: "Song", artistName: "Artist", albumTitle: "Album", albumArtistName: nil, duration: nil,
                  artworkURL: nil,
                  source: path.map { .localFile(fileURL: URL(fileURLWithPath: $0)) } ?? .moduleTrack(moduleID: "m", trackID: id))
    }

    private func picked(_ songs: [MediaItem], missing: Set<String> = []) -> [String] {
        let archive = URL(fileURLWithPath: "/private/var/mobile/Containers/Data/Application/B/Documents/Archive")
        return ArchivePick.songs(songs, archive: archive, exists: { !missing.contains($0.lastPathComponent) }).map(\.id)
    }

    @Test func movesEveryPhoneFileOnce() {
        let songs = [song("a", "\(documents)/Queen/01.m4a"), song("b", "/private\(documents)/Queen/01.m4a"),
                     song("c", "\(documents)/Queen/02.m4a")]
        #expect(picked(songs) == ["a", "c"], "the same file under two spellings is moved once")
    }

    @Test func skipsSongsWithNothingToMove() {
        let songs = [song("stream", nil), song("gone", "\(documents)/Queen/03.m4a"), song("kept", "\(documents)/Queen/04.m4a")]
        #expect(picked(songs, missing: ["03.m4a"]) == ["kept"], "a streamed song or a file already gone is not archived")
    }

    @Test func neverArchivesTheArchiveAgain() {
        let songs = [song("old", "\(documents)/Archive/01.m4a"), song("archives", "\(documents)/Archives/01.m4a")]
        #expect(picked(songs) == ["archives"], "a file already in Archive stays where it is; a folder that only starts the same is not Archive")
    }
}
