import Foundation
import Testing
@testable import BackroomCore

struct TrackerLengthTests {
    @Test func lengthsAreSanitized() {
        #expect(TrackerRules.seconds("3:25") == 205, "a tracker length of 3:25 reads as 205 seconds")
        #expect(TrackerRules.seconds("1:02:03") == 3723, "an hour-long tracker length reads in seconds")
        #expect(TrackerRules.seconds("inf") == nil, "a tracker length of inf is dropped")
        #expect(TrackerRules.seconds("nan") == nil, "a tracker length of nan is dropped")
        #expect(TrackerRules.seconds("1e300") == nil, "a huge tracker length is dropped")
        #expect(TrackerRules.seconds("-5") == nil, "a negative tracker length is dropped")
        #expect(TrackerRules.seconds("99999999999:00") == nil, "a tracker length past the longest song is dropped")
        #expect(TrackerRules.isLongEnough("0:05") == false, "a five-second snippet is still too short")
        #expect(TrackerRules.isLongEnough("inf"), "a tracker length that can't be read does not hide the song")
    }
}
