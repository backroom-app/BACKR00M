import Foundation

struct LyricFileRead: Sendable, Equatable {
    var lines: [String]?
    var saved: [String]?
    var embeddedKey: String?
    var audio: URL?

    static func read(_ track: MediaItem, pinned: [String]?, saved: @autoclosure () -> Lyrics?) -> LyricFileRead {
        if let pinned { return LyricFileRead(lines: pinned) }
        let copy = saved().flatMap { $0.lines.isEmpty ? nil : $0 }
        guard case .localFile(let url) = track.source else { return LyricFileRead(saved: copy.map(texts)) }
        if let found = sidecar(beside: url, saved: copy) { return LyricFileRead(lines: texts(found)) }
        let stamp = (try? FileManager.default.attributesOfItem(atPath: url.path))?[.modificationDate] as? Date
        return LyricFileRead(saved: copy.map(texts), embeddedKey: "\(track.id)|\(stamp?.timeIntervalSince1970 ?? 0)", audio: url)
    }

    func lines(embedded: [String]?) -> [String]? {
        lines ?? embedded ?? saved
    }

    static func texts(_ sheet: Lyrics) -> [String] {
        sheet.lines.map(\.text)
    }

    static func sidecar(beside audio: URL, saved: Lyrics?) -> Lyrics? {
        let appExport = saved.map(LyricsService.exportLRC)
        if let ttmlText = LyricSidecar.userText(for: audio, type: "ttml", appExport: appExport),
           let parsedTTML = TTMLParser.parse(ttmlText),
           !parsedTTML.lines.isEmpty {
            return parsedTTML
        }
        guard let text = LyricSidecar.userText(for: audio, type: "lrc", appExport: appExport) else { return nil }
        let parsed = LyricsService.parseLRC(text)
        return parsed.lines.isEmpty ? nil : parsed
    }
}

enum TagLyrics: Sendable, Equatable {
    case found(Lyrics)
    case nothing
    case unread

    var sheet: Lyrics? {
        if case .found(let sheet) = self { return sheet }
        return nil
    }

    func canKeep(cancelled: Bool) -> Bool {
        switch self {
        case .found: true
        case .nothing: !cancelled
        case .unread: false
        }
    }
}
