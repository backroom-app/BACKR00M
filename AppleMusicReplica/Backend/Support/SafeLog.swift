import Foundation

enum SafeLog {
    static func error(_ error: Error) -> String {
        let error = error as NSError
        return "\(error.domain) \(error.code)"
    }
}
