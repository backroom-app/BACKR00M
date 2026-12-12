import Foundation
import Testing
@testable import BackroomCore

struct NewestByKeyTests {
    @Test func theNewestAskOfAKeyCounts() {
        var asks = NewestAnswerByKey<String>()
        let ticket = asks.next("song")
        #expect(asks.holds(ticket), "an answer to the only ask of a key counts")
    }

    @Test func anOlderAnswerOfTheSameKeyIsDropped() {
        var asks = NewestAnswerByKey<String>()
        let first = asks.next("song")
        let second = asks.next("song")
        #expect(!asks.holds(first), "the older load of the same key landing late is thrown away")
        #expect(asks.holds(second))
    }

    @Test func anAskOfAnotherKeyLeavesThisKeyCounting() {
        var asks = NewestAnswerByKey<String>()
        let song = asks.next("song")
        let cover = asks.next("cover")
        #expect(asks.holds(song), "a load of another key does not stop this one")
        #expect(asks.holds(cover))
        _ = asks.next("cover")
        #expect(asks.holds(song), "a newer ask of another key still leaves this one counting")
        #expect(!asks.holds(cover))
    }

    @Test func aTicketOfOneKeyNeverCountsForAnother() {
        var asks = NewestAnswerByKey<String>()
        let song = asks.next("song")
        let cover = asks.next("cover")
        #expect(asks.latest("cover") == cover)
        #expect(asks.latest("cover") != song, "a ticket carries its own key")
        asks.forget("song")
        #expect(!asks.holds(song), "a ticket of a forgotten key never counts through another key")
        #expect(asks.holds(cover))
    }

    @Test func noTicketNeverCounts() {
        var asks = NewestAnswerByKey<String>()
        _ = asks.next("song")
        #expect(!asks.holds(nil), "a holder with no ask waiting counts nothing")
    }

    @Test func aTicketFromAnotherCounterNeverCounts() {
        var songs = NewestAnswerByKey<String>()
        var covers = NewestAnswerByKey<String>()
        let song = songs.next("a")
        _ = covers.next("a")
        #expect(!covers.holds(song), "a ticket only counts on the counter that gave it, even for the same key and turn")
    }

    @Test func latestReadsWithoutStartingAnAsk() {
        var asks = NewestAnswerByKey<String>()
        #expect(asks.latest("song") == nil, "a key never asked has no newest ticket")
        let started = asks.next("song")
        #expect(asks.latest("song") == started, "reading the newest ticket starts nothing")
        #expect(asks.holds(asks.latest("song")))
        #expect(asks.holds(started))
        #expect(asks.latest("cover") == nil)
    }

    @Test func forgetStopsEveryOldTicketOfTheKey() {
        var asks = NewestAnswerByKey<String>()
        let song = asks.next("song")
        let cover = asks.next("cover")
        asks.forget("song")
        #expect(!asks.holds(song), "a thrown-away key's answer no longer counts")
        #expect(asks.latest("song") == nil)
        #expect(asks.holds(cover), "forgetting one key leaves the others")
    }

    @Test func aKeyAskedAgainAfterForgetNeverMatchesOldTickets() {
        var asks = NewestAnswerByKey<String>()
        let old = asks.next("song")
        asks.forget("song")
        let again = asks.next("song")
        #expect(again != old, "turns are never reused after a forget")
        #expect(!asks.holds(old), "the old load landing after the key came back is thrown away")
        #expect(asks.holds(again))
    }

    @Test func forgettingEveryKeyNeverReusesATurn() {
        var asks = NewestAnswerByKey<String>()
        let old = asks.next("song")
        _ = asks.next("cover")
        asks.forget("song")
        asks.forget("cover")
        let again = asks.next("song")
        #expect(again != old, "one counter for every key keeps going after the last key is forgotten")
        #expect(!asks.holds(old))
    }

    @Test func aCopyKeepsCountingTheSameAsks() {
        var asks = NewestAnswerByKey<Int>()
        let ticket = asks.next(1)
        let copy = asks
        #expect(copy.holds(ticket), "a copy still knows its own asks")
    }
}
