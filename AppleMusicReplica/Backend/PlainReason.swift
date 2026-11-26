import Foundation

enum PlainReason {
    static func playFailure(_ error: Error, provider: String?, online: Bool?) -> String {
        (error as? PlaybackCoordinator.PlaybackError)?.reason ?? error.localizedDescription
    }
}
