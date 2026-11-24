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
if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: archive title")
