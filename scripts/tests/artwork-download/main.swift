import Foundation

var failed = false
@MainActor func expect<T: Equatable>(_ actual: T, _ expected: T, _ what: String) {
    if actual != expected { print("FAIL \(what): got \(actual), expected \(expected)"); failed = true }
}

let mb = 1024 * 1024
expect(ArtworkLimits.motionBytes >= 40 * mb, true, "a minute-long 1200-pixel motion cover still downloads")
expect(ArtworkLimits.motionBytes <= 128 * mb, true, "a motion cover download stops by 128 MB")
expect(ArtworkLimits.motionBytes > ArtworkLimits.stillBytes, true, "a motion cover may be bigger than a still cover")
expect(ArtworkLimits.playlistBytes >= 256 * 1024, true, "a playlist of 500 pieces still downloads")
expect(ArtworkLimits.playlistBytes <= 2 * mb, true, "a playlist download stops by 2 MB")

let master = URL(string: "https://mvod.itunes.apple.com/itunes-assets/a/b/master.m3u8")!
func address(_ line: String, _ base: URL = master) -> String? {
    ArtworkLimits.playlistAddress(line, relativeTo: base)?.absoluteString
}
expect(address("720/index.m3u8"), "https://mvod.itunes.apple.com/itunes-assets/a/b/720/index.m3u8", "a relative variant resolves next to the playlist")
expect(address("  P1_720.m3u8 \t"), "https://mvod.itunes.apple.com/itunes-assets/a/b/P1_720.m3u8", "spaces around a playlist line are dropped")
expect(address("/other/video.mp4"), "https://mvod.itunes.apple.com/other/video.mp4", "a root-relative line keeps the playlist's host")
expect(address("https://cdn.example.com/x/video.mp4"), "https://cdn.example.com/x/video.mp4", "a full https line is kept")
expect(address("http://cdn.example.com/x/video.mp4"), "http://cdn.example.com/x/video.mp4", "a full http line is kept")
expect(address("//cdn.example.com/x/video.mp4"), "https://cdn.example.com/x/video.mp4", "a scheme-relative line takes the playlist's https")
expect(address("file:///etc/passwd"), nil, "a file line is dropped")
expect(address("FILE:///private/var/mobile/Containers/Data/Application/x/Documents/Favorites.json"), nil, "an upper-case file line is dropped")
expect(address("data:video/mp4;base64,AAAAIGZ0eXBpc29t"), nil, "a data line is dropped")
expect(address("ftp://example.com/video.mp4"), nil, "an ftp line is dropped")
expect(address("javascript:alert(1)"), nil, "a script line is dropped")
expect(address("#EXT-X-BYTERANGE:1000@0"), nil, "a tag line is not an address")
expect(address(""), nil, "an empty line is not an address")
expect(address("   "), nil, "a blank line is not an address")
expect(address("video.mp4", URL(string: "file:///tmp/master.m3u8")!), nil, "a line read from a file playlist is dropped")

exit(failed ? 1 : 0)
