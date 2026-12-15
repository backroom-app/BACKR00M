import Foundation

struct PlayedSource: Codable, Equatable, Sendable {
    enum Kind: Codable, Equatable, Sendable {
        case file
        case module(name: String)
        case upload
        case tracker
        case musicVideo
        case web
    }

    let kind: Kind
    let address: URL

    var label: String {
        switch kind {
        case .file: "File on this iPhone"
        case .module(let name): name
        case .upload: "Create upload"
        case .tracker: "Tracker"
        case .musicVideo: "Music video"
        case .web: address.host ?? "Web"
        }
    }
}

enum PreviewAudio {
    static let longestPreview: TimeInterval = 31
    static let shortestFullSong: TimeInterval = 45

    static func isPreview(_ url: URL) -> Bool {
        guard !url.isFileURL, let host = url.host?.lowercased() else { return false }
        let apple = host.hasSuffix(".mzstatic.com") || host.hasSuffix(".apple.com")
        if apple, url.path.lowercased().contains("audiopreview") { return true }
        if host.hasPrefix("audio-ssl.itunes.apple.com") || host.hasPrefix("audio.itunes.apple.com") { return true }
        return host.hasPrefix("cdns-preview") && host.hasSuffix(".dzcdn.net")
    }

    static func isPreviewLength(_ seconds: TimeInterval?, expected: TimeInterval?) -> Bool {
        guard let seconds, seconds > 0, seconds <= longestPreview else { return false }
        return (expected ?? 0) >= shortestFullSong
    }

    static func mayPlay(_ url: URL, musicVideo: Bool) -> Bool {
        musicVideo || !isPreview(url)
    }
}

struct PreviewRefused: ListenerFacingError, LocalizedError {
    var errorDescription: String? { "Only a 30-second preview was found for this song." }
}
