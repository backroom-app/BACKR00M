import Foundation

enum ListeningRow {
    static func notes<Note>(live: [Note]?, signedIn: Bool, samplesForSignedIn: Bool, samples: [Note]) -> [Note] {
        guard signedIn else { return samples }
        if let live, !live.isEmpty { return live }
        return samplesForSignedIn ? samples : []
    }

    #if DEBUG
    static let samplesForSignedIn = true
    #else
    static let samplesForSignedIn = false
    #endif
}
