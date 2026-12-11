import Foundation

var failures = 0
func check(_ ok: Bool, _ what: String) {
    if !ok { print("FAIL: \(what)"); failures += 1 }
}

let start = Date(timeIntervalSince1970: 1_800_000_000)
let opening = FreezeEntry.opening(start, stack: ["0 Backroom 0x1 LibraryView.body", "1 SwiftUI 0x2 update"], recent: ["  12.000 search view appear\n", "  12.500 window touch-down (1, 2)\n"])
check(opening.hasPrefix(FreezeEntry.marker), "an entry starts with the freeze marker")
check(opening.contains("LibraryView.body") && opening.contains("SwiftUI 0x2 update"), "the entry lists where the code was stuck")
check(opening.contains("search view appear") && opening.contains("window touch-down"), "the entry lists what was going on")
check(!opening.contains("\n\n\n"), "touch log lines keep no blank lines between them")
check(FreezeEntry.opening(start, stack: [], recent: []).contains("not caught"), "an entry without a stack says so")

let screen = ScreenFacts(tab: "library", nowPlayingOpen: false, shown: ["Search"], pages: [], top: "Search", title: nil, presentedOnTop: false)
let closing = FreezeEntry.closing(start, lasted: 1840, screen: screen)
check(closing.contains("1840 ms"), "the closing line gives the exact length")
check(closing.contains("Screen: library tab; Now Playing closed; shown: Search\n"), "the closing line names the screen")
check(closing.contains(FreezeEntry.stamp(start)), "the closing line names the freeze it ends")

let log = opening + closing + FreezeEntry.opening(start.addingTimeInterval(60), stack: [], recent: [])
check(FreezeEntry.count(in: log) == 2, "count finds every saved freeze")
check(FreezeEntry.count(in: "") == 0, "an empty log has no freezes")

let names = ["amr-touch.log", "amr-hang-20261211-100000-0.json", "amr-hang-20261209-100000-0.json", "amr-hang-20261210-100000-0.json", "Artist"]
check(FreezeEntry.staleReports(names, keep: 2) == ["amr-hang-20261209-100000-0.json"], "only the oldest reports past the kept number go")
check(FreezeEntry.staleReports(names, keep: 10).isEmpty, "nothing goes while under the kept number")
check(FreezeEntry.reportName(start, index: 1).hasPrefix("amr-hang-") && FreezeEntry.reportName(start, index: 1).hasSuffix("-1.json"), "report names sort by time and never collide")
check(!FreezeEntry.reportName(start, index: 0).contains(":"), "report names have no colons (Files shows them as slashes)")

if failures > 0 { exit(1) }
print("freeze-log: ok")
