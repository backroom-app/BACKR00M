import Foundation
import Testing
@testable import BackroomCore

struct FolderWatchRescanTests {
    @Test func rescans() {
        var watch = MusicFolderWatchSwitch()
        let step1 = watch.turnOn()
        #expect(step1, "the first start at launch turns the watcher on")
        #expect(!watch.rescans(scannedOnce: false), "the first start at launch leaves the first scan to the Library page")
        let step2 = watch.turnOn()
        #expect(!step2, "coming back from Control Center, an alert or Face ID finds the watcher still on, so no rescan")
        #expect(watch.isOn, "the watcher stays on while the app is only inactive")
        let step3 = watch.turnOff()
        #expect(step3, "going to the background turns the watcher off")
        let step4 = watch.turnOff()
        #expect(!step4, "a second stop does nothing")
        let step5 = watch.turnOn()
        #expect(step5, "coming back from the background turns it on again")
        #expect(watch.rescans(scannedOnce: true), "coming back from the background rescans the folder")
        #expect(watch.rescans(scannedOnce: false), "coming back from the background while the first scan still runs rescans once it ends")

        var late = MusicFolderWatchSwitch()
        let step6 = late.turnOn()
        #expect(step6, "a watcher first started after the first scan turns on")
        #expect(late.rescans(scannedOnce: true), "a watcher first started after the first scan rescans what changed before it watched")

        do {
            var trip = MusicFolderWatchSwitch()
            _ = trip.turnOn()
            _ = trip.turnOff()
            var rescans = 0
            for _ in 0..<2 {
                if trip.turnOn(), trip.rescans(scannedOnce: true) { rescans += 1 }
            }
            #expect(rescans == 1, "back from the background, the first start rescans and a second start rescans nothing")
        }
    }
}
