import Foundation
import Testing
@testable import BackroomCore

struct ArchiveTitleTests {
    @Test func songTitles() {
        #expect(ArchiveTitle.songTitle(fromFileStem: "22 - Rehab") == "Rehab", "22 - Rehab")
        #expect(ArchiveTitle.songTitle(fromFileStem: "03. Bankroll") == "Bankroll", "03. Bankroll")
        #expect(ArchiveTitle.songTitle(fromFileStem: "24 - Zoom (Bonus Track)") == "Zoom (Bonus Track)", "24 - Zoom (Bonus Track)")
        #expect(ArchiveTitle.songTitle(fromFileStem: "Rehab") == "Rehab", "Rehab")
        #expect(ArchiveTitle.songTitle(fromFileStem: "2 Live Crew") == "2 Live Crew", "2 Live Crew")
        #expect(ArchiveTitle.songTitle(fromFileStem: "Pt 2") == "Pt 2", "Pt 2")
        #expect(ArchiveTitle.songTitle(fromFileStem: "1-800-273-8255") == "1-800-273-8255", "1-800-273-8255")
        #expect(ArchiveTitle.songTitle(fromFileStem: "100.7") == "100.7", "100.7")
        #expect(ArchiveTitle.songTitle(fromFileStem: "24-7") == "24-7", "24-7")
    }

    @Test func prefixAndSameSong() {
        #expect(TrackNumberPrefix.stripped("03 - Song") == "Song", "the library rule cuts a numbered title")
        #expect(TrackNumberPrefix.stripped("1-800-273-8255") == "1-800-273-8255", "the library rule keeps a real number")
        #expect(TrackNumberPrefix.stripped("3 -  ") == "3 -  ", "nothing after the number keeps the title")
        #expect(!ArchiveTitle.isSameSong(libraryTitle: "Intro", libraryArtist: "The xx", fileStem: "01 - Intro",
                                         savedTitle: "Intro", savedArtist: "Drake"), "another artist's Intro is not the same song")
        #expect(ArchiveTitle.isSameSong(libraryTitle: "Intro", libraryArtist: "Drake", fileStem: "01 - Intro",
                                        savedTitle: "Intro", savedArtist: "drake"), "the same artist's Intro is the same song")
        #expect(ArchiveTitle.isSameSong(libraryTitle: "Intro", libraryArtist: "Drake", fileStem: "track",
                                        savedTitle: "Intro", savedArtist: ""), "a saved title matches when no artist was saved")
    }
}
