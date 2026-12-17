import Foundation

enum WebSignIn {
    enum Stop: Equatable, Sendable {
        case google
        case facebook
        case leavesForApp
        case didNotLoad
    }

    private static let pageSchemes: Set<String> = ["http", "https", "about", "blob", "data"]

    static func stop(at url: URL?) -> Stop? {
        guard let url, let scheme = url.scheme?.lowercased() else { return nil }
        guard pageSchemes.contains(scheme) else { return .leavesForApp }
        let host = url.host?.lowercased() ?? ""
        if host == "accounts.google.com" { return .google }
        if host == "facebook.com" || host.hasSuffix(".facebook.com") { return .facebook }
        return nil
    }

    static func trusts(site: WebImportSite, origin: URL?, mainFrame: Bool) -> Bool {
        guard mainFrame, let origin, origin.scheme?.lowercased() == "https",
              let host = origin.host?.lowercased() else { return false }
        return trustedHosts(site).contains { host == $0 || host.hasSuffix("." + $0) }
    }

    private static func trustedHosts(_ site: WebImportSite) -> [String] {
        switch site {
        case .spotify: ["exportify.app", "spotify.com"]
        case .tidal: ["tidal.com"]
        case .soundcloud: ["soundcloud.com"]
        case .deezer: ["deezer.com"]
        case .youtubeMusic: ["youtube.com"]
        case .exportify, .tuneMyMusic: []
        }
    }

    static func failedToLoad(domain: String, code: Int) -> Bool {
        let cancelled = domain == NSURLErrorDomain && code == NSURLErrorCancelled
        let handedToDownload = domain == "WebKitErrorDomain" && code == 102
        return !cancelled && !handedToDownload
    }

    static func notice(_ stop: Stop, site: WebImportSite) -> Notice {
        let instead: Notice = site == .spotify ? "or close this and tap Use Exportify." : "or close this and try again."
        switch stop {
        case .google:
            return "Google doesn't allow signing in inside other apps. Sign in with your email and password (or a code by email) instead, \(instead)"
        case .facebook:
            return "Facebook doesn't allow signing in inside other apps. Sign in with your email and password (or a code by email) instead, \(instead)"
        case .leavesForApp:
            return "The page tried to open another app. Sign in here with your email and password instead, \(instead)"
        case .didNotLoad:
            return "The sign-in page didn't load. Check your connection, \(instead)"
        }
    }
}

extension WebImportSite {
    var before: String {
        switch self {
        case .spotify: "Spotify's own sign-in page opens. Sign in; if Spotify asks, agree to let Exportify (the free tool Backroom signs in through) read your playlists. Backroom then reads your playlists and Liked Songs and shows them here."
        case .youtubeMusic: "YouTube Music's page opens. Sign in; Backroom then reads your playlists and Liked Music and shows them here."
        case .soundcloud: "SoundCloud's page opens. Sign in; Backroom then reads your likes and playlists and shows them here."
        case .tidal: "Tidal's page opens. Sign in; Backroom then reads your favorite tracks and playlists and shows them here."
        case .deezer: "Deezer's page opens. Sign in; Backroom then reads your favorite tracks and playlists and shows them here."
        case .exportify: "Exportify opens. Sign in and tap Export on a playlist; Backroom catches the file and starts the import."
        case .tuneMyMusic: "TuneMyMusic opens. Make an export; Backroom catches the file and adds it to this import."
        }
    }
}
