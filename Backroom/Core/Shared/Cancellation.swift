import Foundation

extension Error {
    var isCancellation: Bool {
        if self is CancellationError || (self as? URLError)?.code == .cancelled { return true }
        let error = self as NSError
        return error.domain == NSURLErrorDomain && error.code == NSURLErrorCancelled
    }
}
