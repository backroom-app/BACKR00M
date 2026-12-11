import Foundation

var failed = false
@MainActor func expect<T: Equatable>(_ actual: T, _ expected: T, _ what: String) {
    if actual != expected { print("FAIL \(what): got \(actual), expected \(expected)"); failed = true }
}

let left = HistoryText.queueLeft(hasCurrent: true, upNext: 12)
expect(left.title, "Left in Queue", "songs that were going to play next are titled as left in the queue")
expect(left.note, nil, "a queue with songs left has no empty note")
for word in ["Played", "Saved", "Up Next"] {
    expect(left.title.contains(word), false, "the left-in-queue title never says \(word)")
}
expect(HistoryText.queueLeft(hasCurrent: true, upNext: 0).title, "Left in Queue", "the song you stopped in is left in the queue too")
expect(HistoryText.queueLeft(hasCurrent: true, upNext: 0).note, nil, "the song you stopped in is not called nothing")
expect(HistoryText.queueLeft(hasCurrent: false, upNext: 0).note, "Nothing was left in the queue.", "an empty queue says so")

if failed { exit(1) }
print("session page: ok")
