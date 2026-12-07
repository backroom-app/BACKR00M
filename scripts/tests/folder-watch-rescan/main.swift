import Foundation

var failures = 0
@MainActor func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

var watch = MusicFolderWatchSwitch()
check(watch.turnOn(), "the first start at launch turns the watcher on")
check(!watch.rescans(scannedOnce: false), "the first start at launch leaves the first scan to the Library page")
check(!watch.turnOn(), "coming back from Control Center, an alert or Face ID finds the watcher still on, so no rescan")
check(watch.isOn, "the watcher stays on while the app is only inactive")
check(watch.turnOff(), "going to the background turns the watcher off")
check(!watch.turnOff(), "a second stop does nothing")
check(watch.turnOn(), "coming back from the background turns it on again")
check(watch.rescans(scannedOnce: true), "coming back from the background rescans the folder")
check(watch.rescans(scannedOnce: false), "coming back from the background while the first scan still runs rescans once it ends")

var late = MusicFolderWatchSwitch()
check(late.turnOn(), "a watcher first started after the first scan turns on")
check(late.rescans(scannedOnce: true), "a watcher first started after the first scan rescans what changed before it watched")

do {
    var trip = MusicFolderWatchSwitch()
    _ = trip.turnOn()
    _ = trip.turnOff()
    var rescans = 0
    for _ in 0..<2 {
        if trip.turnOn(), trip.rescans(scannedOnce: true) { rescans += 1 }
    }
    check(rescans == 1, "back from the background, the first start rescans and a second start rescans nothing")
}

if failures > 0 { exit(1) }
print("folder watch rescan: ok")
