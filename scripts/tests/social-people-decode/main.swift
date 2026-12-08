import Foundation

var failed = 0
func check(_ ok: Bool, _ what: String) {
    if !ok { failed += 1; print("FAIL: \(what)") }
}

let rows = #"""
[
 {"id":"a","handle":"nora","display_name":"Nora","profile_song":{"title":"Espresso","artist":"Sabrina Carpenter"},"favorites":[{"title":"Good","artist":"Song"}]},
 {"id":"b","handle":"mal","display_name":"Mallory","profile_song":{"title":7},"favorites":[1,{},{"title":"Kept","artist":"One"}]},
 {"id":"c","handle":null,"display_name":"Empty","profile_song":{},"favorites":{"title":"not a list"}},
 {"id":"d","handle":"half","display_name":null,"profile_song":{"title":"t"},"favorites":"nope"}
]
"""#

let people = try? JSONDecoder().decode([SocialFriends.Person].self, from: Data(rows.utf8))
check(people?.map(\.id) == ["a", "b", "c", "d"], "one person's bad song or favorites never fails the whole list")
check(people?.first?.profileSong?.title == "Espresso", "a good profile song still reads")
check(people?.first?.favorites == [SocialFriends.Song(title: "Good", artist: "Song")], "good favorites still read")
let mallory = people?.first { $0.id == "b" }
check(mallory?.name == "Mallory", "the person with a bad song keeps their name")
check(mallory?.profileSong == nil, "a profile song with a number title reads as no song")
check(mallory?.favorites == [SocialFriends.Song(title: "Kept", artist: "One")], "bad favorites are skipped, good ones kept")
check(people?.first { $0.id == "c" }?.profileSong == nil, "an empty profile song reads as no song")
check(people?.first { $0.id == "c" }?.favorites == nil, "favorites that are not a list read as none")
check(people?.first { $0.id == "d" }?.profileSong == nil, "a song with no artist reads as no song")

let mixed = #"[{"id":"a","handle":"nora"},{"handle":"no id"},7,{"id":5},{"id":"e","display_name":"Eve","favorites":[]}]"#
let listed = try? JSONDecoder().decode(SocialFriends.People.self, from: Data(mixed.utf8))
check(listed?.list.map(\.id) == ["a", "e"], "rows that are not a person are dropped, the rest of the list stays")
check(listed?.list.last?.favorites == [], "an empty favorites list stays empty")
check((try? JSONDecoder().decode(SocialFriends.People.self, from: Data("[]".utf8)))?.list.isEmpty == true, "an empty list reads")
check((try? JSONDecoder().decode(SocialFriends.People.self, from: Data(#"{"message":"x"}"#.utf8))) == nil, "an error answer is still an error")

if failed > 0 { print("\(failed) failed"); exit(1) }
print("social-people-decode: all passed")
