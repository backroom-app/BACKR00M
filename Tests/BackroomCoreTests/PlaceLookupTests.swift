import Foundation
import Testing
@testable import BackroomCore

struct PlaceLookupTests {
    @Test func asksOnTheSecondStatsOpenOnly() {
        #expect(!PlaceLookup.asks(statsOpens: 1, answered: false), "the first Stats open never asks")
        #expect(PlaceLookup.asks(statsOpens: 2, answered: false), "the second Stats open asks")
        #expect(!PlaceLookup.asks(statsOpens: 3, answered: false), "a later open never asks, even unanswered")
        #expect(!PlaceLookup.asks(statsOpens: 2, answered: true), "an answer is never asked again")
        #expect(!PlaceLookup.asks(statsOpens: 0, answered: false), "Stats not opened asks nothing")
    }

    @Test func appleNameOnlyWhileAllowed() {
        #expect(PlaceLookup.name(geocoded: "Parrish", bundled: "Ruskin", allowed: true) == "Parrish", "allowed: Apple's name wins over the nearest bundled town")
        #expect(PlaceLookup.name(geocoded: "Parrish", bundled: "Ruskin", allowed: false) == "Ruskin", "off: only the bundled town")
        #expect(PlaceLookup.name(geocoded: nil, bundled: "Ruskin", allowed: true) == "Ruskin", "a failed lookup falls back to the bundled town")
        #expect(PlaceLookup.name(geocoded: " ", bundled: "Ruskin", allowed: true) == "Ruskin", "a blank lookup falls back to the bundled town")
        #expect(PlaceLookup.name(geocoded: nil, bundled: nil, allowed: true) == nil, "no name at all stays unnamed")
    }

    @Test func cacheKeyIsTheRoundedCoordinate() {
        #expect(PlaceLookup.key(latitude: 27.5891, longitude: -82.4263) == "27.59,-82.43", "rounded to two decimals, about a kilometer")
        #expect(PlaceLookup.key(latitude: 27.5891, longitude: -82.4263) == PlaceLookup.key(latitude: 27.5860, longitude: -82.4251), "nearby fixes share one cached name")
        #expect(PlaceLookup.key(latitude: -0.001, longitude: 0.001) == "0.00,0.00", "no negative zero splits one place into two keys")
    }
}
