import Foundation

var failures = 0
func expect(_ actual: String?, _ expected: String?, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual ?? "nil"), expected \(expected ?? "nil")"); failures += 1 }
}

let song = ["Is this the real life?", "Is this just fantasy?", "Caught in a landslide", "No escape from reality", "Don't stop me now", "Café del Mar"]
expect(LyricMatch.firstLine(in: song, matching: "just fantasy"), "Is this just fantasy?", "finds the line containing the words")
expect(LyricMatch.firstLine(in: song, matching: "CAUGHT in"), "Caught in a landslide", "ignores case")
expect(LyricMatch.firstLine(in: song, matching: "dont stop"), "Don't stop me now", "ignores apostrophes")
expect(LyricMatch.firstLine(in: song, matching: "cafe"), "Café del Mar", "ignores accents")
expect(LyricMatch.firstLine(in: song, matching: "real life is this"), nil, "a phrase across two lines does not match one line")
expect(LyricMatch.firstLine(in: song, matching: "  "), nil, "blank query matches nothing")

let index = LyricSearchIndex(songs: [
    (name: "Bohemian Rhapsody Queen", lines: song),
    (name: "Bohemian Rhapsody Queen", lines: song),
    (name: "Other Song Someone", lines: ["Nothing here", "Just a fantasy too"]),
])
let found = index.matches("fantasy")
expect(found.map { "\($0.song)" }.joined(separator: ","), "0,2", "the same song and line shows once, others still show")
expect(found.first?.line, "Is this just fantasy?", "returns the original line, not the folded one")
expect(index.matches(" ").isEmpty ? nil : "hits", nil, "blank query finds nothing")

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: lyric match")
