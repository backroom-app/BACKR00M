import Foundation

extension PrivateSymbol {
    static func logPresence() {
        #if DEBUG
        for symbol in allCases {
            TouchLog.log("hidden name \(symbol.rawValue) \(symbol.isPresent ? "present" : "absent")")
        }
        #endif
    }
}
