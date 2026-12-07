import Foundation

enum PlaybackCoordinator { enum RepeatMode: Equatable { case off, all, one } }

var failed = false
@MainActor func check(_ ok: Bool, _ what: String) {
    if !ok { print("FAIL \(what)"); failed = true }
}

func oldOrder(active: String, ahead: [String], behind: [String], playing: Bool) -> [String] {
    var ordered: [String] = []
    for k in 0..<max(ahead.count, behind.count) {
        if k < ahead.count { ordered.append(ahead[k]) }
        if k < behind.count { ordered.append(behind[k]) }
    }
    return playing ? ordered + [active] : [active] + ordered
}

for aheadCount in 0...6 {
    for behindCount in 0...6 {
        let ahead = (0..<aheadCount).map { "a\($0)" }
        let behind = (0..<behindCount).map { "b\($0)" }
        for playing in [true, false] {
            let order = PlaybackRules.cacheOrder(active: "now", ahead: ahead, behind: behind, playing: playing)
            let old = oldOrder(active: "now", ahead: ahead, behind: behind, playing: playing)
            check(order.sorted() == old.sorted(), "preloading keeps a different set of songs: \(order) instead of \(old)")
            let songs = order.filter { $0 != "now" }
            check(songs == ahead + behind, "preloading does not fetch every song ahead, in play order, before the ones behind: \(order)")
            check(playing ? order.last == "now" : order.first == "now",
                  "the playing song is not last while it plays (first while paused): \(order)")
        }
    }
}

for wifiOnly in [true, false] {
    for metered in [true, false, nil] as [Bool?] {
        for lowData in [false, nil] as [Bool?] {
            let old = !(wifiOnly && (metered ?? true))
            check(PlaybackRules.mayPreload(wifiOnly: wifiOnly, metered: metered, lowData: lowData) == old,
                  "outside Low Data Mode preloading changed (Wi-Fi only \(wifiOnly), metered \(String(describing: metered)))")
        }
        if wifiOnly {
            check(!PlaybackRules.mayPreload(wifiOnly: true, metered: metered, lowData: true),
                  "Only preload on Wi-Fi still preloads in Low Data Mode (metered \(String(describing: metered)))")
        } else {
            check(PlaybackRules.mayPreload(wifiOnly: false, metered: metered, lowData: true),
                  "Low Data Mode stops preloading with Only preload on Wi-Fi off (metered \(String(describing: metered)))")
        }
    }
}

if failed { exit(1) }
print("preload order: ok")
