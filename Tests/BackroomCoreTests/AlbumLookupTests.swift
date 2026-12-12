import Foundation
import Testing
@testable import BackroomCore

struct AlbumLookupTests {
    struct Shelf {
        let id: String
        let songs: [String]
    }

    @Test func resolveFollowsRenames() {
        let present: Set<String> = ["c"]
        #expect(AlbumLookup.resolve("c", isPresent: present.contains, renamed: ["c": "x"]) == "c", "an album still in the library keeps its id")
        #expect(AlbumLookup.resolve("a", isPresent: present.contains, renamed: ["a": "b", "b": "c"]) == "c", "a renamed album is found through every rename after it")
        #expect(AlbumLookup.resolve("a", isPresent: present.contains, renamed: [:]) == "a", "an album that is gone with no rename keeps its id")
        #expect(AlbumLookup.resolve("a", isPresent: present.contains, renamed: ["a": "b", "b": "a"]) == "b", "a rename loop stops instead of running forever")
    }

    @Test func renamesPointGoneAlbumsAtTheirSongsNewAlbum() {
        let next = AlbumLookup.renames(["old": "a"], gone: ["a": ["s1", "s2"], "b": ["s3"], "lost": ["s9"]],
                                       owner: ["s1": "m", "s2": "m", "s3": "m"], present: ["m", "old"])
        #expect(next["a"] == "m", "a renamed album points at the album now holding its songs")
        #expect(next["b"] == "m", "both albums of a merge point at the merged album")
        #expect(next["lost"] == nil, "an album whose songs all went points nowhere")
        #expect(next["old"] == nil, "an id back in the library is no longer a rename")
        #expect(AlbumLookup.renames([:], gone: ["a": ["s0", "s1"]], owner: ["s1": "n"], present: []).first?.value == "n", "the first song still in the library decides")
    }

    @Test func pageKeepsItsAlbumOrTheLastOneShown() {
        let albums = ["a": Shelf(id: "a", songs: ["s1"])]
        let last = Shelf(id: "a", songs: ["old"])
        #expect(AlbumLookup.page("a", renamed: [:], last: last) { albums[$0] }.album.songs == ["s1"], "an open album shows its current songs")
        let gone = AlbumLookup.page("z", renamed: [:], last: last) { albums[$0] }
        #expect(gone.album.songs == ["old"] && gone.id == "z", "an album that left the library keeps showing what it showed")
    }

    @Test func pageFollowsRenameAndMerge() {
        let before = ["a": Shelf(id: "a", songs: ["s1", "s2"]), "b": Shelf(id: "b", songs: ["s3"])]
        let renamed = ["r": Shelf(id: "r", songs: ["s1", "s2"]), "b": Shelf(id: "b", songs: ["s3"])]
        let afterRename = AlbumLookup.renames([:], gone: ["a": ["s1", "s2"]], owner: ["s1": "r", "s2": "r", "s3": "b"], present: renamed.keys)
        let open = AlbumLookup.page("a", renamed: afterRename, last: before["a"]!) { renamed[$0] }
        #expect(open.id == "r" && open.album.id == "r", "an open album page follows its album to the new id after a rename")
        let merged = ["m": Shelf(id: "m", songs: ["s1", "s2", "s3"])]
        let afterMerge = AlbumLookup.renames(afterRename, gone: ["r": ["s1", "s2"], "b": ["s3"]],
                                             owner: ["s1": "m", "s2": "m", "s3": "m"], present: merged.keys)
        #expect(AlbumLookup.page("a", renamed: afterMerge, last: before["a"]!) { merged[$0] }.album.songs == ["s1", "s2", "s3"], "an album page opened before a rename and a merge shows the merged songs")
        #expect(AlbumLookup.page("b", renamed: afterMerge, last: before["b"]!) { merged[$0] }.id == "m", "the other album of a merge follows to the merged album too")
    }
}
