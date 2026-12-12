import Foundation
import Testing
@testable import BackroomCore

struct StoreLookupTests {
    @Test func aFreshOrStaleLookupGivesItsValue() {
        #expect(StoreLookup.fresh(3).value == 3)
        #expect(StoreLookup.stale(4).value == 4, "a stale value is still the value in hand")
    }

    @Test func aLookupNotReadyGivesNothing() {
        #expect(StoreLookup<Int>.notReady.value == nil)
    }
}
