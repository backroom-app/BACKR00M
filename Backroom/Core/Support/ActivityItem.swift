import Foundation

enum ActivityKind: Sendable, CaseIterable {
    case scan, cache, artwork, saving, library, lyrics, download
}

enum ActivitySubject: Hashable, Sendable {
    case text(String)
    case url(URL)
    case artwork(String)

    var text: String {
        switch self {
        case .text(let text):
            return text
        case .url(let url):
            return url.lastPathComponent
        case .artwork(let path):
            let name = (path as NSString).lastPathComponent
            if let disc = name.range(of: " - Disc ") { return String(name[..<disc.lowerBound]) }
            return (name as NSString).deletingPathExtension
        }
    }
}

struct ActivityItem: Sendable {
    struct Key: Hashable, Sendable {
        let kind: ActivityKind
        let tag: String
        let subject: ActivitySubject
    }

    let key: Key
    var detail: String?
    var count = 1
    var time: Date

    func title(running: Bool) -> String {
        let name = key.subject.text
        switch key.kind {
        case .scan: return (running ? "Scanning " : "Scanned ") + name
        case .cache: return "Loading \(key.tag): \(name)"
        case .artwork: return "Artwork: " + name
        case .saving: return "Saving " + name
        case .library: return name.isEmpty ? "Library: \(key.tag)" : "Library: \(key.tag) \(name)"
        case .lyrics: return "Lyrics: " + name
        case .download: return (running ? "Downloading " : "Downloaded ") + name
        }
    }
}
