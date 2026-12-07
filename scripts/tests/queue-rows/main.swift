import Foundation

enum PlaybackCoordinator { enum RepeatMode: Equatable { case off, all, one } }

var failed = false
@MainActor func check(_ ok: Bool, _ what: String) {
    if !ok { print("FAIL \(what)"); failed = true }
}

struct Dice: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
    mutating func roll(_ bound: Int) -> Int {
        Int((next() >> 33) % UInt64(bound))
    }
}

func oldCarried(from old: [String], to new: [String]) -> [Int?] {
    var carried = Array(old.enumerated())
    return new.map { id in
        guard let i = carried.firstIndex(where: { $0.element == id }) else { return nil }
        return carried.remove(at: i).offset
    }
}

var dice = Dice(state: 7)
for round in 0..<3000 {
    let names = 1 + dice.roll(12)
    let old = (0..<dice.roll(30)).map { _ in "s\(dice.roll(names))" }
    var new: [String]
    switch round % 4 {
    case 0: new = Array(old.dropFirst())
    case 1: new = old.shuffled(using: &dice)
    case 2:
        new = old
        if !new.isEmpty { new.remove(at: dice.roll(new.count)) }
    default: new = (0..<dice.roll(30)).map { _ in "s\(dice.roll(names + 3))" }
    }
    let got = PlaybackRules.carriedRows(from: old, to: new)
    let want = oldCarried(from: old, to: new)
    check(got == want, "Up Next rows keep the same row for each song (and each copy of a song twice in the queue) as before: \(old) -> \(new) gave \(got), expected \(want)")
    if failed { break }
}

let big = (0..<20_000).map { "s\($0 % 1500)" }
let start = Date()
let moved = PlaybackRules.carriedRows(from: big, to: Array(big.dropFirst()))
check(moved.first == 1 && moved.last == big.count - 1, "a skip in a 20,000-song queue keeps every later row")
check(Date().timeIntervalSince(start) < 2, "a skip in a 20,000-song queue takes over 2 s to match rows")

check(PlaybackRules.barWindow(position: 0, count: 0).isEmpty, "an empty queue gives the music bar items")
for count in 1...12 {
    for position in -2...(count + 2) {
        let window = PlaybackRules.barWindow(position: position, count: count)
        let at = min(max(position, 0), count - 1)
        check(window.lowerBound >= 0 && window.upperBound <= count, "the music bar window \(window) leaves a queue of \(count)")
        check(window.count <= 5, "the music bar builds \(window.count) items, more than the song and two on each side")
        for step in -2...2 where (0..<count).contains(at + step) {
            check(window.contains(at + step), "the music bar window \(window) at \(position) of \(count) misses the song \(step) away")
        }
    }
}

if failed { exit(1) }
print("queue rows: ok")
