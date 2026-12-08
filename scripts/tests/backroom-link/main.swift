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
check(BackroomLink.shortText(long) == "joinbackroom.app/u/D4-tW9nLR…", "short link text under the code: \(BackroomLink.shortText(long))")
check(BackroomLink.shortText(URL(string: "https://joinbackroom.app/u/x")!) == "joinbackroom.app/u/x", "short links are not cut")

if failed > 0 { exit(1) }
print("backroom-link: all passed")
