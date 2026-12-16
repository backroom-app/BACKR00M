import Foundation
import Testing
@testable import BackroomCore

struct CleanWordsTests {
    @Test func wordList() {
        for word in ["fuck", "Fucking", "FUCKIN'", "motherfucker", "fuuuuck", "shit", "bullshit", "bitches", "f***", "n***a",
                     "nigga", "niggas", "pussy", "asshole", "damn", "goddamn", "weed", "percs", "glock", "killed", "killin",
                     "shooting", "thot", "hoes", "dickhead", "sex", "shiiit"] {
            #expect(WorkSafeWords.isExplicit(word), "\(word) is explicit")
        }
        for word in ["class", "pass", "assess", "hello", "shoes", "high", "head", "dead", "smoke", "love", "cumulative",
                     "shot", "skill", "glass", "peacock", "scrap", "hell", "die", "body", "***", ""] {
            #expect(WorkSafeWords.isExplicit(word) == false, "\(word) is not explicit")
        }
        #expect(WorkSafeWords.count(in: "Fuck it up, all these bitches in the club") == 2, "two words in a line")
        #expect(WorkSafeWords.kind(of: "nigga") == .slur, "slurs are slurs")
    }

    @Test func plans() {
        let heard = [
            HeardWord(text: "I", start: 1.0, end: 1.1, confidence: 0.9),
            HeardWord(text: "fucking", start: 1.2, end: 1.5, confidence: 0.9),
            HeardWord(text: "love", start: 1.6, end: 1.9, confidence: 0.9),
            HeardWord(text: "shit", start: 1.95, end: 2.0, confidence: 0.8),
        ]
        let plain = CleanPlanner.plan(heard: heard)
        #expect(plain.wordCount == 2, "two heard words")
        #expect(plain.fades == [CleanFade(start: 1.2, end: 1.5), CleanFade(start: 1.95, end: 2.07)], "fades cover each word; short words get a minimum length")
        #expect(plain.unclear == [], "nothing unclear")

        let rap = [
            HeardWord(text: "ride", start: 10.0, end: 10.2, confidence: 0.9),
            HeardWord(text: "with", start: 10.2, end: 10.3, confidence: 0.9),
            HeardWord(text: "my", start: 10.3, end: 10.4, confidence: 0.9),
        ]
        let lyrics = [
            TimedLyricLine(text: "Ride with my n***a, fuck it", start: 10.0, words: [
                HeardWord(text: "Ride", start: 10.0, end: 10.2), HeardWord(text: "with", start: 10.2, end: 10.3),
                HeardWord(text: "my", start: 10.3, end: 10.4), HeardWord(text: "n***a", start: 10.4, end: 10.8),
                HeardWord(text: "fuck", start: 11.0, end: 11.3), HeardWord(text: "it", start: 11.3, end: 11.4),
            ]),
            TimedLyricLine(text: "Bitch I'm on the way", start: 14.0),
            TimedLyricLine(text: "Clean line here", start: 18.0),
        ]
        let fromLyrics = CleanPlanner.plan(heard: rap, lyrics: lyrics, songLength: 30)
        #expect(fromLyrics.fades == [CleanFade(start: 10.4, end: 10.8), CleanFade(start: 11.0, end: 11.3)], "lyric word timings place words the audio missed")
        #expect(fromLyrics.unclear == [14.0], "a line with a listed word and no timing is unclear")
        #expect(fromLyrics.wordCount == 2, "lyric-placed words count")

        let mumble = (0..<4).map { HeardWord(text: "uh", start: 20 + Double($0) * 0.3, end: 20.2 + Double($0) * 0.3, confidence: 0.2) }
        #expect(CleanPlanner.plan(heard: mumble).unclear == [20.0], "mumbled stretch with no lyrics is unclear")

        #expect(CleanPlanner.union([CleanFade(start: 1, end: 2), CleanFade(start: 5, end: 6)], [CleanFade(start: 1.5, end: 2.5), CleanFade(start: 8, end: 9)])
                == [CleanFade(start: 1, end: 2.5), CleanFade(start: 5, end: 6), CleanFade(start: 8, end: 9)], "union keeps every fade and merges overlaps")

