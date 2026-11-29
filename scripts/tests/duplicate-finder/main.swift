import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    print((ok ? "ok: " : "FAIL: ") + what)
    if !ok { failed = true }
}

typealias C = DuplicateFinder.Copy
let copies = [
    C(trackID: "n1", key: "nights", isLossless: true, bitrate: 1000, bytes: 52),
    C(trackID: "n2", key: "nights", isLossless: false, bitrate: 256, bytes: 10),
    C(trackID: "r1", key: "rosa", isLossless: false, bitrate: 192, bytes: 7),
    C(trackID: "r2", key: "rosa", isLossless: true, bitrate: 900, bytes: 38),
    C(trackID: "r3", key: "rosa", isLossless: false, bitrate: 320, bytes: 12),
    C(trackID: "f1", key: "father", isLossless: false, bitrate: 256, bytes: 9),
    C(trackID: "f2", key: "father", isLossless: false, bitrate: 256, bytes: 9),
    C(trackID: "u1", key: "unknown", isLossless: false, bitrate: 256, bytes: 9),
    C(trackID: "u2", key: "unknown", isLossless: false, bitrate: 256, bytes: 9),
    C(trackID: "solo", key: "solo", isLossless: false, bitrate: 256, bytes: 9)
]
let sameSound: [Set<String>: Bool] = [
    ["n1", "n2"]: true,
    ["r1", "r2"]: true, ["r2", "r3"]: true, ["r1", "r3"]: false,
    ["f1", "f2"]: false
]
let groups = DuplicateFinder.groups(copies) { a, b in sameSound[[a, b]] }
let byFirst = Dictionary(uniqueKeysWithValues: groups.map { ($0.keep, $0) })

check(byFirst["n1"]?.archive == ["n2"], "same name and same sound: one group, lossless copy kept")
check(byFirst["r2"].map { Set($0.archive) } == ["r1", "r3"], "copies joined through a shared match form one group, best quality kept")
check(!groups.contains { $0.all.contains("f1") }, "same name but different sound (a true version) is not a duplicate")
check(!groups.contains { $0.all.contains("u1") }, "a pair not yet listened to is not shown")
check(!groups.contains { $0.all.contains("solo") }, "a song saved once is not shown")
check(groups.count == 2, "exactly the two real duplicates")
check(DuplicateFinder.pending(copies) { a, b in sameSound[[a, b]] } == 1, "one pair still waits for the sound check")
exit(failed ? 1 : 0)
