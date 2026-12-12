import Foundation

enum PlaylistHistoryModel {
    struct VersionLine: Equatable, Sendable {
        let title: String
        let line: String
        let delta: Int
        let kind: LibraryOperation.Kind?
    }

    enum Comparison: Equatable, Sendable {
        case current
        case deleted
        case pending
        case same
        case differs
    }

    static let undoNote = "You can undo it right after."
    static let notInPlaylist = "Not in playlist now"

    static func name(revisions: [RevisionHeader], lastLive: RevisionHeader?) -> String {
        revisions.first { !$0.isDeleted }?.name ?? lastLive?.name ?? "Playlist"
    }

    static func isDeleted(_ revisions: [RevisionHeader]) -> Bool {
        revisions.first?.isDeleted == true
    }

    static func showsLoadingRow(versionsLoaded: Bool, revisions: [RevisionHeader]) -> Bool {
        !versionsLoaded && !revisions.isEmpty
    }

    static func snapshotLine(at: Date, songs: Int?) -> String {
        let count = songs.map { OperationText.songs($0) } ?? ""
        return [HistoryText.stamp(at), count].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    static func deletedLine(at: Date) -> String {
        "\(HistoryText.shortDay(at).capitalized) at \(HistoryText.time(at))"
    }

    static func version(_ revision: RevisionHeader, operation: LibraryOperation?, parentCount: Int?,
                        isCurrent: Bool) -> VersionLine {
        let action = operation.map(OperationText.action) ?? "Saved"
        let when = HistoryText.stamp(revision.at)
        return VersionLine(title: isCurrent ? "Current Version" : action,
                           line: [isCurrent ? action : when, OperationText.songs(revision.count)].joined(separator: " · "),
                           delta: parentCount.map { revision.count - $0 } ?? revision.count,
                           kind: operation?.kind)
    }

    static func comparison(isCurrent: Bool, playlistExists: Bool, isSame: Bool?) -> Comparison {
        if isCurrent { return .current }
        if !playlistExists { return .deleted }
        guard let isSame else { return .pending }
        return isSame ? .same : .differs
    }

    static func restoreEffect(_ effect: String?) -> String {
        effect.map { $0 + " " + undoNote } ?? undoNote
    }

    static func versionDetail(_ id: String, comingBack: Set<String>, isCurrent: Bool) -> String? {
        comingBack.contains(id) && !isCurrent ? notInPlaylist : nil
    }

    static func addsBack(_ id: String, comingBack: Set<String>, isCurrent: Bool, playlistExists: Bool) -> Bool {
        comingBack.contains(id) && !isCurrent && playlistExists
    }

    static func unavailable(_ ids: [String], available: Set<String>) -> Int {
        ids.count(where: { !available.contains($0) })
    }

    static func renamedFrom(previous: String, now: String) -> String? {
        previous != now ? previous : nil
    }

    static func playQueue(_ ids: [String], items: [String: MediaItem], available: Set<String>) -> [MediaItem] {
        ids.compactMap { items[$0] }.filter { available.contains($0.id) }
    }
}
