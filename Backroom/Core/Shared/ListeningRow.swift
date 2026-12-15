import Foundation

enum ListeningRow {
    static func notes<Note>(live: [Note]?, signedIn: Bool, samplesForSignedIn: Bool, samples: [Note]) -> [Note] {
        guard signedIn, let live, !live.isEmpty else { return samples }
        return live
    }

    #if DEBUG
    static let samplesForSignedIn = true
    #else
    static let samplesForSignedIn = false
    #endif
}
