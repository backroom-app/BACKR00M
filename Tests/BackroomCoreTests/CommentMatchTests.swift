import Foundation
import Testing
@testable import BackroomCore

struct CommentMatchTests {
    private func row(_ song: String, _ recording: String, _ length: Int?, sure: Bool = false) -> ResolvedSong {
        ResolvedSong(songID: song, recordingID: recording, title: "t", artist: "a", label: nil, lengthMs: length,
                     commentCount: 84, sure: sure)
    }

    private func options(_ match: CommentMatch) -> [CommentMatchOption] {
        guard case .unclear(let options) = match else { return [] }
        return options
    }

    @Test func aSourceMatchIsSureAndNeedsNoPicker() {
        let match = CommentMatch.of([row("a", "a1", 100_000), row("b", "b1", 200_000, sure: true)], lengthMs: 100_000)
        #expect(match == .sure(row("b", "b1", 200_000, sure: true)), "a source match wins over a title match")
        #expect(CommentMatch.of([], lengthMs: 200_000) == .none, "no rows, no picker: the first comment starts the song")
    }

    @Test func aTitleMatchIsNeverPickedForTheUser() {
        let match = CommentMatch.of([row("a", "a1", 199_000)], lengthMs: 200_000)
        #expect(options(match).map(\.id) == ["a1"], "one close title match is offered, not linked")
        #expect(options(match).first?.strength == .strong)
    }

    @Test func strongMatchesComeFirstThenTheClosestLength() {
        let rows = [row("s", "v1", 174_000), row("s", "v3", 228_000), row("s", "v2", 192_500), row("s", "v2", 192_500)]
        let picked = options(CommentMatch.of(rows, lengthMs: 192_000))
        #expect(picked.map(\.id) == ["v2", "v1", "v3"], "closest length first, each recording once")
        #expect(picked.map(\.strength) == [.strong, .possible, .possible], "only a length within 2 s is strong")
        #expect(CommentMatch.of(rows, lengthMs: 192_000).sharedSong == "s", "one song: its general comments can show at once")
        #expect(CommentMatch.of([row("a", "a1", 1), row("b", "b1", 1)], lengthMs: nil).sharedSong == nil)
    }

    @Test func withoutALengthEveryRowIsPossibleInServerOrder() {
        let picked = options(CommentMatch.of([row("a", "a1", 199_000), row("b", "b1", 120_000)], lengthMs: nil))
        #expect(picked.map(\.id) == ["a1", "b1"])
        #expect(picked.allSatisfy { $0.strength == .possible }, "no length, no strong match")
    }

    @Test func aChoiceIsRememberedPerSongFileAndLinksForGood() throws {
        var memory = CommentMatchMemory()
        memory.remember(.linked(row("s", "v2", 192_500).linked), for: "file-1")
        memory.remember(.noMatch, for: "file-2")
        let copy = try JSONDecoder().decode(CommentMatchMemory.self, from: JSONEncoder().encode(memory))
        #expect(copy.choice(for: "file-1") == .linked(row("s", "v2", 192_500, sure: true)), "a linked recording is sure from then on")
        #expect(copy.choice(for: "file-2") == .noMatch, "None of these match is never asked again")
        #expect(copy.choice(for: "file-3") == nil)
        for n in 0..<CommentMatchMemory.limit { memory.remember(.noMatch, for: "more-\(n)") }
        #expect(memory.choice(for: "file-1") == nil && memory.choices.count == CommentMatchMemory.limit, "the oldest answers go first")
    }
}
