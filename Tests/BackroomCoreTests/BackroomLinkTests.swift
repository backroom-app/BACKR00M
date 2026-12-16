import Foundation
import Testing
@testable import BackroomCore

struct BackroomLinkTests {
    let me = "0f8fad5b-d9cb-469f-a165-70867728950e"
    let code = "D4-tW9nLRp-hZXCGdyiVDg"
    let songID = "1752214923"

    func id(_ text: String) -> String? { URL(string: text).flatMap(BackroomLink.profileID(from:)) }
    func song(_ text: String) -> String? { URL(string: text).flatMap(BackroomLink.songID(from:)) }

    @Test func profileCodes() {
        #expect(BackroomLink.code(for: me) == code, "a profile code is the account id's 16 bytes in web-safe base64: \(BackroomLink.code(for: me) ?? "nil")")
        #expect(BackroomLink.code(for: "ffffffff-ffff-ffff-ffff-ffffffffffff") == "_____________________w", "web-safe letters, no padding")
        #expect(BackroomLink.code(for: me.uppercased()) == code, "capital letters in the id give the same code")
        #expect(BackroomLink.code(for: "not-an-id") == nil, "no code for something that is not an account id")
        #expect(BackroomLink.profile(me)?.absoluteString == "https://joinbackroom.app/u/\(code)", "profile link")
        #expect(BackroomLink.appProfile(code: code)?.absoluteString == "backroom://u/\(code)", "the web page's Open button link")
        #expect(BackroomLink.appProfile(code: "abc") == nil, "no Open button link for a broken code")

        #expect(BackroomLink.id(fromCode: code) == me, "code reads back to the lowercase id")
        #expect(BackroomLink.id(fromCode: "D4-tW9nLRp-hZXCGdyiVDh") == nil, "a code with stray end bits is refused, so each account has one code")
        #expect(BackroomLink.id(fromCode: "D4+tW9nLRp-hZXCGdyiVDg") == nil, "plain base64 letters are refused")
        #expect(BackroomLink.id(fromCode: String(code.dropLast())) == nil, "short code refused")
        #expect(BackroomLink.id(fromCode: code + "A") == nil, "long code refused")
    }

    @Test func profileLinks() {
        #expect(id("https://joinbackroom.app/u/\(code)") == me, "web link opens the profile")
        #expect(id("https://joinbackroom.app/u/\(code)/") == me, "trailing slash")
        #expect(id("https://joinbackroom.app/u/\(code)?from=qr") == me, "extra query ignored")
        #expect(id("https://www.joinbackroom.app/u/\(code)") == me, "www")
        #expect(id("HTTPS://JoinBackroom.app/u/\(code)") == me, "scheme and host in capitals")
        #expect(id("backroom://u/\(code)") == me, "app link")
        #expect(id("backroom://U/\(code)") == me, "app link folder in capitals")
        #expect(id("http://joinbackroom.app/u/\(code)") == nil, "plain http refused")
        #expect(id("https://joinbackroom.app.evil.example/u/\(code)") == nil, "look-alike host refused")
        #expect(id("https://evil.example/u/\(code)") == nil, "other site refused")
        #expect(id("https://joinbackroom.app/s/\(code)") == nil, "song folder is not a profile")
        #expect(id("https://joinbackroom.app/u/\(code)/more") == nil, "extra folders refused")
        #expect(id("https://joinbackroom.app/u/") == nil, "no code")
        #expect(id("backroom://auth-callback#access_token=x") == nil, "sign-in callback is not a profile")
        #expect(id("backroom:///u/\(code)") == nil, "app link with no folder host refused")
        #expect(BackroomLink.profileID(fromScanned: "  https://joinbackroom.app/u/\(code)\n") == me, "scanned text with spaces")
        #expect(BackroomLink.profileID(fromScanned: "hello") == nil, "scanned plain text")
    }

    @Test func songLinks() {
        #expect(BackroomLink.song(songID)?.absoluteString == "https://joinbackroom.app/s/1752214923", "song link is the catalog number")
        #expect(BackroomLink.appSong(id: songID)?.absoluteString == "backroom://s/1752214923", "the song page's Open button link")
        #expect(BackroomLink.song("") == nil, "no song link without a number")
        #expect(BackroomLink.song("17522x4923") == nil, "letters refused")
        #expect(BackroomLink.song("0175") == nil, "a leading zero is refused, so each song has one link")
        #expect(BackroomLink.song(String(repeating: "9", count: 16)) == nil, "too long refused")
        #expect(BackroomLink.song("١٢٣") == nil, "only plain digits")
        #expect(BackroomLink.appSong(id: "abc") == nil, "no Open button link for a broken number")

        #expect(song("https://joinbackroom.app/s/1752214923") == songID, "web link opens the song")
        #expect(song("https://www.joinbackroom.app/s/1752214923/") == songID, "www and trailing slash")
        #expect(song("HTTPS://JoinBackroom.app/S/1752214923?from=qr") == songID, "capitals and extra query")
        #expect(song("backroom://s/1752214923") == songID, "app link")
        #expect(song("http://joinbackroom.app/s/1752214923") == nil, "plain http refused")
        #expect(song("https://joinbackroom.app.evil.example/s/1752214923") == nil, "look-alike host refused")
        #expect(song("https://joinbackroom.app/u/1752214923") == nil, "profile folder is not a song")
        #expect(song("https://joinbackroom.app/s/1752214923/more") == nil, "extra folders refused")
        #expect(song("https://joinbackroom.app/s/017522") == nil, "leading zero refused")
        #expect(song("https://joinbackroom.app/s/\(code)") == nil, "a profile code is not a song")
        #expect(id("https://joinbackroom.app/s/1752214923") == nil, "a song link is not a profile")
    }

    @Test func linkText() {
        let long = URL(string: "https://joinbackroom.app/u/\(code)")!
        #expect(BackroomLink.text(long) == "joinbackroom.app/u/\(code)", "the link bar shows the whole link: \(BackroomLink.text(long))")
        #expect(BackroomLink.text(URL(string: "https://joinbackroom.app/s/1752214923")!) == "joinbackroom.app/s/1752214923", "whole song link text")
    }
}
