import Foundation
import Testing
@testable import BackroomCore

struct CommentWireTests {
    private func item(_ source: TrackSource, isrc: String? = nil) -> MediaItem {
        MediaItem(id: "x", title: "Song", artistName: "Artist", albumTitle: nil, albumArtistName: nil,
                  duration: 200, artworkURL: nil, source: source, isrc: isrc)
    }

    @Test func sourcesAreNamespacedByWhereTheyCameFrom() {
        let stream = URL(string: "https://example.com/a.m4a")!
        #expect(CommentSource.of(item(.catalogTrack(provider: "apple", trackID: "144", streamURL: stream), isrc: " usabc1234567 "))
                == [CommentSource(namespace: "isrc", id: "USABC1234567"), CommentSource(namespace: "apple", id: "144")],
                "a catalog song gives its ISRC and its Apple id")
        #expect(CommentSource.of(item(.moduleTrack(moduleID: "yt music", trackID: "abc"))) == [CommentSource(namespace: "module:yt-music", id: "abc")],
                "two modules using the same id never share a namespace")
        #expect(CommentSource.of(item(.catalogTrack(provider: "Deezer", trackID: "9", streamURL: stream))) == [CommentSource(namespace: "catalog:deezer", id: "9")])
        #expect(CommentSource.of(item(.createTrack(trackID: "t1"))) == [CommentSource(namespace: "backroom", id: "t1")])
        #expect(CommentSource.of(item(.localFile(fileURL: URL(fileURLWithPath: "/a.mp3")))).isEmpty,
                "a local file never ties the discussion to itself")
        #expect(!CommentSource(namespace: "Apple", id: "1").isValid && !CommentSource(namespace: "apple", id: "").isValid,
                "the app refuses what the server's check refuses")
    }

    @Test func timesFollowTheServerRules() {
        #expect(CommentTimeRule.problem(startMs: nil, endMs: nil, recordingKnown: false, lengthMs: nil) == nil, "a general comment needs nothing")
        #expect(CommentTimeRule.problem(startMs: 1000, endMs: nil, recordingKnown: false, lengthMs: nil) == .needsRecording)
        #expect(CommentTimeRule.problem(startMs: 5000, endMs: 4000, recordingKnown: true, lengthMs: nil) == .endBeforeStart)
        #expect(CommentTimeRule.problem(startMs: 5000, endMs: 4999, recordingKnown: true, lengthMs: nil) == .endBeforeStart)
        #expect(CommentTimeRule.problem(startMs: 5000, endMs: 5000, recordingKnown: true, lengthMs: nil) == nil, "a moment can start and end together")
        #expect(CommentTimeRule.problem(startMs: nil, endMs: 4000, recordingKnown: true, lengthMs: nil) == .endBeforeStart)
        #expect(CommentTimeRule.problem(startMs: 1000, endMs: 210_000, recordingKnown: true, lengthMs: 200_000) == .pastEnd)
        #expect(CommentTimeRule.problem(startMs: 0, endMs: 30_000, recordingKnown: true, lengthMs: 200_000) == nil)
        #expect(CommentTimeRule.milliseconds(1.2345) == 1235 && CommentTimeRule.milliseconds(.nan) == nil && CommentTimeRule.milliseconds(-1) == nil)
    }

    @Test func pageRowsDecodeWithCursorAndPlaceholders() throws {
        let json = """
        [{"id":"c1","author_id":null,"handle":null,"display_name":null,"body":"","recording_id":null,"start_ms":null,
          "end_ms":null,"status":"deleted","like_count":0,"reply_count":2,"liked":false,"is_friend":false,"is_mine":false,
          "edited":false,"created_at":"2026-12-15T10:00:00.123+00:00","next_cursor":null},
         {"id":"c2","author_id":"u","handle":"ann","display_name":"Ann","body":"hi","recording_id":"r","start_ms":84000,
          "end_ms":null,"status":"published","like_count":3,"reply_count":0,"liked":true,"is_friend":true,"is_mine":false,
          "edited":true,"created_at":"2026-12-15T10:00:00+00:00","next_cursor":"1|2|c2"}]
        """
        let rows = try JSONDecoder().decode([CommentRow].self, from: Data(json.utf8))
        #expect(rows[0].isDeleted && rows[0].shownName == "deleted account")
        #expect(rows[1].shownName == "ann" && rows[1].nextCursor == "1|2|c2" && rows[1].startMs == 84000 && rows[1].edited)
        let now = try #require(CommentAge.date("2026-12-15T12:00:00+00:00"))
        #expect(abs(CommentAge.hours(since: rows[1].createdAt, now: now) - 2) < 0.001)
        #expect(abs(CommentAge.hours(since: rows[0].createdAt, now: now) - 2) < 0.001, "fractional seconds read too")
        let reply = try JSONDecoder().decode(CommentReplyRow.self, from: Data("""
        {"id":"r1","author_id":"u","handle":"bea","display_name":null,"reply_to_handle":"cal","body":"no way",
         "like_count":0,"liked":false,"is_mine":true,"edited":false,"created_at":"2026-12-15T10:00:00+00:00"}
        """.utf8))
        #expect(reply.shownText == "@cal no way", "a reply to a reply names who it answers")
    }

    @Test func aSongIsPickedOnlyWhenSure() {
        func row(_ song: String, _ length: Int?, sure: Bool = false) -> ResolvedSong {
            ResolvedSong(songID: song, recordingID: song + "r", title: "t", artist: "a", label: nil, lengthMs: length, commentCount: 0, sure: sure)
        }
        #expect(ResolvedSong.best([row("a", 100_000), row("b", 200_000, sure: true)], lengthMs: 100_000)?.songID == "b", "a source match wins")
        #expect(ResolvedSong.best([row("a", 199_000), row("b", 120_000)], lengthMs: 200_000)?.songID == "a", "one close title match links")
        #expect(ResolvedSong.best([row("a", 199_000), row("b", 200_500)], lengthMs: 200_000) == nil, "two songs that fit ask the user")
        #expect(ResolvedSong.best([row("a", 199_000)], lengthMs: nil) == nil, "no length, no guess")
    }

    @Test func theOutboxRetriesWithoutDoubles() throws {
        let post = PendingComment(clientKey: "k1", songID: nil, recordingID: nil, parentID: nil, body: "hi", startMs: nil, endMs: nil,
                                  newSong: .init(title: "Song", artist: "Artist", lengthMs: 200_000, sources: [CommentSource(namespace: "apple", id: "1")]))
        var box = CommentOutbox()
        box.add(post)
        box.add(post)
        #expect(box.pending.count == 1, "a double tap queues one comment")
        #expect(box.finish("k1", status: nil) == .keep && box.pending.first?.tries == 1, "offline keeps it to send again with the same key")
        #expect(box.finish("k1", status: 503) == .keep)
        #expect(box.finish("k1", status: 200) == .sent && box.pending.isEmpty)
        box.add(post)
        #expect(box.finish("k1", status: 400) == .drop && box.pending.isEmpty, "a refused comment is not sent forever")
        box.add(post)
        for _ in 1..<CommentOutbox.maxTries { _ = box.finish("k1", status: nil) }
        #expect(box.finish("k1", status: nil) == .drop && box.pending.isEmpty, "it gives up after a few tries")
        let body = post.rpcBody
        #expect(body["p_client_key"] as? String == "k1" && body["p_song"] is NSNull)
        let song = try #require(body["p_new_song"] as? [String: Any])
        #expect(song["length_ms"] as? Int == 200_000 && (song["sources"] as? [[String: String]])?.first?["namespace"] == "apple")
        #expect(JSONSerialization.isValidJSONObject(body))
    }
}
