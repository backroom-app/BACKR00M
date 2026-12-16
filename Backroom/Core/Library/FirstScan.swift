import Foundation

struct FirstScan: Sendable {
    private var started = false

    mutating func loaded(scannedOnce: Bool) -> Bool {
        guard !started, !scannedOnce else { return false }
        started = true
        return true
    }
}
