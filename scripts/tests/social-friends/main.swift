import Foundation

var failed = 0
func check(_ ok: Bool, _ what: String) {
    if !ok { failed += 1; print("FAIL: \(what)") }
}

let me = "0f8fad5b-d9cb-469f-a165-70867728950e"
let other = "7c9e6679-7425-40de-944b-e07fc1f90ae7"
let third = "3b241101-e2bb-4255-8caf-4136c566a962"
let fourth = "6ec0bd7f-11c0-43da-975e-2a8ad9ebae0b"
let fifth = "16fd2706-8baf-433b-82eb-8c7fada847da"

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
    SocialFriends.Friendship(requester: third, addressee: me, status: "pending"),
    SocialFriends.Friendship(requester: fourth, addressee: me, status: "accepted"),
]
check(SocialFriends.state(of: other, me: me, in: rows) == .requested, "sent request shows Requested")
check(SocialFriends.state(of: third, me: me, in: rows) == .incoming, "received request shows Accept")
check(SocialFriends.state(of: fourth, me: me, in: rows) == .friends, "accepted is friends")
check(SocialFriends.state(of: fifth, me: me, in: rows) == .none, "no row is Add")
check(SocialFriends.others(me: me, in: rows) == [other, third, fourth], "the other person of each row")

func token(_ claims: String) -> String {
    let body = Data(claims.utf8).base64EncodedString()
        .replacingOccurrences(of: "=", with: "").replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
    return "x.\(body).y"
}
check(SocialFriends.userID(fromAccessToken: token(#"{"sub":"\#(me)","role":"authenticated"}"#)) == me, "user id read from the sign-in token")
check(SocialFriends.userID(fromAccessToken: token(#"{"sub":"\#(me.uppercased())"}"#)) == me, "an upper-case id reads the same")
check(SocialFriends.userID(fromAccessToken: "garbage") == nil, "bad token gives no id")
check(SocialFriends.userID(fromAccessToken: token(#"{"sub":"x&id=neq.y"}"#)) == nil, "a token id that is not an id is refused")
check(SocialFriends.expiry(fromAccessToken: token(#"{"sub":"\#(me)","exp":1765000000}"#)) == Date(timeIntervalSince1970: 1765000000), "sign-in ends when the token says")
check(SocialFriends.expiry(fromAccessToken: token(#"{"sub":"\#(me)","exp":1765000000.5}"#)) == Date(timeIntervalSince1970: 1765000000.5), "a fractional end time reads")
check(SocialFriends.expiry(fromAccessToken: token(#"{"sub":"\#(me)"}"#)) == nil, "a token with no end time gives none")
check(SocialFriends.expiry(fromAccessToken: token(#"{"exp":"soon"}"#)) == nil, "an end time that is not a number gives none")
check(SocialFriends.expiry(fromAccessToken: "a") == nil, "a token that is not a token gives no end time")

let listPath = SocialFriends.profilesPath(ids: [other, "x),id.neq.(y", third]) ?? ""
check(listPath.contains("in.(\(other),\(third))"), "only real ids go into the people list: \(listPath)")
check(!listPath.contains("neq"), "a bad id never reaches the filter")
check(SocialFriends.profilesPath(ids: ["nope"]) == nil, "no real ids means no request")
check((SocialFriends.profilePath(id: "\(other)&select=email") as String?) == nil, "a profile id that is not an id is refused")
check((SocialFriends.profilePath(id: other) as String?)?.contains("id=eq.\(other)") == true, "a real profile id is asked for")
check((SocialFriends.pairPath(me: me, other: "x,addressee.eq.y") as String?) == nil, "a friend id that is not an id is refused")
check(SocialFriends.ownRowPath("listening_now", column: "user_id", me: me) == "rest/v1/listening_now?user_id=eq.\(me)", "your own row is asked for by id")
check(SocialFriends.ownRowPath("profiles", column: "id", me: "x&or=(id.neq.y)") == nil, "your own row is never asked for with a bad id")
check(SocialFriends.acceptPath(from: other, me: me) == "rest/v1/friendships?requester=eq.\(other)&addressee=eq.\(me)", "accepting names the request")
check(SocialFriends.acceptPath(from: "x&status=eq.accepted", me: me) == nil, "accepting a bad id is refused")
check((SocialFriends.pairPath(me: me, other: other) as String?)?.removingPercentEncoding?.contains("and(requester.eq.\(me),addressee.eq.\(other))") == true, "the pair filter names both people")

let person = SocialFriends.Person(id: other, handle: "nora", displayName: nil)
check(person.name == "@nora", "handle shown when there is no name")

let decodedPerson = try? JSONDecoder().decode(SocialFriends.Person.self, from: Data(#"{"id":"x","handle":null,"display_name":"Nora","profile_song":{"title":"Espresso","artist":"Sabrina Carpenter"},"favorites":[]}"#.utf8))
check(decodedPerson?.name == "Nora", "a profile that still has an old profile song reads")
check(decodedPerson?.favorites == [], "favorites read from the backend")
let bare = try? JSONDecoder().decode(SocialFriends.Person.self, from: Data(#"{"id":"x","handle":"n","display_name":null}"#.utf8))
check(bare != nil && bare?.favorites == nil, "a profile with nothing set still reads")
let many = (1...6).map { SocialFriends.Song(title: "t\($0)", artist: "a") }
let change = SocialFriends.profileChange(favorites: many)
check((change["favorites"] as? [[String: String]])?.count == 4, "never more than four favorites sent")
check(change["profile_song"] == nil, "the app never sets a profile song (owner, Dec 11: the favorite four are the profile's songs)")
check(!SocialFriends.baseFields.contains("profile_song"), "the app never asks for a profile song")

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
let savedSettings = try? JSONDecoder().decode([SocialFriends.Settings].self, from: Data(#"[{"friend_requests":false,"who_can_message":"nobody","school_rankings":false}]"#.utf8))
check(savedSettings == [SocialFriends.Settings(friendRequests: false, messagesFromNobody: true, schoolRankings: false)], "saved Social settings read from the backend")
let openSettings = try? JSONDecoder().decode(SocialFriends.Settings.self, from: Data(#"{"friend_requests":true,"who_can_message":"friends","school_rankings":true}"#.utf8))
check(openSettings == SocialFriends.Settings(friendRequests: true, messagesFromNobody: false, schoolRankings: true), "default Social settings read")
let closed = SocialFriends.Settings(friendRequests: false, messagesFromNobody: true, schoolRankings: false).row
check(closed["friend_requests"] as? Bool == false, "friend requests off is sent")
check(closed["who_can_message"] as? String == "nobody", "messages from nobody is sent with the backend's word")
check(closed["school_rankings"] as? Bool == false, "school rankings off is sent")
check(Set(closed.keys) == ["friend_requests", "who_can_message", "school_rankings"], "only the three settings are sent, ghost mode is left alone")
check(SocialFriends.Settings(friendRequests: true, messagesFromNobody: false, schoolRankings: true).row["who_can_message"] as? String == "friends", "messages from friends is sent with the backend's word")
check(SocialFriends.settingsPath(me: me) == "rest/v1/social_settings?select=friend_requests,who_can_message,school_rankings&user_id=eq.\(me)", "your own Social settings are asked for")
check(SocialFriends.settingsPath(me: "x&user_id=neq.y") == nil, "Social settings are never asked for with a bad id")

let listen = try? JSONDecoder().decode([SocialFriends.Listen].self, from: Data(#"[{"user_id":"u","title":"t","artist":"a","started_at":"2026-11-30T12:00:00+00:00"}]"#.utf8))
check(listen?.first?.userID == "u", "friends' listening reads")

let soon = Date(timeIntervalSince1970: 1_800_000_000)
check(SocialFriends.ghostToSend(choice: "untilOff", until: "", now: soon) == SocialFriends.ghostForever, "ghost until turned off is sent at sign-in")
check(SocialFriends.ghostToSend(choice: "hour", until: "1800003600", now: soon) == SocialFriends.stamp(Date(timeIntervalSince1970: 1_800_003_600)), "a timed ghost is sent with the end picked on the phone, not a new one")
check(SocialFriends.ghostToSend(choice: "day", until: "1799999000", now: soon) == nil, "an ended ghost is not sent")
check(SocialFriends.ghostToSend(choice: "hour", until: "", now: soon) == nil, "a timed ghost with no end is not sent")
check(SocialFriends.ghostToSend(choice: "off", until: "", now: soon) == nil, "ghost off sends nothing at sign-in, so another phone's ghost is kept")
check(SocialFriends.ghostToSend(choice: "x", until: "1900000000", now: soon) == nil, "an unknown ghost choice sends nothing")

if failed > 0 { print("\(failed) failed"); exit(1) }
print("social-friends: all passed")
