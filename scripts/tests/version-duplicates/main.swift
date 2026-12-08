import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    print((ok ? "ok: " : "FAIL: ") + what)
    if !ok { failed = true }
}

let entries = [
    VersionDuplicates.Entry(albumID: "bully", albumTitle: "BULLY", trackID: "a1", key: "father|kanye"),
    VersionDuplicates.Entry(albumID: "bully-deluxe", albumTitle: "BULLY (Deluxe)", trackID: "b1", key: "father|kanye"),
    VersionDuplicates.Entry(albumID: "other", albumTitle: "Other Album", trackID: "c1", key: "father|kanye"),
    VersionDuplicates.Entry(albumID: "bully", albumTitle: "BULLY", trackID: "a2", key: "beauty|kanye"),
    VersionDuplicates.Entry(albumID: "bully-deluxe", albumTitle: "BULLY (Deluxe)", trackID: "b2", key: "beauty|kanye"),
    VersionDuplicates.Entry(albumID: "mix", albumTitle: "Mix", trackID: "m1", key: "loop|kanye"),
    VersionDuplicates.Entry(albumID: "mix", albumTitle: "Mix", trackID: "m2", key: "loop|kanye")
]
let release = ["bully": 0, "bully-deluxe": 0, "other": 1]
let copies = VersionDuplicates.copies(entries, release: release, titleBefore: { $0 < $1 }, same: { _, _ in true })

check(copies["a2"]?.isEmpty ?? true, "a song only on the regular and deluxe of one album gets no warning")
check(copies["b2"]?.isEmpty ?? true, "same song on the deluxe gets no warning")
check(copies["a1"] == [.init(sourceID: "c1", albumTitle: "Other Album")], "a copy on a different album still warns, naming only that album")
check(copies["c1"]?.count == 2, "the other album still lists both Bully copies")
check(copies["m1"] == [], "a song twice in one album is still marked")
let heard: Set<String> = ["a1|c1", "c1|a1"]
let bySound = VersionDuplicates.copies(entries, release: release, titleBefore: { $0 < $1 },
                                       same: { heard.contains("\($0)|\($1)") })
check(bySound["a1"] == [.init(sourceID: "c1", albumTitle: "Other Album")], "a copy the sound check confirms warns")
check(bySound["c1"] == [.init(sourceID: "a1", albumTitle: "BULLY")], "only the copy that sounds the same is listed")
check(bySound["m1"] == nil, "same name twice in one album but different sound gets no warning")
check(VersionDuplicates.copies(entries, release: release, titleBefore: { $0 < $1 }, same: { _, _ in false }).isEmpty,
      "names and tags alone never make a duplicate")
let recordings = VersionDuplicates.recordings(entries, release: release, same: { _, _ in true }).map(Set.init)
check(recordings.contains(["a1", "b1", "c1"]), "copies on other albums join one recording, carrying the deluxe copy along")
check(recordings.contains(["m1", "m2"]), "a song twice in one album is one recording")
check(!recordings.contains { $0.contains("a2") }, "a song only on the regular and deluxe is no duplicate")
let heardRecordings = VersionDuplicates.recordings(entries, release: release, same: { heard.contains("\($0)|\($1)") }).map(Set.init)
check(heardRecordings == [["a1", "c1"]], "only copies the sound check confirms form a recording")
exit(failed ? 1 : 0)
