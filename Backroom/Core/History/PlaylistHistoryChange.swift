import Foundation

struct PlaylistHistoryChange: Sendable {
    var targets: [(UUID, PlaylistState?)]
    var kind: LibraryOperation.Kind
    var undoes: UUID? = nil
    var restoredFrom: UUID? = nil
    var label: String? = nil
}
