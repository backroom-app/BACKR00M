import Foundation

@MainActor
enum DropUpload {
    static func send(_ picked: [URL], with upload: (URL) async throws -> Void) async -> Notice? {
        var failure: Notice?
        for url in picked {
            do {
                try await upload(url)
            } catch {
                if let reason = Notice.error(error) { failure = "\(name: url.lastPathComponent): \(reason)" }
            }
            try? FileManager.default.removeItem(at: url)
        }
        return failure
    }
}
