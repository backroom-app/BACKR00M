import Foundation

var failures = 0
func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

check(!AlbumFactsRules.worthKeeping(notes: nil, artworkURL: nil), "an album whose web lookup failed is asked again, not saved with no description")
check(AlbumFactsRules.worthKeeping(notes: "About this album", artworkURL: nil), "a description is saved")
check(AlbumFactsRules.worthKeeping(notes: nil, artworkURL: "https://example.com/cover.jpg"), "a page that answered with only a cover is saved")

if failures > 0 { exit(1) }
print("album-facts-kept ok")
