import Foundation

var failed = 0
func check(_ ok: Bool, _ what: String) {
    if !ok { failed += 1; print("FAIL: \(what)") }
}

let me = "0f8fad5b-d9cb-469f-a165-70867728950e"
let code = "D4-tW9nLRp-hZXCGdyiVDg"

check(BackroomLink.code(for: me) == code, "a profile code is the account id's 16 bytes in web-safe base64: \(BackroomLink.code(for: me) ?? "nil")")
check(BackroomLink.code(for: "ffffffff-ffff-ffff-ffff-ffffffffffff") == "_____________________w", "web-safe letters, no padding")
check(BackroomLink.code(for: me.uppercased()) == code, "capital letters in the id give the same code")
check(BackroomLink.code(for: "not-an-id") == nil, "no code for something that is not an account id")
check(BackroomLink.profile(me)?.absoluteString == "https://joinbackroom.app/u/\(code)", "profile link")
check(BackroomLink.appProfile(code: code)?.absoluteString == "backroom://u/\(code)", "the web page's Open button link")
check(BackroomLink.appProfile(code: "abc") == nil, "no Open button link for a broken code")

check(BackroomLink.id(fromCode: code) == me, "code reads back to the lowercase id")
check(BackroomLink.id(fromCode: "D4-tW9nLRp-hZXCGdyiVDh") == nil, "a code with stray end bits is refused, so each account has one code")
check(BackroomLink.id(fromCode: "D4+tW9nLRp-hZXCGdyiVDg") == nil, "plain base64 letters are refused")
check(BackroomLink.id(fromCode: String(code.dropLast())) == nil, "short code refused")
check(BackroomLink.id(fromCode: code + "A") == nil, "long code refused")

func id(_ text: String) -> String? { URL(string: text).flatMap(BackroomLink.profileID(from:)) }
check(id("https://joinbackroom.app/u/\(code)") == me, "web link opens the profile")
check(id("https://joinbackroom.app/u/\(code)/") == me, "trailing slash")
check(id("https://joinbackroom.app/u/\(code)?from=qr") == me, "extra query ignored")
check(id("https://www.joinbackroom.app/u/\(code)") == me, "www")
check(id("HTTPS://JoinBackroom.app/u/\(code)") == me, "scheme and host in capitals")
check(id("backroom://u/\(code)") == me, "app link")
check(id("backroom://U/\(code)") == me, "app link folder in capitals")
check(id("http://joinbackroom.app/u/\(code)") == nil, "plain http refused")
check(id("https://joinbackroom.app.evil.example/u/\(code)") == nil, "look-alike host refused")
check(id("https://evil.example/u/\(code)") == nil, "other site refused")
check(id("https://joinbackroom.app/s/\(code)") == nil, "song folder is not a profile")
check(id("https://joinbackroom.app/u/\(code)/more") == nil, "extra folders refused")
check(id("https://joinbackroom.app/u/") == nil, "no code")
check(id("backroom://auth-callback#access_token=x") == nil, "sign-in callback is not a profile")
check(id("backroom:///u/\(code)") == nil, "app link with no folder host refused")
check(BackroomLink.profileID(fromScanned: "  https://joinbackroom.app/u/\(code)\n") == me, "scanned text with spaces")
check(BackroomLink.profileID(fromScanned: "hello") == nil, "scanned plain text")

let long = URL(string: "https://joinbackroom.app/u/\(code)")!

let songID = "1752214923"
check(BackroomLink.song(songID)?.absoluteString == "https://joinbackroom.app/s/1752214923", "song link is the catalog number")
check(BackroomLink.appSong(id: songID)?.absoluteString == "backroom://s/1752214923", "the song page's Open button link")
check(BackroomLink.song("") == nil, "no song link without a number")
check(BackroomLink.song("17522x4923") == nil, "letters refused")
check(BackroomLink.song("0175") == nil, "a leading zero is refused, so each song has one link")
check(BackroomLink.song(String(repeating: "9", count: 16)) == nil, "too long refused")
check(BackroomLink.song("١٢٣") == nil, "only plain digits")
check(BackroomLink.appSong(id: "abc") == nil, "no Open button link for a broken number")

func song(_ text: String) -> String? { URL(string: text).flatMap(BackroomLink.songID(from:)) }
check(song("https://joinbackroom.app/s/1752214923") == songID, "web link opens the song")
check(song("https://www.joinbackroom.app/s/1752214923/") == songID, "www and trailing slash")
check(song("HTTPS://JoinBackroom.app/S/1752214923?from=qr") == songID, "capitals and extra query")
check(song("backroom://s/1752214923") == songID, "app link")
check(song("http://joinbackroom.app/s/1752214923") == nil, "plain http refused")
check(song("https://joinbackroom.app.evil.example/s/1752214923") == nil, "look-alike host refused")
check(song("https://joinbackroom.app/u/1752214923") == nil, "profile folder is not a song")
check(song("https://joinbackroom.app/s/1752214923/more") == nil, "extra folders refused")
check(song("https://joinbackroom.app/s/017522") == nil, "leading zero refused")
check(song("https://joinbackroom.app/s/\(code)") == nil, "a profile code is not a song")
check(id("https://joinbackroom.app/s/1752214923") == nil, "a song link is not a profile")

check(BackroomLink.text(long) == "joinbackroom.app/u/\(code)", "the link bar shows the whole link: \(BackroomLink.text(long))")
check(BackroomLink.text(URL(string: "https://joinbackroom.app/s/1752214923")!) == "joinbackroom.app/s/1752214923", "whole song link text")

if failed > 0 { exit(1) }
print("backroom-link: all passed")
