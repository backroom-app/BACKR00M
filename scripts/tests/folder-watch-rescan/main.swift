import Foundation

var failures = 0
@MainActor func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

var watch = MusicFolderWatchSwitch()
check(watch.turnOn(), "the first start at launch turns the watcher on")
check(!watch.turnOn(), "coming back from Control Center, an alert or Face ID finds the watcher still on, so no rescan")
check(watch.isOn, "the watcher stays on while the app is only inactive")
check(watch.turnOff(), "going to the background turns the watcher off")
check(!watch.turnOff(), "a second stop does nothing")
check(watch.turnOn(), "coming back from the background turns it on again, so the folder is rescanned")

if failures > 0 { exit(1) }
print("folder watch rescan: ok")
