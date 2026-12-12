import Foundation

@MainActor
enum DropUpload {
    static func send(_ picked: [URL], with upload: (URL) async throws -> Void) async -> String? {
        var failure: String?
        for url in picked {
            do {
                try await upload(url)
            } catch {
                if let text = ErrorNotice.text(error) { failure = "\(url.lastPathComponent): \(text)" }
            }
            try? FileManager.default.removeItem(at: url)
        }
        return failure
    }
}
