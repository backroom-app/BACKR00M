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
let copies = VersionDuplicates.copies(entries, release: release, titleBefore: { $0 < $1 })

check(copies["a2"]?.isEmpty ?? true, "a song only on the regular and deluxe of one album gets no warning")
check(copies["b2"]?.isEmpty ?? true, "same song on the deluxe gets no warning")
check(copies["a1"] == [.init(sourceID: "c1", albumTitle: "Other Album")], "a copy on a different album still warns, naming only that album")
check(copies["c1"]?.count == 2, "the other album still lists both Bully copies")
check(copies["m1"] == [], "a song twice in one album is still marked")
exit(failed ? 1 : 0)
