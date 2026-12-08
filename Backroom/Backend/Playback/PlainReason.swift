import Foundation

enum PlainReason {
    static func playFailure(_ error: Error, provider: String?, online: Bool?) -> String {
        if online == false || isOffline(error) { return "You're offline." }
        let why = reason(error)
        guard let provider else { return why }
        return "\(provider) isn't working right now. \(why)"
    }

    static func isOffline(_ error: Error) -> Bool {
        guard let code = (error as? URLError)?.code else { return false }
        return [.notConnectedToInternet, .networkConnectionLost, .dataNotAllowed,
                .internationalRoamingOff].contains(code)
    }

    private static func reason(_ error: Error) -> String {
        if let playback = error as? PlaybackCoordinator.PlaybackError { return playback.reason }
        guard let code = (error as? URLError)?.code else { return "Something went wrong while loading the song." }
        switch code {
        case .timedOut:
            return "It took too long to answer."
        case .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed:
            return "It can't be reached."
        case .badServerResponse, .resourceUnavailable, .fileDoesNotExist:
            return "It sent back an error."
        case .userAuthenticationRequired:
            return "It needs you to sign in again."
        default:
            return "The connection failed."
        }
    }
}