        let fades = [CleanFade(start: 1.2, end: 1.5)]
        #expect(CleanPlanner.confirmed(fades, heard: heard), "a fade on a heard explicit word is confirmed")
        let clean = [HeardWord(text: "sunshine", start: 1.2, end: 1.5, confidence: 0.95)]
        #expect(CleanPlanner.confirmed(fades, heard: clean) == false, "a fade on a clearly heard clean word is junk")
        let muddy = [HeardWord(text: "sunshine", start: 1.2, end: 1.5, confidence: 0.3)]
        #expect(CleanPlanner.confirmed(fades, heard: muddy), "a fade where nothing is heard clearly is kept")
    }

    @Test func planEdges() {
        #expect(CleanPlanner.fade(HeardWord(text: "shit", start: 0, end: 0.12)) == CleanFade(start: 0, end: 0.12), "a word exactly the shortest length keeps its own length")
        #expect(CleanPlanner.fade(HeardWord(text: "shit", start: 0, end: 0.05)) == CleanFade(start: 0, end: 0.12), "a word shorter than the shortest length is faded for the shortest length")
        #expect(CleanPlanner.fade(HeardWord(text: "shit", start: 0, end: 0.5)) == CleanFade(start: 0, end: 0.5), "a long word is faded for its own length")

        func mumble(_ count: Int, confidence: Double) -> [HeardWord] {
            (0..<count).map { HeardWord(text: "uh", start: 20 + Double($0) * 0.3, end: 20.2 + Double($0) * 0.3, confidence: confidence) }
        }
        #expect(CleanPlanner.plan(heard: mumble(3, confidence: 0.2)).unclear == [20.0], "three mumbled words in a row are unclear")
        #expect(CleanPlanner.plan(heard: mumble(2, confidence: 0.2)).unclear == [], "two mumbled words in a row are not unclear")
        #expect(CleanPlanner.plan(heard: mumble(3, confidence: 0.35)).unclear == [], "words heard at the unclear line itself are not mumbled")

        let fades = [CleanFade(start: 1.2, end: 1.5)]
        let unrated = [HeardWord(text: "sunshine", start: 1.2, end: 1.5)]
        #expect(CleanPlanner.confirmed(fades, heard: unrated) == false, "a clean word heard with no confidence counts as clearly heard, so the fade is junk")
        let borderline = [HeardWord(text: "sunshine", start: 1.2, end: 1.5, confidence: 0.6)]
        #expect(CleanPlanner.confirmed(fades, heard: borderline) == false, "a clean word heard at exactly the clear line counts as clearly heard")
    }

    @Test func sharedMapFadesJoinOnlyOnHeardWords() {
        let heard = [
            HeardWord(text: "fucking", start: 1.2, end: 1.5, confidence: 0.9),
            HeardWord(text: "sunshine", start: 10.0, end: 10.4, confidence: 0.95),
        ]
        let mine = CleanPlanner.plan(heard: heard)
        let good = [CleanFade(start: 1.2, end: 1.5)]
        let same = CleanPlanner.joined(mine, theirs: good, theirWords: 1, heard: heard)
        #expect(same.agrees, "a map whose fades all land on heard explicit words agrees")
        #expect(same.plan.fades == mine.fades, "an agreeing map adds nothing new")
        let missed = [CleanFade(start: 1.2, end: 1.5), CleanFade(start: 20, end: 20.3)]
        let more = CleanPlanner.joined(mine, theirs: missed, theirWords: 2, heard: heard)
        #expect(more.agrees && more.plan.fades.count == 2 && more.plan.wordCount == 2, "a word this phone heard nothing at is kept from the map")
        let junk = [CleanFade(start: 1.2, end: 1.5), CleanFade(start: 10.0, end: 10.4)]
        let refused = CleanPlanner.joined(mine, theirs: junk, theirWords: 2, heard: heard)
        #expect(refused.agrees == false, "a map with a fade on a clearly heard clean word does not agree, so it gets no vote")
        #expect(refused.plan.fades == mine.fades, "a junk fade from a shared map never joins the clean")
        #expect(refused.plan.wordCount == 1, "a junk fade is not counted as a word")
        let lyricOnly = [HeardWord(text: "sunshine", start: 10.0, end: 10.4, confidence: 0.95), HeardWord(text: "shit", start: 10.1, end: 10.3)]
        #expect(CleanPlanner.joined(mine, theirs: junk, theirWords: 2, heard: heard + lyricOnly).agrees, "an explicit word placed by the synced lyrics confirms the fade")
    }

    @Test func sharedFadesAreOnesTheServerTakes() {
        let long = CleanFade(start: 30, end: 52)
        let pieces = CleanPlanner.shareable([long], offset: 0, lengthMs: 200_000)
        #expect(pieces == [CleanFade(start: 30, end: 40), CleanFade(start: 40, end: 50), CleanFade(start: 50, end: 52)], "a merged fade over 10 s is sent as pieces of at most 10 s, not refused with the whole map")
        let early = CleanPlanner.shareable([CleanFade(start: 0.5, end: 1.2), CleanFade(start: 0.1, end: 0.4)], offset: 0.8, lengthMs: 200_000)
        #expect(early.count == 1 && early[0].start == 0 && abs(early[0].end - 0.4) < 1e-9, "a fade shifted below 0 s starts at 0, one shifted wholly before the start is left out")
        let late = CleanPlanner.shareable([CleanFade(start: 205, end: 215)], offset: 0, lengthMs: 200_000)
        #expect(late.allSatisfy { $0.end <= 210 }, "no fade ends past the song's length plus 10 s")
        let many = (0..<2500).map { CleanFade(start: Double($0) * 0.1, end: Double($0) * 0.1 + 0.05) }
        #expect(CleanPlanner.shareable(many, offset: 0, lengthMs: 300_000).count == 2000, "at most 2000 fades are sent")
    }

    @Test func cleanCopiesOfDeletedSongsGo() {
        let files = ["a": "1.m4a", "a2": "1.m4a", "gone": "2.m4a", "stream": "3.m4a", "goneCopy": "1.m4a"]
        let plan = CleanPrune.plan(files: files, libraryIDs: ["a", "a2", "other"], saved: { $0 == "stream" })
        #expect(plan.droppedIDs == ["gone", "goneCopy"], "a song neither in the library nor saved as a download loses its clean record")
        #expect(plan.droppedFiles == ["2.m4a"], "a clean file is deleted only when no kept song still plays it")
        let empty = CleanPrune.plan(files: files, libraryIDs: [], saved: { _ in false })
        #expect(empty.droppedIDs.isEmpty && empty.droppedFiles.isEmpty, "an empty library (not loaded yet) removes nothing")
    }
}
