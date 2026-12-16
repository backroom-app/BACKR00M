import Foundation

protocol ListenerFacingError: Error {}

struct PlayFailureReport: Equatable, Sendable {
    let notice: Notice
    let waitsForNetwork: Bool
    var opensModules = false
}

enum PlainReason {
    static func report(_ error: any Error, provider: String?, online: Bool?, fromModule: Bool = false) -> PlayFailureReport? {
        guard let notice = playFailure(error, provider: provider, online: online) else { return nil }
        let offline = online == false || isOffline(error)
        return PlayFailureReport(notice: notice, waitsForNetwork: offline, opensModules: fromModule && !offline)
    }

    static func playFailure(_ error: any Error, provider: String?, online: Bool?) -> Notice? {
        if error.isCancellation { return nil }
        if online == false || isOffline(error) { return "You're offline." }
        let why = reason(error)
        guard let provider else { return why }
        return "\(name: provider) isn't working right now. \(why)"
    }

    static func suggestsOfflineCopy(_ error: any Error, hasStreams: Bool) -> Bool {
        hasStreams && !(error is ListenerFacingError)
    }

    static func isOffline(_ error: any Error) -> Bool {
        guard let code = (error as? URLError)?.code else { return false }
        return [.notConnectedToInternet, .networkConnectionLost, .dataNotAllowed,
                .internationalRoamingOff].contains(code)
    }

    private static func reason(_ error: any Error) -> Notice {
        if error is ListenerFacingError { return Notice.error(error) ?? "Something went wrong while loading the song." }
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
