import Foundation
import Testing
@testable import BackroomCore

struct PlayHistoryTests {
    private static let start = Date(timeIntervalSinceReferenceDate: 786_000_000.25)

    private enum Step {
        case record(PlayHistoryEntry)
        case remove(Int)
    }

    private struct Seeded: RandomNumberGenerator {
        var state: UInt64
        mutating func next() -> UInt64 {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return state
        }
    }

    private static func song(_ n: Int, local: Bool = false) -> MediaItem {
        let source: TrackSource = local
            ? .localFile(fileURL: URL(fileURLWithPath: "/var/mobile/Containers/Data/Application/A/Documents/Music/\(n).m4a"))
            : .catalogTrack(provider: "apple", trackID: "t\(n)", streamURL: URL(string: "https://example.com/\(n).m4a")!)
        return MediaItem(id: local ? "local.\(n)" : "apple.\(n)", title: "Song \(n)", artistName: "Artist \(n % 3)",
                         albumTitle: n % 4 == 0 ? nil : "Album \(n % 5)", albumArtistName: nil,
                         duration: n % 6 == 0 ? nil : Double(120 + n), artworkURL: URL(string: "https://example.com/a\(n % 5).jpg"),
                         source: source, trackNumber: n % 7 == 0 ? nil : n)
    }

    private static func play(_ n: Int, at seconds: Double, heard: Double? = nil, completed: Bool? = nil, counted: Bool? = nil) -> PlayHistoryEntry {
        PlayHistoryEntry(id: UUID(), item: song(n, local: n % 2 == 0), playedAt: start.addingTimeInterval(seconds),
                         secondsListened: heard, completed: completed, counted: counted)
    }

    private static func oldStore(_ stored: [PlayHistoryEntry], _ steps: [Step], limit: Int) -> [PlayHistoryEntry] {
        var list = stored
        for step in steps {
            switch step {
            case .record(let entry):
                if let first = list.first, first.item.id == entry.item.id,
                   abs(entry.playedAt.timeIntervalSince(first.playedAt)) < 3.0 {
                    if let seconds = entry.secondsListened, (first.secondsListened ?? 0) < seconds {
                        list[0].secondsListened = seconds
                        list[0].completed = entry.completed ?? first.completed
                        list[0].counted = entry.counted ?? first.counted
                    }
                    continue
                }
                list.insert(entry, at: 0)
                if list.count > limit { list.removeLast(list.count - limit) }
            case .remove(let n):
                let id = song(n, local: n % 2 == 0).id
                list.removeAll { $0.item.id == id }
            }
        }
        return list
    }

    private static func change(_ step: Step) -> PlayHistoryList.Change {
        switch step {
        case .record(let entry): return .record(entry)
        case .remove(let n):
            let id = song(n, local: n % 2 == 0).id
            return .remove { $0.item.id == id }
        }
    }

    @Test func heldPlaysMatchTheOldStore() {
        var random = Seeded(state: 42)
        for round in 0..<300 {
            let limit = [3, 8, 50_000][round % 3]
            let storedCount = Int.random(in: 0...12, using: &random)
            let stored = (0..<storedCount).map { i in
                Self.play(Int.random(in: 0...6, using: &random), at: Double(-1000 - i * 200), heard: Bool.random(using: &random) ? 90 : nil)
            }
            var clock = 0.0
            let steps: [Step] = (0..<Int.random(in: 0...10, using: &random)).map { _ in
                if Int.random(in: 0...5, using: &random) == 0 { return .remove(Int.random(in: 0...6, using: &random)) }
                clock += [0.5, 2.0, 4.0, 200.0][Int.random(in: 0...3, using: &random)]
                let heard: Double? = Bool.random(using: &random) ? Double(Int.random(in: 1...200, using: &random)) : nil
                let completed: Bool? = [true, false, nil][Int.random(in: 0...2, using: &random)]
                let counted: Bool? = heard.map(PlayCount.counts)
                return .record(Self.play(Int.random(in: 0...6, using: &random), at: clock, heard: heard, completed: completed, counted: counted))
            }
            let expected = Self.oldStore(stored, steps, limit: limit)
            let early = Int.random(in: 0...steps.count, using: &random)

            var list = PlayHistoryList(limit: limit)
            #expect(list.isLoaded == false, "a new list waits for the saved history")
            for step in steps.prefix(early) { list.apply(Self.change(step)) }
            #expect(list.isLoaded == false, "plays before the load do not count as loaded")
            let changed = list.land(stored)
            #expect(list.isLoaded, "the list is loaded once the saved history lands")
            if list.entries != stored {
                #expect(changed, "landing says the history needs a save whenever held plays changed it (round \(round))")
            }
            for step in steps.dropFirst(early) { list.apply(Self.change(step)) }
            #expect(list.entries == expected, "plays and removals held during the load give the same history as before (round \(round), \(early) of \(steps.count) early)")
        }
    }

