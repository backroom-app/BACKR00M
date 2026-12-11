import Foundation
import Testing
@testable import BackroomCore

struct ScanProgressTests {
    private static func listKey(_ item: MediaItem) -> String {
        item.localFileURL.map { "file:" + $0.standardizedFileURL.path } ?? "id:" + item.id
    }

    private static func listMerge(_ shown: [MediaItem], with batch: [MediaItem]) -> [MediaItem] {
        let incoming = Dictionary(batch.map { (listKey($0), $0) }, uniquingKeysWith: { _, last in last })
        var kept = shown.filter { incoming[listKey($0)] == nil }
        kept.append(contentsOf: incoming.values)
        return kept
    }

    private static func shownSongs(_ tracks: [MediaItem]) -> [MediaItem] {
        var seen = Set<String>()
        return tracks.sorted { $0.id < $1.id }.filter { seen.insert(listKey($0)).inserted }
    }

    private final class Maker {
        var made = 0
        func song(_ path: String?, id: String? = nil) -> MediaItem {
            made += 1
            let source: TrackSource = path.map { .localFile(fileURL: URL(fileURLWithPath: $0)) }
                ?? .moduleTrack(moduleID: "m", trackID: "s\(made % 7)")
            return MediaItem(id: id ?? "id\(made)", title: "Song \(made)", artistName: "Artist", albumTitle: "Album",
                             albumArtistName: nil, duration: nil, artworkURL: nil, source: source)
        }
    }

    @Test func keyedList() {
        let paths = ["/docs/A/01.mp3", "/docs/A/02.mp3", "/docs/A/./03.mp3", "/docs/A/03.mp3", "/docs/B/../A/01.mp3",
                     "/docs/C/song.m4a", "/docs/C/Song.m4a", "/private/var/docs/x.flac", "/docs/D/04.mp3"]
        let maker = Maker()
        func song(_ path: String?, id: String? = nil) -> MediaItem { maker.song(path, id: id) }

        for _ in 0..<3000 {
            var cached: [MediaItem] = []
            for _ in 0..<Int.random(in: 0...12) {
                if Int.random(in: 0..<4) == 0 {
                    cached.append(song(nil, id: "stream\(Int.random(in: 0..<5))-\(maker.made)"))
                } else {
                    cached.append(song(paths.randomElement()!))
                }
            }
            var old = cached
            var list = ScanProgressList(cached)
            for _ in 0..<Int.random(in: 0...6) {
                var batch: [MediaItem] = []
                for _ in 0..<Int.random(in: 0...8) {
                    let path = paths.randomElement()!
                    batch.append(Bool.random() ? song(path, id: "local.\(path)") : song(path))
                }
                if Int.random(in: 0..<5) == 0, let reused = cached.randomElement(), reused.localFileURL == nil {
                    batch.append(reused)
                }
                old = Self.listMerge(old, with: batch)
                list.merge(batch)
            }
            let before = Self.shownSongs(old), after = Self.shownSongs(list.tracks)
            #expect(before == after, "the keyed scan list shows \(after.map(\.id)) where the old list shows \(before.map(\.id))")
            #expect(Set(list.tracks.map(Self.listKey)).count == list.tracks.count, "the keyed scan list holds two rows for one file")
        }

        let one = ScanProgressList([song("/docs/A/01.mp3", id: "b"), song("/docs/A/./01.mp3", id: "a"), song(nil, id: "s")])
        #expect(one.tracks.count == 2, "one file spelled two ways is kept twice in the scan list")
        #expect(one.tracks.contains { $0.id == "a" }, "the scan list keeps a different copy of a file than the album grouping keeps")
        var replacedOne = one
        replacedOne.merge([song("/docs/A/01.mp3", id: "first"), song("/docs/A/01.mp3", id: "last")])
        #expect(replacedOne.tracks.map(\.id).sorted() == ["last", "s"], "a newly scanned file does not replace the row already shown, or the last of two scans of one file does not win")
        #expect(ScanProgressList.identityKey(song("/docs/A/./01.mp3")) == Self.listKey(song("/docs/A/01.mp3")), "the scan list keys a file differently from the album grouping")
    }
}
