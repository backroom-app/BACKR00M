import Foundation

var failed = 0
func check(_ ok: Bool, _ what: String) {
    if !ok { failed += 1; print("FAIL: \(what)") }
}

let me = "aaaa-1"
let other = "bbbb-2"

check(SocialFriends.searchPath(for: "a", me: me) == nil, "one letter does not search")
check(SocialFriends.searchPath(for: "  ", me: me) == nil, "blank does not search")
let path = SocialFriends.searchPath(for: "No(ra), D*", me: me) ?? ""
let decoded = path.removingPercentEncoding ?? ""
check(decoded.contains("handle.ilike.\"*Nora D*\""), "commas, brackets and stars are dropped: \(decoded)")
check(decoded.contains("id=neq.\(me)"), "you never find yourself")
check(SocialFriends.searchPath(for: "a+b", me: me)?.contains("+") == false, "plus never reaches the address unescaped")
check(SocialFriends.cleaned("  maya   o'neil ") == "maya o'neil", "spaces squeezed, apostrophe kept")

let rows = [
    SocialFriends.Friendship(requester: me, addressee: other, status: "pending"),
    SocialFriends.Friendship(requester: "cccc-3", addressee: me, status: "pending"),
    SocialFriends.Friendship(requester: "dddd-4", addressee: me, status: "accepted"),
]
check(SocialFriends.state(of: other, me: me, in: rows) == .requested, "sent request shows Requested")
check(SocialFriends.state(of: "cccc-3", me: me, in: rows) == .incoming, "received request shows Accept")
check(SocialFriends.state(of: "dddd-4", me: me, in: rows) == .friends, "accepted is friends")
check(SocialFriends.state(of: "eeee-5", me: me, in: rows) == .none, "no row is Add")
check(SocialFriends.others(me: me, in: rows) == [other, "cccc-3", "dddd-4"], "the other person of each row")

let claims = #"{"sub":"\#(me)","role":"authenticated"}"#
let body = Data(claims.utf8).base64EncodedString()
    .replacingOccurrences(of: "=", with: "").replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
check(SocialFriends.userID(fromAccessToken: "x.\(body).y") == me, "user id read from the sign-in token")
check(SocialFriends.userID(fromAccessToken: "garbage") == nil, "bad token gives no id")

let person = SocialFriends.Person(id: other, handle: "nora", displayName: nil)
check(person.name == "@nora", "handle shown when there is no name")

let decodedPerson = try? JSONDecoder().decode(SocialFriends.Person.self, from: Data(#"{"id":"x","handle":null,"display_name":"Nora","profile_song":{"title":"Espresso","artist":"Sabrina Carpenter"},"favorites":[]}"#.utf8))
check(decodedPerson?.profileSong?.title == "Espresso", "profile song read from the backend")
check(decodedPerson?.favorites == [], "favorites read from the backend")
let bare = try? JSONDecoder().decode(SocialFriends.Person.self, from: Data(#"{"id":"x","handle":"n","display_name":null}"#.utf8))
check(bare != nil && bare?.profileSong == nil, "a profile with nothing set still reads")
let many = (1...6).map { SocialFriends.Song(title: "t\($0)", artist: "a") }
let change = SocialFriends.profileChange(song: nil, favorites: many)
check((change["favorites"] as? [[String: String]])?.count == 4, "never more than four favorites sent")
check(change["profile_song"] is NSNull, "no profile song clears it")

let base = SocialFriends.date("2026-11-30T12:00:00.123456+00:00")
check(base != nil, "backend time with fractions reads")
check(SocialFriends.date("2026-11-30T12:00:00Z") != nil, "plain time reads")
if let base {
    check(SocialFriends.ago(base, now: base.addingTimeInterval(30)) == "Now", "under a minute is Now")
    check(SocialFriends.ago(base, now: base.addingTimeInterval(14 * 60)) == "14m", "minutes")
    check(SocialFriends.ago(base, now: base.addingTimeInterval(3 * 3600 + 5)) == "3h", "hours")
    check(SocialFriends.ago(base, now: base.addingTimeInterval(2 * 86400)) == "2d", "days")
    check(SocialFriends.ago(base, now: base.addingTimeInterval(-50)) == "Now", "clock skew is Now")
}
let listen = try? JSONDecoder().decode([SocialFriends.Listen].self, from: Data(#"[{"user_id":"u","title":"t","artist":"a","started_at":"2026-11-30T12:00:00+00:00"}]"#.utf8))
check(listen?.first?.userID == "u", "friends' listening reads")

if failed > 0 { print("\(failed) failed"); exit(1) }
print("social-friends: all passed")
