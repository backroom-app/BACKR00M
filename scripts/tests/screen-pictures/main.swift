import Foundation

var failures = 0
@MainActor func check(_ ok: Bool, _ what: String) {
    if !ok { print("FAIL: \(what)"); failures += 1 }
}

let when = Date(timeIntervalSince1970: 1_800_000_000.25)
let library = ScreenFacts(tab: "library", nowPlayingOpen: false, shown: ["UIHostingController"], pages: ["2 deep, top Albums"], top: "NavigationStackHostingController", title: "Albums", sheetOpen: false)
let sheet = ScreenFacts(tab: "library", nowPlayingOpen: true, shown: ["UIHostingController", "Add to Playlist"], pages: [], top: "PresentationHostingController", title: "Add to Playlist / Mix: 2", sheetOpen: true)

let name = ScreenPictureBook.fileName(when, facts: library)
check(name.hasSuffix(".jpg"), "pictures are JPEG files")
check(name.hasPrefix(ScreenPictureBook.stamp(when)), "a picture's name starts with its time, so names sort by time")
check(name.contains("NavigationStackHostingController") && name.contains("Albums"), "the name says which screen and title were shown")
check(!name.contains("-np") && !name.contains("-sheet"), "a plain screen is not marked as Now Playing or a sheet")
let sheetName = ScreenPictureBook.fileName(when, facts: sheet)
check(sheetName.contains("-np") && sheetName.contains("-sheet"), "the name says when Now Playing or a sheet is open")
check(!sheetName.contains("/") && !sheetName.contains(":") && !sheetName.contains(" "), "names have no slashes, colons or spaces")
check(ScreenPictureBook.stamp(when).count == 19 && !ScreenPictureBook.stamp(when).contains(":"), "the time has milliseconds and no colons")
let long = ScreenFacts(tab: "x", nowPlayingOpen: false, shown: [], pages: [], top: String(repeating: "A", count: 300), title: String(repeating: "B", count: 300), sheetOpen: false)
check(ScreenPictureBook.fileName(when, facts: long).count <= 120, "long names are cut to a size Files can show")

let line = ScreenPictureBook.indexLine(file: sheetName, at: when, facts: sheet, touch: CGPoint(x: 120.6, y: 640.2))
check(line.hasPrefix(ScreenPictureBook.stamp(when) + "\t" + sheetName + "\t"), "an index line starts with the time and the file")
check(line.contains("touch (121, 640)"), "an index line gives the last touch point")
check(line.contains("Now Playing open") && line.contains("sheet open") && line.contains("Add to Playlist / Mix: 2"), "an index line gives the screen facts")
check(line.hasSuffix("\n") && line.filter { $0 == "\n" }.count == 1, "an index line is one line")
check(ScreenPictureBook.indexLine(file: name, at: when, facts: library, touch: nil).contains("no touch"), "a picture taken with no touch says so")

check(library.summary == "library tab; Now Playing closed; shown: UIHostingController; pages: 2 deep, top Albums", "the freeze log's screen line stays the same")
check(ScreenFacts(tab: "social", nowPlayingOpen: true, shown: ["A", "B"], pages: [], top: "B", title: nil, sheetOpen: true).summary == "social tab; Now Playing open; shown: A > B", "a screen with no pages leaves the pages out")

let names = (0..<5).map { ScreenPictureBook.fileName(when.addingTimeInterval(Double($0)), facts: library) }
check(Set(ScreenPictureBook.stale(names.reversed() + ["index.txt", "notes.md"], keep: 3)) == Set(names.prefix(2)), "only the oldest pictures past the kept number go")
check(ScreenPictureBook.stale(names, keep: 400).isEmpty, "nothing goes while under the kept number")
check(ScreenPictureBook.kept == 400, "at most 400 pictures are kept")
check(ScreenPictureBook.folderName == "amr-screens" && ScreenPictureBook.indexName == "index.txt", "pictures go to Documents/amr-screens with index.txt")

let index = (0..<6).map { "line \($0)\n" }.joined()
check(ScreenPictureBook.trimmedIndex(index, keep: 4) == "line 2\nline 3\nline 4\nline 5\n", "the index keeps only the newest lines")
check(ScreenPictureBook.trimmedIndex("a\n", keep: 4) == "a\n", "a short index stays as it is")

check(ScreenPictureBook.same([1, 2, 3], [1, 2, 3]), "the same small copy is the same picture")
check(!ScreenPictureBook.same([1, 2, 3], [1, 2, 4]), "any changed pixel is a new picture")
check(!ScreenPictureBook.same([], []), "no small copy is never the same")
check(!ScreenPictureBook.same([1, 2], [1, 2, 3]), "copies of another size differ")

func living(in zone: String) {
    setenv("TZ", zone, 1)
    NSTimeZone.resetSystemTimeZone()
}
living(in: "Asia/Tokyo")
let beforeFlight = ScreenPictureBook.fileName(when, facts: library)
living(in: "America/New_York")
let afterFlight = ScreenPictureBook.fileName(when.addingTimeInterval(3600), facts: library)
check(ScreenPictureBook.stale([beforeFlight, afterFlight], keep: 1) == [beforeFlight], "after the clock moves back, the older picture still goes first")
check(ScreenPictureBook.stamp(when) == "20270115-080000-250", "the time in a name is UTC, whatever the phone's time zone")

if failures > 0 { exit(1) }
print("screen-pictures: ok")
