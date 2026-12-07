import Foundation

var failures: [String] = []

func expect(_ ok: Bool, _ what: String) {
    if !ok { failures.append(what) }
}

expect(AddressCheck.isAppleMusicPage(URL(string: "https://music.apple.com/us/album/x/1440833098")), "an Apple Music album page is refused")
expect(AddressCheck.isAppleMusicPage(URL(string: "HTTPS://MUSIC.APPLE.COM/us/artist/x/1")), "an upper-case Apple Music address is refused")
expect(!AddressCheck.isAppleMusicPage(URL(string: "https://music.apple.com.evil.example/album/1")), "a look-alike host is allowed")
expect(!AddressCheck.isAppleMusicPage(URL(string: "https://music.apple.com@evil.example/album/1")), "a host hidden behind a user name is allowed")
expect(!AddressCheck.isAppleMusicPage(URL(string: "https://evil.example/music.apple.com/album/1")), "another host with the name in its path is allowed")
expect(!AddressCheck.isAppleMusicPage(URL(string: "backroom://auth-callback#access_token=x")), "the app's own address is allowed")
expect(!AddressCheck.isAppleMusicPage(URL(string: "http://music.apple.com/us/album/x/1")), "plain http is allowed")
expect(!AddressCheck.isAppleMusicPage(URL(string: "javascript:alert(1)")), "a script address is allowed")
expect(!AddressCheck.isAppleMusicPage(nil), "no address is allowed")

if failures.isEmpty {
    print("ok: only https music.apple.com pages open as Apple Music links")
} else {
    for failure in failures { print("FAIL \(failure)") }
    exit(1)
}
