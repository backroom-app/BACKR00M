import Foundation
import Testing
@testable import BackroomCore

struct FirstScanTests {
    @Test func theLoadStartsTheFirstScanOnce() {
        var first = FirstScan()
        let started = first.loaded(scannedOnce: false)
        let again = first.loaded(scannedOnce: false)
        #expect(started, "the first load starts the file scan with no screen asking")
        #expect(!again, "a second load signal does not start a second first scan")
    }

    @Test func aLibraryAlreadyScannedIsNotScannedAgain() {
        var first = FirstScan()
        let started = first.loaded(scannedOnce: true)
        #expect(!started, "a scan that already ran is not started again by the load")
    }
}
