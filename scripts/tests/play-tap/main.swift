import Foundation

enum PlaybackCoordinator { enum RepeatMode: Equatable { case off, all, one } }

var failed = false
@MainActor func check(_ ok: Bool, _ message: String) {
    if !ok { print("FAIL \(message)"); failed = true }
}

typealias Engine = PlaybackRules.Engine
let engines: [Engine] = [.none, .paused, .waiting, .playing]

for engine in engines {
    for starting in [true, false] {
        for pausedByUser in [true, false] {
            let shown = PlaybackRules.showsPlaying(engine: engine, starting: starting, pausedByUser: pausedByUser)
            check(PlaybackRules.tapPlays(engine: engine, starting: starting, pausedByUser: pausedByUser) == !shown,
                  "a tap does not do what the button shows (engine \(engine), starting \(starting), paused by user \(pausedByUser))")
        }
    }
}

check(PlaybackRules.tapPlays(engine: .waiting, starting: true, pausedByUser: true),
      "tapping Play on a song paused while it loads pauses it instead of playing it")
check(PlaybackRules.tapPlays(engine: .waiting, starting: false, pausedByUser: true),
      "tapping Play on a paused song whose stream is still buffering pauses it")
check(!PlaybackRules.showsPlaying(engine: .waiting, starting: false, pausedByUser: true),
      "a song the user paused shows Pause while its stream buffers")
check(PlaybackRules.showsPlaying(engine: .paused, starting: true, pausedByUser: false),
      "a tapped song that is still loading shows Play, so the next tap would play the old one")
check(!PlaybackRules.tapPlays(engine: .paused, starting: true, pausedByUser: false),
      "tapping Pause while a tapped song loads does not stop it")
check(PlaybackRules.tapPlays(engine: .paused, starting: false, pausedByUser: true),
      "tapping Play on a paused song does not play it")
check(!PlaybackRules.tapPlays(engine: .playing, starting: false, pausedByUser: false),
      "tapping Pause on a playing song does not pause it")
check(PlaybackRules.tapPlays(engine: .none, starting: false, pausedByUser: false),
      "tapping Play with no engine yet (a restored song) does not play it")

if failed { exit(1) }
print("play tap: ok")
