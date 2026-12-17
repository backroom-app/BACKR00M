import Foundation

var failures = 0
@MainActor func check(_ ok: Bool, _ what: String) {
    if !ok { print("FAIL: \(what)"); failures += 1 }
}

let when = Date(timeIntervalSince1970: 1_800_000_000.25)
let library = ScreenFacts(tab: "library", nowPlayingOpen: false, shown: ["UIHostingController"], pages: ["2 deep, top Albums"], top: "NavigationStackHostingController", title: "Albums", presentedOnTop: false)
let sheet = ScreenFacts(tab: "library", nowPlayingOpen: true, shown: ["UIHostingController", "Add to Playlist"], pages: [], top: "PresentationHostingController", title: "Add to Playlist / Mix: 2", presentedOnTop: true)

let name = ScreenPictureBook.fileName(when, facts: library)
check(name.hasSuffix(".jpg"), "pictures are JPEG files")
check(name.hasPrefix(ScreenPictureBook.stamp(when)), "a picture's name starts with its time, so names sort by time")
check(name.contains("NavigationStackHostingController") && name.contains("Albums"), "the name says which screen and title were shown")
check(!name.contains("-np") && !name.contains("-presented"), "a plain screen is not marked as Now Playing or presented")
let sheetName = ScreenPictureBook.fileName(when, facts: sheet)
check(sheetName.contains("-np") && sheetName.contains("-presented"), "the name says when Now Playing is open or something is presented on top")
check(!sheetName.contains("/") && !sheetName.contains(":") && !sheetName.contains(" "), "names have no slashes, colons or spaces")
check(ScreenPictureBook.stamp(when).count == 19 && !ScreenPictureBook.stamp(when).contains(":"), "the time has milliseconds and no colons")
let long = ScreenFacts(tab: "x", nowPlayingOpen: false, shown: [], pages: [], top: String(repeating: "A", count: 300), title: String(repeating: "B", count: 300), presentedOnTop: false)
check(ScreenPictureBook.fileName(when, facts: long).count <= 120, "long names are cut to a size Files can show")

let line = ScreenPictureBook.indexLine(file: sheetName, at: when, facts: sheet, touch: CGPoint(x: 120.6, y: 640.2))
check(line.hasPrefix(ScreenPictureBook.stamp(when) + "\t" + sheetName + "\t"), "an index line starts with the time and the file")
check(line.contains("touch (121, 640)"), "an index line gives the last touch point")
check(line.contains("Now Playing open") && line.contains("presented on top") && line.contains("Add to Playlist / Mix: 2"), "an index line gives the screen facts")
check(line.hasSuffix("\n") && line.filter { $0 == "\n" }.count == 1, "an index line is one line")
check(ScreenPictureBook.indexLine(file: name, at: when, facts: library, touch: nil).contains("no touch"), "a picture taken with no touch says so")

check(library.summary == "library tab; Now Playing closed; shown: UIHostingController; pages: 2 deep, top Albums", "the freeze log's screen line stays the same")
check(ScreenFacts(tab: "social", nowPlayingOpen: true, shown: ["A", "B"], pages: [], top: "B", title: nil, presentedOnTop: true).summary == "social tab; Now Playing open; shown: A > B", "a screen with no pages leaves the pages out")

func pictures(_ names: [String], bytes: Int = 100) -> [ScreenPictureBook.Picture] {
    names.map { ScreenPictureBook.Picture(name: $0, bytes: bytes) }
}
let roomy = ScreenPictureBook.Limits(pictures: 400, bytes: 1_000_000)
let names = (0..<5).map { ScreenPictureBook.fileName(when.addingTimeInterval(Double($0)), facts: library) }
check(Set(ScreenPictureBook.stale(pictures(names.reversed() + ["index.txt", "notes.md"]), limits: .init(pictures: 3, bytes: 1_000_000))) == Set(names.prefix(2)), "only the oldest pictures past the kept number go")
check(ScreenPictureBook.stale(pictures(names), limits: roomy).isEmpty, "nothing goes while under both limits")
check(Set(ScreenPictureBook.stale(pictures(names), limits: .init(pictures: 400, bytes: 250))) == Set(names.prefix(3)), "the oldest pictures go once the newest fill the byte limit")
check(ScreenPictureBook.stale(pictures(names, bytes: 2_000_000), limits: roomy) == Array(names.reversed()), "pictures bigger than the byte limit are not kept")

check(ScreenPictureBook.allLifted([.lifted, .lifted]), "a picture is taken once every finger is up")
check(!ScreenPictureBook.allLifted([.lifted, .down]), "no picture while a finger is still down")
check(!ScreenPictureBook.allLifted([]), "an event with no fingers takes no picture")

var booking = ScreenPictureBook.Booking()
check(booking.book(isOn: true) && !booking.book(isOn: true), "touches and new pages in one main-thread turn take one picture")
booking.taken()
check(booking.book(isOn: true), "the next turn can take a picture again")
var off = ScreenPictureBook.Booking()
check(!off.book(isOn: false) && off.book(isOn: true), "with Keep Screen Pictures off nothing is booked")

