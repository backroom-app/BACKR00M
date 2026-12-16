import Foundation

enum ScrobbleAnswer: Equatable, Sendable {
    case sent(accepted: Int, ignored: Int)
    case retry
    case signedOut
    case rejected

    static let mostAtOnce = 50

    static func of(_ reply: Any?, asked: Int) -> ScrobbleAnswer? {
        guard let fields = reply as? [String: Any] else { return nil }
        if fields["signedOut"] as? Bool == true { return .signedOut }
        if fields["retry"] as? Bool == true { return .retry }
        if fields["rejected"] as? Bool == true { return .rejected }
        guard let accepted = count(fields["accepted"]) else { return nil }
        let ignored = count(fields["ignored"]) ?? 0
        guard accepted + ignored <= asked else { return nil }
        return .sent(accepted: accepted, ignored: ignored)
    }

    static func play(_ item: ScrobbleItem) -> [String: Any] {
        var play: [String: Any] = ["artist": item.artist, "track": item.track, "timestamp": Int(item.timestamp.timeIntervalSince1970)]
        if let album = item.album { play["album"] = album }
        if let albumArtist = item.albumArtist { play["albumArtist"] = albumArtist }
        if let seconds = SongLength.usable(item.duration) { play["duration"] = SongLength.whole(seconds) }
        return play
    }

    static func targets(_ reply: Any?) -> [(id: String, name: String, ready: Bool)] {
        guard let rows = reply as? [[String: Any]] else { return [] }
        var seen = Set<String>()
        return rows.compactMap { row in
            guard let id = row["id"] as? String, ModuleMoves.isSafeID(id), id.count <= 40, seen.insert(id).inserted else { return nil }
            let name = ModuleReview.shownName((row["name"] as? String) ?? id)
            return (id, name, row["ready"] as? Bool == true)
        }
    }

    private static func count(_ raw: Any?) -> Int? {
        let value = (raw as? Int) ?? (raw as? NSNumber)?.intValue ?? (raw as? Double).map { Int($0) }
        guard let value, value >= 0 else { return nil }
        return value
    }
}

enum ModuleHandoff {
    struct Credential: Equatable, Sendable {
        let name: String
        let value: String
        let hosts: [String]
        let signs: Bool
    }

    static func allowed(sourceURL: String, moduleHosts: [String], credentials: [Credential]) -> Bool {
        guard ModuleHostConsent.verified(sourceURL), ModulePins.pin(for: sourceURL) != nil else { return false }
        return credentials.allSatisfy { credential in
            !credential.value.isEmpty && !credential.hosts.isEmpty && credential.hosts.allSatisfy(moduleHosts.contains)
        }
    }
}
