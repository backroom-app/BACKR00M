import Foundation

var failures = 0
func check(_ ok: Bool, _ what: String) {
    if ok { print("ok: \(what)") } else { print("FAIL: \(what)"); failures += 1 }
}

check(PagerPages.built(around: 0, count: 1) == [0], "a lone album builds its one page")
check(PagerPages.built(around: 1, count: 3) == [0, 1, 2], "the middle version builds both neighbors")
check(PagerPages.built(around: 2, count: 2) == [0, 1], "a page past the end (a version list that shrank) shows the last page")
check(PagerPages.built(around: 5, count: 2) == [0, 1], "a page far past the end never builds a backwards range")
check(PagerPages.built(around: -1, count: 2) == [0, 1], "a page before the start shows the first page")
check(PagerPages.built(around: 0, count: 0).isEmpty, "no versions build no pages")
check(PagerPages.shown(3, count: 2) == 1, "the shown page stays inside the list")

let essentials = ["s:itunes:1", "s:itunes:2", "s:itunes:1", "s:itunes:3", "s:itunes:1"]
let rows = ListRowIDs.distinct(essentials)
check(Set(rows).count == rows.count, "a track listed twice gets its own row id, so the list never sees one id twice")
check(rows[0] == "s:itunes:1" && rows[1] == "s:itunes:2" && rows[3] == "s:itunes:3", "the first copy keeps its own id")
check(ListRowIDs.distinct(["a", "a#2", "a"]).count == Set(ListRowIDs.distinct(["a", "a#2", "a"])).count, "a made-up id never lands on a real one")

let twice = [
    VersionDuplicates.Entry(albumID: "A", albumTitle: "Graduation", trackID: "t1", key: "stronger"),
    VersionDuplicates.Entry(albumID: "A", albumTitle: "Graduation", trackID: "t1", key: "stronger"),
    VersionDuplicates.Entry(albumID: "B", albumTitle: "Essentials", trackID: "t2", key: "stronger"),
]
let found = VersionDuplicates.recordings(twice, release: [:], same: { _, _ in true }).map(Set.init)
check(found.contains(["t1", "t2"]), "a song listed twice still joins its copies instead of stopping the app")

if failures > 0 { exit(1) }
