import Foundation

enum BuildStamp {
    static let commit = Bundle.main.object(forInfoDictionaryKey: "AMRCommit") as? String ?? "unknown"
    static let builtAt = Bundle.main.object(forInfoDictionaryKey: "AMRBuiltAt") as? String ?? "unknown"
    static let text = "Build \(commit) · \(builtAt)"
}