let gray = [UInt8](repeating: 200, count: 96 * 208)
func changing(_ pixels: Int) -> [UInt8] {
    var copy = gray
    for spot in 0..<pixels { copy[spot * 97] = 0 }
    return copy
}
func isNew(_ old: [UInt8], _ small: [UInt8]) -> Bool {
    var kept = old
    return ScreenPictureBook.keepIfNew(&kept, small)
}
check(!isNew(gray, changing(12)), "a blinking cursor alone is not a new picture")
check(isNew(gray, changing(200)), "a changed row of the screen is a new picture")
check(isNew([], []), "the first picture is never skipped")
check(isNew(gray, Array(gray.dropLast(96))), "a copy of another size is a new picture")
var kept = gray
check(!ScreenPictureBook.keepIfNew(&kept, changing(12)) && kept == gray, "a skipped copy leaves the last saved one to compare against")
check(ScreenPictureBook.keepIfNew(&kept, changing(200)) && kept == changing(200), "a new picture's copy replaces the last saved one")

let folder = FileManager.default.temporaryDirectory.appendingPathComponent("screen-pictures-\(UUID().uuidString)", isDirectory: true)
check(ScreenPictureBook.count(in: folder) == 0, "a folder that was never made holds no pictures")
let jpeg = Data([0xFF, 0xD8, 0xFF, 0xD9])
for second in 0..<5 {
    ScreenPictureBook.record(jpeg: jpeg, in: folder, at: when.addingTimeInterval(Double(second)), facts: library, touch: nil, limits: .init(pictures: 3, bytes: 1_000_000))
}
let onDisk = Set((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [])
check(onDisk == Set(names.suffix(3) + [ScreenPictureBook.indexName]), "recording past the kept number leaves the newest pictures and the index")
check(ScreenPictureBook.count(in: folder) == 3, "the count is the pictures on disk")
check(FileManager.default.contents(atPath: folder.appendingPathComponent(names[4]).path) == jpeg, "a picture holds the JPEG it was given")
let indexText = (try? String(contentsOf: folder.appendingPathComponent(ScreenPictureBook.indexName), encoding: .utf8)) ?? ""
check(indexText.split(separator: "\n").map { String($0.split(separator: "\t")[1]) } == Array(names.suffix(3)), "the index lists the kept pictures, oldest first")
ScreenPictureBook.record(jpeg: jpeg, in: folder, at: when.addingTimeInterval(5), facts: sheet, touch: nil, limits: .init(pictures: 3, bytes: 2 * jpeg.count))
check(ScreenPictureBook.count(in: folder) == 2, "recording past the byte limit leaves only the newest pictures that fit")
let trimmed = (try? String(contentsOf: folder.appendingPathComponent(ScreenPictureBook.indexName), encoding: .utf8)) ?? ""
check(trimmed.split(separator: "\n").count == 2 && trimmed.contains(names[4]) && !trimmed.contains(names[3]), "the index drops the lines of pictures the byte limit removed")

func living(in zone: String) {
    setenv("TZ", zone, 1)
    NSTimeZone.resetSystemTimeZone()
}
living(in: "Asia/Tokyo")
let beforeFlight = ScreenPictureBook.fileName(when, facts: library)
living(in: "America/New_York")
let afterFlight = ScreenPictureBook.fileName(when.addingTimeInterval(3600), facts: library)
check(ScreenPictureBook.stale(pictures([beforeFlight, afterFlight]), limits: .init(pictures: 1, bytes: 1_000_000)) == [beforeFlight], "after the clock moves back, the older picture still goes first")
check(ScreenPictureBook.stamp(when) == "20270115-080000-250", "the time in a name is UTC, whatever the phone's time zone")

let appWindow = NSObject()
let keyboardWindow = NSObject()
check(ScreenPictureBook.isPage("Screen", shownIn: appWindow, appWindow: appWindow), "a screen that appears in the app's window is a new page")
check(ScreenPictureBook.isPage("UIAlertController", shownIn: appWindow, appWindow: appWindow), "an alert in the app's window is a new page")
check(!ScreenPictureBook.isPage("_UICursorAccessoryViewController", shownIn: appWindow, appWindow: appWindow), "UIKit's private screens in the app's window (the text cursor's, when the keyboard goes) are not a new page")
check(!ScreenPictureBook.isPage("Screen", shownIn: keyboardWindow, appWindow: appWindow), "the keyboard's own screens appearing in its window are not a new page, so showing or hiding the keyboard takes no picture")
check(!ScreenPictureBook.isPage("Screen", shownIn: nil, appWindow: appWindow), "a screen in no window is not a new page")
check(!ScreenPictureBook.isPage("Screen", shownIn: appWindow, appWindow: nil), "with no app window there is no page to picture")

try? FileManager.default.removeItem(at: folder)
if failures > 0 { exit(1) }
print("screen-pictures: ok")
