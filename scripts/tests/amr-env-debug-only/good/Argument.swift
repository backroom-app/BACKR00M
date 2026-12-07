import Foundation

func everythingOn() -> Bool {
    #if DEBUG
    if ProcessInfo.processInfo.arguments.contains("-amrLanternAll") { return true }
    #endif
    return false
}
