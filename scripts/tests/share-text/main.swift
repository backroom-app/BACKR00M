import Foundation

var failures = 0
func expect(_ actual: String, _ expected: String, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}
expect(ShareText.card("Bohemian Rhapsody", "Queen"), "Bohemian Rhapsody: Queen", "a shared song is title, colon, artist")
expect(ShareText.album("A Night at the Opera", "Queen", trackTitles: ["Death on Two Legs", "Lazing on a Sunday Afternoon"]),
       "A Night at the Opera: Queen\n\n1. Death on Two Legs\n2. Lazing on a Sunday Afternoon", "a shared album is title, colon, artist, then the numbered songs")
if failures > 0 { exit(1) }
print("share-text: ok")
