import Foundation

var failures = 0
@MainActor func expect<T: Equatable>(_ actual: T, _ expected: T, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}

@MainActor func play(_ place: ArtistMenuPlace, _ found: [ArtistSongSource: [String]]) async -> (songs: [String], asked: [ArtistSongSource]) {
    var asked: [ArtistSongSource] = []
    let songs = await place.songs { source in
        asked.append(source)
        return found[source] ?? []
    }
    return (songs, asked)
}

let travis: [ArtistSongSource: [String]] = [.tracker: ["Unreleased 1", "Unreleased 2"], .apple: ["Goosebumps"]]
let fromTrackers = await play(.trackers, travis)
expect(fromTrackers.songs, ["Unreleased 1", "Unreleased 2"], "Play in Trackers plays the tracker's list (owner, Dec 11: not Goosebumps)")

let deadTracker = await play(.trackers, [.apple: ["Goosebumps"], .library: ["SICKO MODE"]])
expect(deadTracker.songs, [], "a tracker with nothing playable never falls back to Apple's top songs")
expect(deadTracker.asked, [.tracker], "Trackers asks only the tracker")

for place in [ArtistMenuPlace.library, .search] {
    let owned = await play(place, [.library: ["SICKO MODE"], .apple: ["Goosebumps"], .tracker: ["Unreleased 1"]])
    expect(owned.songs, ["SICKO MODE"], "\(place) plays the library first")
    expect(owned.asked, [.library], "\(place) stops at the library when it has songs")
    let notOwned = await play(place, [.apple: ["Goosebumps"], .tracker: ["Unreleased 1"]])
    expect(notOwned.songs, ["Goosebumps"], "\(place) plays Apple when the library has none")
    expect(notOwned.asked, [.library, .apple], "\(place) never plays the tracker")
}

if failures > 0 { exit(1) }
print("artist song source: ok")
