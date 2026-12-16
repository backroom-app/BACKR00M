import Foundation

enum OfflineCopyHint {
    static func shows(_ error: any Error, hasStreams: Bool) -> Bool {
        hasStreams && !(error is ListenerFacingError)
    }
}
