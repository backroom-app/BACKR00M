import Foundation
import Testing
@testable import BackroomCore

struct SessionPageTests {
    @Test func numbers() {
        let left = HistoryText.queueLeft(hasCurrent: true, upNext: 12)
        #expect(left.title == "Left in Queue", "songs that were going to play next are titled as left in the queue")
        #expect(left.note == nil, "a queue with songs left has no empty note")
        for word in ["Played", "Saved", "Up Next"] {
            #expect(!(left.title.contains(word)), "the left-in-queue title never says \(word)")
        }
        #expect(HistoryText.queueLeft(hasCurrent: true, upNext: 0).title == "Left in Queue", "the song you stopped in is left in the queue too")
        #expect(HistoryText.queueLeft(hasCurrent: true, upNext: 0).note == nil, "the song you stopped in is not called nothing")
        #expect(HistoryText.queueLeft(hasCurrent: false, upNext: 0).note == "Nothing was left in the queue.", "an empty queue says so")

        let noon = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: Date())!
        let sample = ListeningSession(id: UUID(), startedAt: noon, endedAt: noon.addingTimeInterval(4400), heard: 4330,
                                      queue: (1...12).map { "song\($0)" },
                                      plays: (1...4).map { SessionPlay(id: "song\($0)", at: noon, heard: 200) })
        #expect(HistoryText.numbers(sample, artists: 3).map { "\($0.value) \($0.label)" } == ["72 Minutes", "4 Played", "3 Artists", "12 In Queue"], "a session shows four numbers like Stats: minutes, plays, artists, songs in the queue")
        #expect(HistoryText.duration(4330) == "1 hr 12 min", "the minutes number agrees with the session's listening time")
        #expect(HistoryText.numbers(ListeningSession(id: UUID(), startedAt: noon, endedAt: noon, heard: 20), artists: 0).first?.value == "1", "a short session still shows a minute, like its listening time")
        let sameDay = HistoryText.span(noon, noon.addingTimeInterval(3600))
        #expect(sameDay.hasSuffix(" to \(HistoryText.time(noon.addingTimeInterval(3600)))"), "a session within one day ends with only the end time")
        #expect(sameDay.components(separatedBy: " to ").count == 2, "a session's time span reads start to end")
        let nextDay = noon.addingTimeInterval(86_400)
        #expect(HistoryText.span(noon, nextDay).hasSuffix(" to \(HistoryText.stamp(nextDay))"), "a session past midnight names the end day too")
    }
}
