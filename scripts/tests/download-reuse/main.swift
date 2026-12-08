import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    print((ok ? "ok: " : "FAIL: ") + what)
    if !ok { failed = true }
}

let regular = URL(fileURLWithPath: "/Music/Kanye West/BULLY", isDirectory: true)
let deluxeFile = URL(fileURLWithPath: "/Music/Kanye West/BULLY - DELUXE/01 - FATHER.m4a")
let ownFile = URL(fileURLWithPath: "/Music/Kanye West/BULLY/01 - FATHER.m4a")
let remote = URL(string: "https://example.com/a.m4a")!

check(!DownloadReuse.allowed(source: deluxeFile, into: regular, soundSame: nil),
      "the deluxe file is never copied into the regular before the sound check")
check(!DownloadReuse.allowed(source: deluxeFile, into: regular, soundSame: false),
      "a deluxe file that sounds different is never copied into the regular")
check(DownloadReuse.allowed(source: deluxeFile, into: regular, soundSame: true),
      "a deluxe file the sound check calls the same recording may be reused")
check(DownloadReuse.allowed(source: ownFile, into: regular, soundSame: nil),
      "the version's own file is kept")
check(DownloadReuse.allowed(source: remote, into: regular, soundSame: nil),
      "a web address is downloaded as usual")
exit(failed ? 1 : 0)
