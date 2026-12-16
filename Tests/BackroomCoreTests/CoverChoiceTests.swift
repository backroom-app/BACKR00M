import Foundation
import Testing
@testable import BackroomCore

struct CoverChoiceTests {
    let hosts = ["coverartarchive.org", "musicbrainz.org"]

    func row(_ url: String, thumb: String? = nil, kind: String = "front", release: String = "Discovery (2001)") -> [String: Any] {
        var row: [String: Any] = ["url": url, "kind": kind, "release": release, "source": "Cover Art Archive"]
        if let thumb { row["thumb"] = thumb }
        return row
    }

    @Test func coversComeOnlyFromTheModulesServers() {
        let list = CoverChoice.list([
            row("https://coverartarchive.org/release/a/1.jpg", thumb: "https://coverartarchive.org/release/a/1-500.jpg"),
            row("https://evil.example.com/2.jpg"),
            row("https://coverartarchive.org.evil.com/3.jpg"),
            row("file:///etc/passwd"),
            row("https://user@coverartarchive.org/4.jpg"),
        ], hosts: hosts)
        #expect(list.map(\.url.absoluteString) == ["https://coverartarchive.org/release/a/1.jpg"], "a cover the module points at another server is dropped, never downloaded")
        #expect(list.first?.thumb.absoluteString == "https://coverartarchive.org/release/a/1-500.jpg")
    }

    @Test func plainHTTPBecomesHTTPS() {
        let list = CoverChoice.list([row("http://coverartarchive.org/release/a/1.jpg", thumb: "http://evil.example.com/t.jpg")], hosts: hosts)
        #expect(list.first?.url.absoluteString == "https://coverartarchive.org/release/a/1.jpg", "the Cover Art Archive hands out http addresses; Backroom asks for https")
        #expect(list.first?.thumb == list.first?.url, "a thumbnail on another server falls back to the cover itself")
    }

    @Test func frontsFirstDoublesOnceAndCapped() {
        let rows = [row("https://coverartarchive.org/b.jpg", kind: "back"), row("https://coverartarchive.org/f.jpg"),
                    row("https://coverartarchive.org/f.jpg")]
        let list = CoverChoice.list(rows, hosts: hosts)
        #expect(list.map(\.url.lastPathComponent) == ["f.jpg", "b.jpg"], "front covers first, a back cover after, each once")
        #expect(list.map(\.front) == [true, false])
        let many = (0..<100).map { row("https://coverartarchive.org/\($0).jpg") }
        #expect(CoverChoice.list(many, hosts: hosts).count == CoverChoice.most)
    }

    @Test func labelsSayWhereFrom() {
        let list = CoverChoice.list([row("https://coverartarchive.org/f.jpg", release: "  Discovery (2001)\n")], hosts: hosts)
        #expect(list.first?.label == "Discovery (2001) · Cover Art Archive")
    }

    @Test func askingNeedsAnAlbumTitle() {
        #expect(CoverChoice.query(album: "  ", artist: "Daft Punk", year: nil) == nil)
        let query = CoverChoice.query(album: " Discovery ", artist: "Daft Punk ", year: 2001)
        #expect(query?["album"] as? String == "Discovery")
        #expect(query?["artist"] as? String == "Daft Punk")
        #expect(query?["year"] as? Int == 2001)
    }
}
