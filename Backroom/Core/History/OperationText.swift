import Foundation

enum OperationText {
    static func songs(_ count: Int) -> String {
        songCount(count).text
    }

    static func songCount(_ count: Int) -> Notice {
        count == 1 ? "1 song" : "\(count) songs"
    }

    static func describe(_ operation: LibraryOperation) -> Notice {
        describe(operation.kind, operation.summary, undoneKind: operation.undoneKind)
    }

    static func describe(_ kind: LibraryOperation.Kind, _ summary: OperationSummary,
                         undoneKind: LibraryOperation.Kind? = nil) -> Notice {
        let name = quoted(summary.playlist)
        switch kind {
        case .baseline:
            return "Started keeping history for \(name: name)"
        case .create:
            return summary.added > 0 ? "Created \(name: name) with \(songCount(summary.added))" : "Created \(name: name)"
        case .delete:
            return "Deleted \(name: name)"
        case .rename:
            return "Renamed \(name: quoted(summary.oldName ?? "")) to \(name: name)"
        case .add:
            return "Added \(songCount(summary.added)) to \(name: name)"
        case .remove:
            return "Removed \(songCount(summary.removed)) from \(name: name)"
        case .reorder:
            return summary.moved == 1 ? "Moved a song in \(name: name)" : "Reordered \(songCount(summary.moved)) in \(name: name)"
        case .move:
            return "Moved \(songCount(summary.added)) to \(name: name)"
        case .edit:
            return "Edited \(name: name)"
        case .restore:
            if let label = summary.label { return "Restored \(name: name) to \(name: label)" }
            return "Restored a previous version of \(name: name)"
        case .undo:
            return "Undid \(undoneVerb(undoneKind)) in \(name: name)"
        }
    }

    static func action(_ operation: LibraryOperation) -> String {
        let summary = operation.summary
        switch operation.kind {
        case .baseline: return "History started"
        case .create: return summary.added > 0 ? "Created with \(songs(summary.added))" : "Created"
        case .delete: return "Deleted"
        case .rename: return "Renamed from \(quoted(summary.oldName ?? ""))"
        case .add: return "Added \(songs(summary.added))"
        case .remove: return "Removed \(songs(summary.removed))"
        case .reorder: return summary.moved == 1 ? "Moved a song" : "Reordered \(songs(summary.moved))"
        case .move:
            guard let other = summary.otherPlaylist else { return "\(songs(summary.added)) moved here" }
            return "\(songs(summary.added)) moved from \(quoted(other))"
        case .edit: return "Edited"
        case .restore: return summary.label.map { "Restored to \($0)" } ?? "Restored an earlier version"
        case .undo:
            switch operation.undoneKind {
            case .remove where summary.added > 0: return "Put back \(songs(summary.added))"
            case .add where summary.removed > 0: return "Took out \(songs(summary.removed))"
            case .move: return "Moved \(songs(max(summary.added, summary.removed))) back"
            default: return "Undid \(undoneVerb(operation.undoneKind))"
            }
        }
    }

    static func undoneNote(_ kind: LibraryOperation.Kind) -> String {
        switch kind {
        case .remove: "Songs put back"
        case .add: "Songs taken out"
        case .move: "Moved back"
        case .rename: "Name changed back"
        case .delete: "Playlist brought back"
        case .create: "Playlist removed"
        case .reorder: "Order put back"
        case .restore, .edit, .undo, .baseline: "Changed back"
        }
    }

    static func counts(_ summary: OperationSummary) -> String? {
        var parts: [String] = []
        if summary.added > 0 { parts.append("+\(summary.added)") }
        if summary.removed > 0 { parts.append("−\(summary.removed)") }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }

    static func detail(_ summary: OperationSummary) -> [String] {
        var lines: [String] = []
        if let old = summary.oldName, old != summary.playlist { lines.append("Name: \(old) → \(summary.playlist)") }
        if let other = summary.otherPlaylist { lines.append("From \(other)") }
        if summary.added > 0 { lines.append("\(songs(summary.added)) added") }
        if summary.removed > 0 { lines.append("\(songs(summary.removed)) removed") }
        if summary.moved > 0 { lines.append("\(songs(summary.moved)) moved") }
        return lines
    }

    private static func undoneVerb(_ kind: LibraryOperation.Kind?) -> Notice {
        switch kind {
        case .create: "creating a playlist"
        case .delete: "deleting a playlist"
        case .rename: "a rename"
        case .add: "an addition"
        case .remove: "a removal"
        case .reorder: "a reorder"
        case .move: "a move"
        case .restore: "a restore"
        case .undo: "an undo"
        case .edit, .baseline, nil: "a change"
        }
    }

    private static func quoted(_ name: String) -> String {
        "“\(name)”"
    }
}
