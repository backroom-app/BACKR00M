import Foundation

enum ModulePins {
    struct Pin: Equatable, Sendable {
        let url: String
        let commit: String
        let sha256: String
        let media: [String]
    }

    static let all: [Pin] = []

    static func pin(for url: String) -> Pin? {
        all.first { $0.url == url }
    }

    static func problem(url: String, sha256: String) -> String? {
        nil
    }

    static func media(for url: String) -> [String] {
        []
    }
}
