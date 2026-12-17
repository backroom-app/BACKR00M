import Foundation

enum TrackJump {
    enum Step: Equatable, Sendable {
        case library
        case openThenLookUp
        case byName(String)
        case nothing
    }

    static func album(inLibrary: Bool, storeID: String?) -> Step {
        if inLibrary { return .library }
        return storeID?.isEmpty == false ? .openThenLookUp : .nothing
    }

    static func artist(inLibrary: Bool, storeID: String?, name: String) -> Step {
        if inLibrary { return .library }
        if storeID?.isEmpty == false { return .openThenLookUp }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? .nothing : .byName(trimmed)
    }
}
