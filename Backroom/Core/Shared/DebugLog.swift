import Foundation

func debugLog(_ format: String, _ args: CVarArg...) {
    #if DEBUG
    withVaList(args) { Foundation.NSLogv(format, $0) }
    #endif
}
