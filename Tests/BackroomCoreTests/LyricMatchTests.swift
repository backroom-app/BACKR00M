import Foundation
import Testing
@testable import BackroomCore

struct LyricMatchTests {
    private let song = ["Is this the real life?", "Is this just fantasy?", "Caught in a landslide", "No escape from reality", "Don't stop me now", "Café del Mar"]

    @Test func singleSong() {
        let one = LyricSearchIndex(songs: [(name: "Bohemian Rhapsody Queen", lines: song)])
        func firstLine(_ query: String) -> String? { one.matches(query).first?.line }
        #expect(firstLine("just fantasy") == "Is this just fantasy?", "finds the line containing the words")
        #expect(firstLine("CAUGHT in") == "Caught in a landslide", "ignores case")
        #expect(firstLine("dont stop") == "Don't stop me now", "ignores apostrophes")
        #expect(firstLine("cafe") == "Café del Mar", "ignores accents")
        #expect(firstLine("real life is this") == nil, "a phrase across two lines does not match one line")
        #expect(firstLine("  ") == nil, "blank query matches nothing")
    }

    @Test func severalSongs() {
        let index = LyricSearchIndex(songs: [
            (name: "Bohemian Rhapsody Queen", lines: song),
            (name: "Bohemian Rhapsody Queen", lines: song),
            (name: "Other Song Someone", lines: ["Nothing here", "Just a fantasy too"]),
        ])
        let found = index.matches("fantasy")
        #expect(found.map { "\($0.song)" }.joined(separator: ",") == "0,2", "the same song and line shows once, others still show")
        #expect(found.first?.line == "Is this just fantasy?", "returns the original line, not the folded one")
        let blank: String? = index.matches(" ").isEmpty ? nil : "hits"
        #expect(blank == nil, "blank query finds nothing")
    }
}
