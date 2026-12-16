import Foundation

enum LyricReload: Equatable, Sendable {
    case ready
    case looking
    case found
    case none

    static func after(sheets: Int, unreachable: Bool) -> LyricReload {
        sheets > 0 ? .found : .none
    }

    var symbol: String {
        switch self {
        case .ready, .looking: "arrow.clockwise"
        case .found: "checkmark"
        case .none: "xmark"
        }
    }

    var settles: Bool { self == .found || self == .none }

    var label: String {
        switch self {
        case .ready, .looking: "Try different lyrics"
        case .found: "Found lyrics"
        case .none: "No lyrics found"
        }
    }

    static func shows<Sheet>(_ sheet: Sheet?, heldFor holder: String?, current: String?) -> Sheet? {
        guard let holder, holder == current else { return nil }
        return sheet
    }
}
