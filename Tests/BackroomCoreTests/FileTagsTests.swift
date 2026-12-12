import Foundation
import Testing
@testable import BackroomCore

struct FileTagsTests {
    static func song(_ title: String, album: String?, disc: Int?) -> MediaItem {
        MediaItem(id: "local./tmp/a.mp3", title: title, artistName: "Artist", albumTitle: album, albumArtistName: "Band",
                  duration: 180, artworkURL: URL(fileURLWithPath: "/tmp/cover.jpg"), source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/a.mp3")),
                  discNumber: disc, trackNumber: 3, genre: "Rock", year: 1999)
    }

    @Test func keepsEveryTag() {
        let read = FileTags(Self.song("From File", album: "Record", disc: 2))
        let shown = FileTags(Self.song("Edited", album: "Other", disc: 1))
        #expect(read.applied(to: Self.song("Edited", album: "Other", disc: 1)) == Self.song("From File", album: "Record", disc: 2),
                "the file's tags written onto an edited copy give back the file's song")
        #expect(shown.title == "Edited" && shown.albumTitle == "Other" && shown.discNumber == 1 && shown.trackNumber == 3
                && shown.genre == "Rock" && shown.year == 1999 && shown.albumArtistName == "Band" && shown.artistName == "Artist",
                "the tags read from a song are its title, artists, album, disc, track, genre and year")
    }

    @Test func leavesTheRestAlone() {
        var other = Self.song("Edited", album: nil, disc: nil)
        other.id = "local./tmp/b.mp3"
        other.artworkURL = URL(fileURLWithPath: "/tmp/picked.jpg")
        let out = FileTags(Self.song("From File", album: "Record", disc: 2)).applied(to: other)
        #expect(out.id == "local./tmp/b.mp3" && out.artworkURL == URL(fileURLWithPath: "/tmp/picked.jpg") && out.duration == 180,
                "writing tags keeps the song's id, cover and length")
    }

    @Test func restoredUndoesAnEdit() {
        var edited = Self.song("Edited", album: "Merged", disc: 4)
        edited.albumArtistName = "Someone"
        edited.artworkURL = URL(fileURLWithPath: "/tmp/picked.jpg")
        let out = FileTags(Self.song("From File", album: nil, disc: 2)).restored(onto: edited)
        #expect(out.title == "From File" && out.albumTitle == nil && out.albumArtistName == "Band" && out.discNumber == 2,
                "a cleared edit brings back every tag the file has, also an empty album: \(out)")
        #expect(out.artworkURL == URL(fileURLWithPath: "/tmp/picked.jpg"), "a cleared edit keeps the cover the library shows until it reloads")
        #expect(FileTags(Self.song("From File", album: "Record", disc: 0)).restored(onto: edited).discNumber == nil,
                "a disc 0 in the file shows as no disc, as a reload reads it")
        let long = String(repeating: "a", count: TagText.longest + 5)
        #expect(FileTags(Self.song(long, album: "Record", disc: 1)).restored(onto: edited).title.count == TagText.longest,
                "a file title longer than the cap is cut, as a reload cuts it")
    }
}
