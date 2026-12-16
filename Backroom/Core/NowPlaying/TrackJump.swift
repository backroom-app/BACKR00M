import Foundation

enum TrackJump {
    enum Step: Equatable, Sendable {
        case library
        case lookUpThenOpen
        case openThenLookUp
        case byName(String)
        case nothing
    }

    static func album(inLibrary: Bool, storeID: String?) -> Step {
        if inLibrary { return .library }
        return storeID?.isEmpty == false ? .lookUpThenOpen : .nothing
    }

    static func artist(inLibrary: Bool, storeID: String?, name: String) -> Step {
        if inLibrary { return .library }
        return storeID?.isEmpty == false ? .lookUpThenOpen : .nothing
    }
}
