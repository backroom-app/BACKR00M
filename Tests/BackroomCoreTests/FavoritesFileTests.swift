import Foundation
import Testing
@testable import BackroomCore

struct FavoritesFileTests {
    @Test func file() async throws {
        #expect(FavoritesFile.entry(forKey: "local.Documents/Queen/A Night at the Opera/01 Death on Two Legs.flac") == "Queen/A Night at the Opera/01 Death on Two Legs.flac", "a library song is saved as its path inside the Music folder")
        #expect(FavoritesFile.key(forEntry: "Queen/A Night at the Opera/01 Death on Two Legs.flac") == "local.Documents/Queen/A Night at the Opera/01 Death on Two Legs.flac", "a saved path reads back as the same song")
        #expect(FavoritesFile.entry(forKey: "module.tidal:123") == "module.tidal:123", "a streamed song keeps its id")
        #expect(FavoritesFile.key(forEntry: "module.tidal:123") == "module.tidal:123", "a streamed id reads back unchanged")
        #expect(FavoritesFile.key(forEntry: FavoritesFile.entry(forKey: "local./tmp/x.mp3")) == "local./tmp/x.mp3", "a path outside the app folder survives")

        let keys: Set<String> = ["local.Documents/B/b.mp3", "local.Documents/A/a.flac", "catalog.42"]
        let data = try FavoritesFile.encode(keys: keys)
        #expect(FavoritesFile.decode(data) == keys, "the file reads back the same favorites")
        let text = String(decoding: data, as: UTF8.self)
        #expect(text.contains("\"A/a.flac\""), "the file is a plain list of paths a person can read")
        #expect(!(text.contains("\\/")), "slashes are not escaped")
        #expect(text == "[\n  \"A/a.flac\",\n  \"B/b.mp3\",\n  \"catalog.42\"\n]", "the saved bytes are a sorted, indented list")
        #expect(FavoritesFile.decode(Data("not json".utf8)) == nil, "a broken file is not read as no favorites")
        #expect(FavoritesFile.entry(forKey: "local./var/mobile/Music/a.m4a") == "/var/mobile/Music/a.m4a", "a song outside the app folder is saved as its full path")
        #expect(FavoritesFile.entry(forKey: "local.tmp/x.mp3") == "../tmp/x.mp3", "a song beside the Documents folder is saved one folder up")
        #expect(FavoritesFile.entry(forKey: "local.Documents/catalog.mp3") == "./catalog.mp3", "a library file whose name looks like a streamed id is marked as a file")

        let many: Set<String> = Set((1...12).map { "local.Documents/Artist \($0)/song.mp3" })
        let manyText = String(decoding: try FavoritesFile.encode(keys: many), as: UTF8.self)
        let order = (1...12).map { "Artist \($0)/song.mp3" }.sorted()
        let positions = order.compactMap { manyText.range(of: $0)?.lowerBound }
        #expect(positions.count == 12 && positions == positions.sorted(), "a long favorites list is saved sorted, so the file stays the same between saves")

        for key in ["local.Documents/create.flac", "local.Documents/module.x.mp3", "local.tmp/x.mp3", "local./var/a.m4a",
                    "artistgrid.42", "catalog.42"] {
            #expect(FavoritesFile.key(forEntry: FavoritesFile.entry(forKey: key)) == key, "\(key) reads back as the same song")
        }
    }
}
