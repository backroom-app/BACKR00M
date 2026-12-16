import Foundation
import Testing
@testable import BackroomCore

struct MusicFolderChangeTests {
    private let root = URL(fileURLWithPath: "/docs", isDirectory: true)
    private let audio: Set<String> = ["mp3", "m4a", "flac"]
    private let app = ["Archive", "Favorites", "Artwork", "Lyrics"]

    private func matters(_ path: String) -> Bool {
        MusicFolderChange.matters(URL(fileURLWithPath: path), in: root, audio: audio, appFolders: app)
    }

    @Test func changesThatCount() {
        #expect(matters("/docs/Song.mp3"), "a song dropped in the music folder")
        #expect(matters("/docs/Album/01 Song.FLAC"), "a song inside an album folder, any letter case")
        #expect(matters("/docs/New Album"), "a new album folder")
        #expect(matters("/docs/Greatest Hits Vol.2/"), "an album folder with a dot in its name")
    }

    @Test func changesThatDoNot() {
        #expect(!matters("/docs/Library Database.json"), "the app's own library file")
        #expect(!matters("/docs/settings.json"), "the app's own settings")
        #expect(!matters("/docs/Artwork/cover.mp3"), "anything in the app's own folders")
        #expect(!matters("/docs/.Trash/Song.mp3"), "hidden folders")
        #expect(!matters("/docs/Album/.Song.mp3.download"), "a hidden half-copied file")
        #expect(!matters("/docs/Album/cover.jpg"), "a picture")
        #expect(!matters("/docs"), "the music folder itself")
        #expect(!matters("/other/Song.mp3"), "a file outside the music folder")
    }
}
