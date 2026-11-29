import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    print((ok ? "ok: " : "FAIL: ") + what)
    if !ok { failed = true }
}

typealias C = DuplicateFinder.Copy
let quality = [
    "n1": C(trackID: "n1", isLossless: true, bitrate: 1000, bytes: 52),
    "n2": C(trackID: "n2", isLossless: false, bitrate: 256, bytes: 10),
    "r1": C(trackID: "r1", isLossless: false, bitrate: 192, bytes: 7),
    "r2": C(trackID: "r2", isLossless: true, bitrate: 900, bytes: 38),
    "r3": C(trackID: "r3", isLossless: false, bitrate: 320, bytes: 12),
    "s1": C(trackID: "s1", isLossless: false, bitrate: 256, bytes: 9),
    "s2": C(trackID: "s2", isLossless: false, bitrate: 256, bytes: 11)
]
let groups = DuplicateFinder.groups([["n2", "n1"], ["r1", "r2", "r3"], ["s1", "s2"], ["gone", "n9"]], quality: quality)
let byKeep = Dictionary(uniqueKeysWithValues: groups.map { ($0.ids[0], $0) })

check(byKeep["n1"]?.archive == ["n2"], "the lossless copy is kept")
check(byKeep["r2"]?.archive == ["r3", "r1"], "best quality kept, the rest listed best first")
check(byKeep["s2"]?.archive == ["s1"], "same format: the bigger file is kept")
check(groups.count == 3, "a group whose files are gone is dropped")
check(DuplicateFinder.archiveCount(groups) == 4, "four copies to archive")
var chosen = byKeep["r2"]!
chosen = chosen.keeping(["r1"])
check(chosen.keep == "r1" && Set(chosen.archive) == ["r2", "r3"], "keeping one other copy archives the rest")
check(byKeep["r2"]!.keeping(["r1", "r2"]).archive == ["r3"], "keeping two copies archives only the third")
check(byKeep["r2"]!.keeping([]).archive.isEmpty, "keeping none archives nothing (the button is off)")
exit(failed ? 1 : 0)
