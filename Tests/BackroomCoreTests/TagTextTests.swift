import Foundation
import Testing
@testable import BackroomCore

struct TagTextTests {
    @Test func tagText() {
        let cap = TagText.longest
        #expect(cap == 500, "tag text is capped at 500 characters")

        for name in ["Tyler, The Creator", "Earth, Wind & Fire", "Artist feat. Other", "Song (feat. X)", "Beyoncé", "", "   "] {
            #expect(TagText.capped(name) == name, "a normal tag stays as it is: \(name)")
            #expect(TagText.cappedLine(name) == name, "a normal name stays as it is: \(name)")
        }

        let long = String(repeating: "x", count: cap + 100)
        #expect(TagText.capped(long).count == cap, "a long tag is cut to the cap")
        #expect(TagText.cappedLine(long).count == cap, "a long name is cut to the cap")
        #expect(TagText.capped(String(repeating: "y", count: cap)).count == cap, "a tag exactly at the cap is kept whole")

        #expect(TagText.cappedLine("Artist\nhidden text") == "Artist", "a name stops at its first line break")
        #expect(TagText.cappedLine("Artist\r\nhidden") == "Artist", "a name stops at a Windows line break")
        #expect(TagText.cappedLine("Artist\n") == "Artist", "a trailing line break is cut")
        #expect(TagText.cappedLine("\nArtist") == "\nArtist", "a name that starts with a line break keeps its first line of text")
        #expect(TagText.capped("Line one\nLine two") == "Line one\nLine two", "plain capping keeps line breaks")

        let spaces = "A" + String(repeating: " ", count: 200_000) + "B"
        #expect(TagText.cappedLine(spaces).count == cap, "a huge run of spaces is cut to the cap")
        let feature = "A ft" + String(repeating: " ", count: 3_000) + "x\ny"
        #expect(TagText.cappedLine(feature).contains("\n") == false, "a long feature credit loses the text after its line break")

        let started = Date()
        let huge = String(repeating: "q, ", count: 5_000_000)
        _ = TagText.capped(huge)
        _ = TagText.cappedLine(huge)
        #expect((Date().timeIntervalSince(started) < 5) == true, "capping 15 MB of tag text is quick")

        let normal = MediaItem(id: "1", title: "Song (feat. X)", artistName: "Tyler, The Creator", albumTitle: "Album",
                               albumArtistName: "Earth, Wind & Fire", duration: 200, artworkURL: nil,
                               source: .createTrack(trackID: "1"), genre: "Hip-Hop")
        #expect(normal.withCappedTags() == normal, "a normal song keeps every tag")

        let crafted = MediaItem(id: "2", title: long, artistName: "Artist\nmore", albumTitle: spaces,
                                albumArtistName: feature, duration: 200, artworkURL: nil,
                                source: .createTrack(trackID: "2"), genre: long)
        let capped = crafted.withCappedTags()
        #expect(capped.title.count == cap, "a long title is capped")
        #expect(capped.artistName == "Artist", "an artist stops at its first line break")
        #expect(capped.albumTitle?.count == cap, "a long album title is capped")
        #expect(capped.albumArtistName?.contains("\n") == false, "an album artist stops at its first line break")
        #expect(capped.genre?.count == cap, "a long genre is capped")
        #expect(capped.id == crafted.id, "capping keeps the song id")
    }
}
