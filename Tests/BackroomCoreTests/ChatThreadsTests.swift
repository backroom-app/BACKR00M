import Foundation
import Testing
@testable import BackroomCore

struct ChatThreadsTests {
    let me = "6f9619ff-8b86-d011-b42d-00cf4fc964ff"
    let maya = "7a9619ff-8b86-d011-b42d-00cf4fc964ff"
    let sam = "8b9619ff-8b86-d011-b42d-00cf4fc964ff"
    let now = Date(timeIntervalSince1970: 1_797_328_800)
    var utc: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    func row(_ id: Int, from: String, to: String, body: String? = nil, reaction: String? = nil,
             song: (String, String)? = nil, songID: String? = nil, at: String) -> ChatRow {
        ChatRow(id: id, sender: from, recipient: to, body: body, reaction: reaction,
                songTitle: song?.0, songArtist: song?.1, songID: songID, createdAt: at)
    }

    @Test func serverRowsDecode() throws {
        let json = """
        [{"id":1,"sender":"\(maya)","recipient":"\(me)","body":null,"reaction":null,"song_title":"Saturn",
          "song_artist":"SZA","song_id":"1694344477","created_at":"2026-12-15T09:00:00.5+00:00"}]
        """
        let rows = try JSONDecoder().decode([ChatRow].self, from: Data(json.utf8))
        #expect(rows.first?.songID == "1694344477")
        #expect(rows.first?.songTitle == "Saturn")
    }

    @Test func linesInOrderWithDayHeaders() {
        let rows = [
            row(4, from: me, to: maya, body: "told you", at: "2026-12-15T09:02:00Z"),
            row(1, from: maya, to: me, body: "are you going?", at: "2026-12-14T22:04:00Z"),
            row(2, from: me, to: maya, body: "yes", at: "2026-12-14T22:06:00Z"),
            row(3, from: maya, to: me, song: ("Saturn", "SZA"), songID: "1694344477", at: "2026-12-15T09:00:00Z"),
            row(9, from: sam, to: me, body: "someone else", at: "2026-12-15T09:05:00Z"),
        ]
        let lines = ChatThreads.lines(rows, me: me, with: maya, now: now, calendar: utc)
        #expect(lines.map(\.id) == [1, 2, 3, 4], "oldest first, and only this friend's chat")
        #expect(lines.map(\.fromMe) == [false, true, false, true])
        #expect(lines[0].day == "Yesterday 10:04 PM", "the first line of a chat says its day")
        #expect(lines[1].day == nil, "two minutes later needs no header")
        #expect(lines[2].day == "Today 9:00 AM", "a new day gets its header")
        #expect(lines[3].day == nil)
        #expect(lines[1].time == "10:06 PM")
        #expect(lines[2].kind == .song)
        #expect(lines[2].songID == "1694344477")
        #expect(lines[2].text == "", "a song sent with no words shows only its card")
        #expect(lines[0].kind == .text)
    }

    @Test func gapsAndOlderDays() {
        let rows = [
            row(1, from: maya, to: me, body: "a", at: "2026-12-12T15:00:00Z"),
            row(2, from: maya, to: me, body: "b", at: "2026-12-12T16:30:00Z"),
            row(3, from: maya, to: me, body: "c", at: "2026-11-01T08:00:00Z"),
            row(4, from: maya, to: me, reaction: "🔥", song: ("Saturn", "SZA"), at: "2026-12-15T09:59:00Z"),
            row(5, from: me, to: maya, body: "nice", song: ("Birds", "Billie"), at: "2026-12-15T09:59:30Z"),
        ]
        let lines = ChatThreads.lines(rows, me: me, with: maya, now: now, calendar: utc)
        #expect(lines.map(\.day) == ["Nov 1 8:00 AM", "Sat 3:00 PM", "Sat 4:30 PM", "Today 9:59 AM", nil],
                "an hour apart starts a new header; older than a week names the date")
        #expect(lines[3].kind == .reaction)
        #expect(lines[3].text == "🔥")
        #expect(lines[4].kind == .reply, "words with a song and no catalog number are a reply to a listen")
    }

    @Test func chatListNewestFirst() {
        let rows = [
            row(1, from: maya, to: me, body: "old", at: "2026-12-15T07:00:00Z"),
            row(2, from: me, to: maya, song: ("Saturn", "SZA"), songID: "1", at: "2026-12-15T08:00:00Z"),
            row(3, from: sam, to: me, reaction: "🔥", song: ("Birds", "Billie"), at: "2026-12-14T08:00:00Z"),
        ]
        let list = ChatThreads.summaries(rows, me: me, now: now, calendar: utc)
        #expect(list.map(\.person) == [maya, sam])
        #expect(list.first?.preview == "You sent Saturn")
        #expect(list.first?.time == "2h")
        #expect(list.last?.preview == "Reacted 🔥 to Birds")
        #expect(list.last?.time == "Mon")
        #expect(ChatThreads.people(rows, me: me) == [maya, sam])
    }

    @Test func outgoingMessages() {
        let text = ChatSend.message(to: maya, text: "  hi  ", key: "k1")
        #expect(text?.fields == ["recipient": maya, "body": "hi", "client_key": "k1"])
        #expect(ChatSend.message(to: maya, text: "   ", key: "k") == nil, "nothing to send")
        #expect(ChatSend.message(to: "maya", text: "hi", key: "k") == nil, "sample people have no account")
        let song = ChatSend.message(to: maya, text: "", song: ChatSong(title: "Saturn", artist: "SZA", id: "1694344477"), key: "k2")
        #expect(song?.fields == ["recipient": maya, "song_title": "Saturn", "song_artist": "SZA",
                                 "song_id": "1694344477", "client_key": "k2"])
        let odd = ChatSend.message(to: maya, text: "x", song: ChatSong(title: "Saturn", artist: "SZA", id: "yt:abc"), key: "k3")
        #expect(odd?.fields["song_id"] == nil, "only Apple catalog numbers go out as the song id")
        let long = ChatSend.message(to: maya, text: String(repeating: "e\u{301}", count: 1500), key: "k4")
        #expect(long?.fields["body"]?.unicodeScalars.count == ChatSend.bodyLimit, "words are cut to the server's 2000 code points")
        let key = ChatSend.message(to: maya, text: "x", key: String(repeating: "k", count: 300))
        #expect(key?.fields["client_key"]?.count == 64, "a long key is hashed to fit the server's 100 letters")
        let stamp = ChatSend.reaction(to: maya, stamp: "🔥", song: ChatSong(title: "Saturn", artist: "SZA", id: nil))
        #expect(stamp?.fields == ["recipient": maya, "reaction": "🔥", "song_title": "Saturn", "song_artist": "SZA"])
        #expect(ChatSend.message(to: maya, text: "", song: ChatSong(title: " ", artist: "SZA", id: nil), key: "k") == nil)
    }
}
