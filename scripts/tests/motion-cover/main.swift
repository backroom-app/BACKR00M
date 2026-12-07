import Foundation

var failed = false
@MainActor func expect<T: Equatable>(_ actual: T, _ expected: T, _ what: String) {
    if actual != expected { print("FAIL \(what): got \(actual), expected \(expected)"); failed = true }
}

func motion(_ text: String) -> Bool {
    ArtworkLimits.isMotionAddress(URL(string: text))
}
expect(motion("https://mvod.itunes.apple.com/itunes-assets/a/b/master.m3u8"), true, "an https motion cover address is used")
expect(motion("HTTPS://mvod.itunes.apple.com/a/video.mp4"), true, "an upper-case https motion cover address is used")
expect(motion("http://mvod.itunes.apple.com/itunes-assets/a/b/master.m3u8"), false, "a plain http motion cover address is refused")
expect(motion("file:///private/var/mobile/Containers/Data/Application/x/Documents/Favorites.json"), false, "a file motion cover address is refused")
expect(motion("data:video/mp4;base64,AAAAIGZ0eXBpc29t"), false, "a data motion cover address is refused")
expect(motion("ftp://example.com/video.mp4"), false, "an ftp motion cover address is refused")
expect(motion("https:///video.mp4"), false, "an https motion cover address with no host is refused")
expect(ArtworkLimits.isMotionAddress(nil), false, "a missing motion cover address is refused")

let master = URL(string: "https://mvod.itunes.apple.com/itunes-assets/a/b/master.m3u8")!
func line(_ text: String, _ base: URL = master) -> String? {
    ArtworkLimits.playlistAddress(text, relativeTo: base)?.absoluteString
}
expect(line("720/index.m3u8"), "https://mvod.itunes.apple.com/itunes-assets/a/b/720/index.m3u8", "a relative line in an https playlist is used")
expect(line("https://cdn.example.com/x/video.mp4"), "https://cdn.example.com/x/video.mp4", "a full https line is used")
expect(line("//cdn.example.com/x/video.mp4"), "https://cdn.example.com/x/video.mp4", "a scheme-relative line takes the playlist's https")
expect(line("http://cdn.example.com/x/video.mp4"), nil, "a plain http variant, map or piece line is dropped")
expect(line("HTTP://cdn.example.com/x/video.mp4"), nil, "an upper-case plain http line is dropped")
expect(line("720/index.m3u8", URL(string: "http://cdn.example.com/a/master.m3u8")!), nil, "a line in a plain http playlist is dropped")

exit(failed ? 1 : 0)
