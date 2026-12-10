import Foundation

enum OperationText {
    static func songs(_ count: Int) -> String {
        count == 1 ? "1 song" : "\(count) songs"
    }

    static func describe(_ operation: LibraryOperation) -> String {
        describe(operation.kind, operation.summary, undoneKind: operation.undoneKind)
    }

    static func describe(_ kind: LibraryOperation.Kind, _ summary: OperationSummary,
                         undoneKind: LibraryOperation.Kind? = nil) -> String {
        let name = quoted(summary.playlist)
        switch kind {
        case .baseline:
            return "Started keeping history for \(name)"
        case .create:
            return summary.added > 0 ? "Created \(name) with \(songs(summary.added))" : "Created \(name)"
        case .delete:
            return "Deleted \(name)"
        case .rename:
            return "Renamed \(quoted(summary.oldName ?? "")) to \(name)"
        case .add:
            return "Added \(songs(summary.added)) to \(name)"
        case .remove:
            return "Removed \(songs(summary.removed)) from \(name)"
        case .reorder:
            return summary.moved == 1 ? "Moved a song in \(name)" : "Reordered \(songs(summary.moved)) in \(name)"
        case .move:
            return "Moved \(songs(summary.added)) to \(name)"
        case .edit:
            return "Edited \(name)"
        case .restore:
            if let label = summary.label { return "Restored \(name) to \(label)" }
            return "Restored a previous version of \(name)"
        case .undo:
            return "Undid \(undoneVerb(undoneKind)) in \(name)"
        }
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

    private static func undoneVerb(_ kind: LibraryOperation.Kind?) -> String {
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
