import Foundation

func debugLog(_ format: String, _ args: CVarArg...) {
    #if DEBUG
    withVaList(args) { Foundation.NSLogv(format, $0) }
    #endif
}

func debugLog(_ message: @autoclosure () -> String) {
    #if DEBUG
    let text = message()
    withVaList([text as NSString]) { Foundation.NSLogv("%@", $0) }
    #endif
}
