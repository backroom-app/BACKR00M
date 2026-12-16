import Foundation

enum ModuleServerKeys {
    private static let kept = Locked(ModuleServerHeaders())

    static func keep(_ headers: [String: String], for server: ModuleServer) {
        kept.withLock { $0.keep(headers, for: server) }
    }

    static func headers(for url: URL) -> [String: String]? {
        kept.withLock { $0.headers(for: url) }
    }

    static func holds(_ url: URL) -> Bool {
        headers(for: url) != nil
    }
}
