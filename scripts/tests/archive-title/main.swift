import Foundation

var failures = 0
func expect(_ stem: String, _ expected: String) {
    let got = ArchiveTitle.songTitle(fromFileStem: stem)
    if got != expected { print("FAIL \(stem): got \(got), expected \(expected)"); failures += 1 }
}
expect("22 - Rehab", "Rehab")
expect("03. Bankroll", "Bankroll")
expect("24 - Zoom (Bonus Track)", "Zoom (Bonus Track)")
expect("Rehab", "Rehab")
expect("2 Live Crew", "2 Live Crew")
expect("Pt 2", "Pt 2")
expect("1-800-273-8255", "1-800-273-8255")
expect("100.7", "100.7")
expect("24-7", "24-7")

func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}
check(TrackNumberPrefix.stripped("03 - Song") == "Song", "the library rule cuts a numbered title")
check(TrackNumberPrefix.stripped("1-800-273-8255") == "1-800-273-8255", "the library rule keeps a real number")
check(TrackNumberPrefix.stripped("3 -  ") == "3 -  ", "nothing after the number keeps the title")
check(!ArchiveTitle.isSameSong(libraryTitle: "Intro", libraryArtist: "The xx", fileStem: "01 - Intro",
                               savedTitle: "Intro", savedArtist: "Drake"), "another artist's Intro is not the same song")
check(ArchiveTitle.isSameSong(libraryTitle: "Intro", libraryArtist: "Drake", fileStem: "01 - Intro",
                              savedTitle: "Intro", savedArtist: "drake"), "the same artist's Intro is the same song")
check(ArchiveTitle.isSameSong(libraryTitle: "Intro", libraryArtist: "Drake", fileStem: "track",
                              savedTitle: "Intro", savedArtist: ""), "a saved title matches when no artist was saved")

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: archive title")