    @Test func playBeforeTheLoad() {
        var list = PlayHistoryList(limit: 50_000)
        let saved = [Self.play(1, at: -600, heard: 100), Self.play(2, at: -900, heard: 100)]
        let early = Self.play(3, at: 0, heard: 30)
        list.apply(.record(early))
        #expect(list.entries.map(\.id) == [early.id], "a play before the load shows at once")
        #expect(list.land(saved) == true, "a play before the load makes the landed history need a save")
        #expect(list.entries.map(\.id) == [early.id] + saved.map(\.id), "a play recorded before the load lands is kept in front of the saved history")
        #expect(list.land([]) == false, "a second landing changes nothing")
        #expect(list.entries.count == 3, "a second landing never replaces the history")
    }

    @Test func removalBeforeTheLoad() {
        var list = PlayHistoryList(limit: 50_000)
        let saved = [Self.play(1, at: -600), Self.play(2, at: -900), Self.play(1, at: -1200)]
        let id = saved[0].item.id
        list.apply(.remove { $0.item.id == id })
        #expect(list.land(saved) == true, "a removal held during the load changes the saved history")
        #expect(list.entries.map(\.id) == [saved[1].id], "a removal made before the load lands still removes saved plays")
    }

    @Test func landingWithNothingHeld() throws {
        var list = PlayHistoryList(limit: 50_000)
        let saved = [Self.play(1, at: -600), Self.play(2, at: -900)]
        #expect(list.land(saved) == false, "landing with nothing held needs no save")
        #expect(list.entries == saved, "landing with nothing held keeps the saved history as it is")
        let again = Self.play(1, at: -598, heard: 200, completed: true)
        #expect(list.apply(.record(again)) == true, "the same song within 3 seconds with more heard time updates the first play")
        try #require(list.entries.count == 2, "the same song within 3 seconds is not a second play")
        #expect(list.entries[0].secondsListened == 200, "the first play takes the longer heard time")
        #expect(list.entries[0].completed == true, "the first play takes the new completed mark")
        #expect(list.apply(.record(Self.play(1, at: -599, heard: 50))) == false, "a shorter repeat within 3 seconds changes nothing")
        #expect(list.apply(.remove { _ in false }) == false, "a removal that matches nothing changes nothing")
    }

    @Test func playCountAndListenClock() {
        #expect(PlayCount.shortest == 10, "a play counts from 10 seconds")
        #expect(PlayCount.counts(9.9) == false, "a play under 10 seconds does not count")
        #expect(PlayCount.counts(10), "a play of 10 seconds counts")
        #expect(PlayCount.counts(45), "a play under half the song counts once it passes 10 seconds")

        var short = ListenClock()
        short.played(to: 4)
        #expect(short.take() == 4, "a play under 10 seconds is still taken, so History lists it")
        #expect(short.take() == nil, "a play is taken once")
        var scrubbed = ListenClock()
        scrubbed.jumped(to: 180)
        #expect(scrubbed.take() == nil, "a song that was never heard is not a play")
        var long = ListenClock()
        for second in 1...30 { long.played(to: Double(second)) }
        #expect(long.take() == 30, "a longer play is taken with its heard time")
    }

    @Test func countedPlays() throws {
        let old = Self.play(1, at: -600, heard: 100)
        let short = Self.play(2, at: -300, heard: 4, counted: false)
        let counted = Self.play(3, at: -200, heard: 12, counted: true)
        #expect(old.isCounted, "plays saved before the 10-second rule still count")
        #expect(short.isCounted == false, "a play saved as under 10 seconds does not count")
        #expect(PlayHistoryList.counted([counted, short, old]).map(\.id) == [counted.id, old.id], "totals take only counted plays, newest first")

        var list = PlayHistoryList(limit: 50_000)
        _ = list.land([old])
        list.apply(.record(short))
        #expect(list.entries.map(\.id) == [short.id, old.id], "a play under 10 seconds is kept in the history")
        #expect(list.apply(.record(Self.play(2, at: -299, heard: 15, counted: true))) == true, "the same play heard longer within 3 seconds updates it")
        try #require(list.entries.count == 2, "growing past 10 seconds is still one play")
        #expect(list.entries[0].isCounted, "a play that grows past 10 seconds counts")
    }

    @Test func jumpSizeDecidesListening() {
        var under = ListenClock(at: 0)
        under.played(to: 19.999)
        #expect(near(under.heard, 19.999, within: 0.0001), "a step just under 20 seconds is listening")

        var exact = ListenClock(at: 0)
        exact.played(to: 20)
        #expect(exact.heard == 0, "a jump of exactly 20 seconds is a seek, not listening")

        var over = ListenClock(at: 0)
        over.played(to: 20.001)
        #expect(over.heard == 0, "a jump just over 20 seconds is a seek, not listening")
    }

    @Test func zeroAndBackwardSteps() {
        var clock = ListenClock(at: 10)
        clock.played(to: 10)
        #expect(clock.heard == 0, "a step of zero adds nothing")
        clock.played(to: 9)
        #expect(clock.heard == 0, "a step backward adds nothing")
        clock.played(to: 11)
        #expect(clock.heard == 2, "listening continues from where the backward step landed")
    }
}
