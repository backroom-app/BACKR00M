import Foundation

enum LyricMatch {
    static func fold(_ text: String) -> String {
        let plain = text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        let kept = plain.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) || $0 == " " }
        return String(String.UnicodeScalarView(kept))
            .split(separator: " ").joined(separator: " ")
    }
}

extension Array where Element == Lyrics {
    var automaticSynced: Lyrics? {
        first { $0.isSynced && $0.offered != true }
    }
}

struct LyricSearchIndex: Sendable {
    private struct Song: Sendable {
        let lines: [String]
        let folded: [String]
        let name: String
    }

    private let songs: [Song]

    init(songs: [(name: String, lines: [String])]) {
        self.songs = songs.map { Song(lines: $0.lines, folded: $0.lines.map(LyricMatch.fold), name: LyricMatch.fold($0.name)) }
    }

    func matches(_ query: String) -> [(song: Int, line: String)] {
        let needle = LyricMatch.fold(query)
        guard !needle.isEmpty else { return [] }
        var seen = Set<String>()
        var found: [(song: Int, line: String)] = []
        for (index, song) in songs.enumerated() {
            guard let at = song.folded.firstIndex(where: { $0.contains(needle) }) else { continue }
            guard seen.insert(song.name + "\n" + song.folded[at]).inserted else { continue }
            found.append((index, song.lines[at]))
        }
        return found
    }
}
