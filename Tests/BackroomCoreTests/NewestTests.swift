import Foundation
import Testing
@testable import BackroomCore

struct NewestTests {
    @Test func theNewestAskCounts() {
        var asks = NewestAnswer()
        let ticket = asks.next()
        #expect(asks.holds(ticket), "an answer to the only ask counts")
    }

    @Test func anOlderAnswerArrivingLateIsDropped() {
        var asks = NewestAnswer()
        let first = asks.next()
        let second = asks.next()
        #expect(!asks.holds(first), "the first song's answer landing after the second tap is thrown away")
        #expect(asks.holds(second))
    }

    @Test func aStopIsANewTurnWithNoAnswerWanted() {
        var asks = NewestAnswer()
        let ticket = asks.next()
        asks.next()
        #expect(!asks.holds(ticket), "after a stop nothing still on its way counts")
        #expect(asks.holds(asks.latest), "an ask that reads the newest ticket after a stop still counts")
    }

    @Test func latestReadsWithoutStartingAnAsk() {
        var asks = NewestAnswer()
        let started = asks.next()
        #expect(asks.latest == started, "reading the newest ticket starts nothing")
        #expect(asks.holds(asks.latest))
    }

    @Test func noTicketNeverCounts() {
        var asks = NewestAnswer()
        _ = asks.next()
        #expect(!asks.holds(nil), "a holder with no ask waiting counts nothing")
    }

    @Test func aTicketFromAnotherCounterNeverCounts() {
        var songs = NewestAnswer()
        var covers = NewestAnswer()
        let song = songs.next()
        _ = covers.next()
        #expect(!covers.holds(song), "a ticket only counts on the counter that gave it")
    }

    @Test func aCopyKeepsCountingTheSameAsks() {
        var asks = NewestAnswer()
        let ticket = asks.next()
        let copy = asks
        #expect(copy.holds(ticket), "a view's state copy still knows its own asks")
    }
}
