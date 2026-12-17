import Foundation

@MainActor
enum DropUpload {
    static func send(_ picked: [URL], with upload: (URL) async throws -> Void) async -> Notice? {
        var first: Notice?
        var failed = 0
        for url in picked {
            do {
                try await upload(url)
            } catch {
                if let reason = Notice.error(error) {
                    failed += 1
                    if first == nil { first = "\(name: url.lastPathComponent): \(reason)" }
                }
            }
            try? FileManager.default.removeItem(at: url)
        }
        guard let first else { return nil }
        return failed == 1 ? first : "\(failed) files didn't upload. \(first)"
    }
}
