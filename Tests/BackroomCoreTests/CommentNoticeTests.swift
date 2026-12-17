import Foundation
import Testing
@testable import BackroomCore

struct CommentNoticeTests {
    @Test func oneRowNamesTheLatestPersonAndCountsTheRest() {
        #expect(CommentNoticeText.line(kind: .like, actor: "Maya", others: 199) == "Maya and 199 others liked your comment")
        #expect(CommentNoticeText.line(kind: .like, actor: "Maya", others: 1) == "Maya and 1 other liked your comment")
        #expect(CommentNoticeText.line(kind: .reply, actor: "Maya", others: 0) == "Maya replied to your comment")
        #expect(CommentNoticeText.line(kind: .mention, actor: "Maya", others: 2) == "Maya and 2 others mentioned you in a reply")
    }

    @Test func serverRowsDecode() throws {
        let json = """
        [{"id":7,"kind":"comment_like","comment_id":"c1","song_id":"s1","song_title":"Song","song_artist":"Artist",
          "body":"this should have made the album","actor_handle":"maya","actor_name":null,"others":199,
          "created_at":"2026-12-15T10:00:00+00:00","seen":false},
         {"id":8,"kind":"comment_mention","comment_id":"c2","song_id":"s1","song_title":"Song","song_artist":"Artist",
          "body":null,"actor_handle":null,"actor_name":null,"others":0,"created_at":"2026-12-15T10:00:00+00:00","seen":true}]
        """
        let rows = try JSONDecoder().decode([CommentNotice].self, from: Data(json.utf8))
        #expect(rows[0].line == "maya and 199 others liked your comment")
        #expect(rows[1].kind == .mention && rows[1].actor == "deleted account" && rows[1].seen)
    }
}
