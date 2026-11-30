import Foundation

var failures = 0
func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

var saved = AppleArtistPage()
saved.bannerURL = URL(string: "https://example.com/old.jpg")
saved.bio = "Saved bio"
saved.bornDate = "1986-10-24"
saved.origin = "Toronto"

var refreshed = AppleArtistPage()
refreshed.bannerURL = URL(string: "https://example.com/new.jpg")

let kept = AppleArtistPage.kept(old: saved, new: refreshed, scraped: true)
check(kept?.bannerURL == refreshed.bannerURL, "a refreshed page wins")
check(kept?.bornDate == "1986-10-24", "a failed facts lookup keeps the saved birth date")
check(kept?.origin == "Toronto", "a failed facts lookup keeps the saved hometown")
check(kept?.bio == "Saved bio", "a failed bio lookup keeps the saved bio")

refreshed.origin = "Compton"
refreshed.bio = "New bio"
let updated = AppleArtistPage.kept(old: saved, new: refreshed, scraped: true)
check(updated?.origin == "Compton" && updated?.bio == "New bio", "new facts replace saved ones")

check(!AppleArtistPage.isTotalFailure(landedParts: 0, page: saved), "an Apple page that loaded is saved even when songs, albums and videos all failed")
check(AppleArtistPage.isTotalFailure(landedParts: 0, page: nil), "nothing loaded is a failure")
check(!AppleArtistPage.isTotalFailure(landedParts: 1, page: nil), "one part loaded is not a failure")

if failures > 0 { exit(1) }
print("artist-page-kept ok")
