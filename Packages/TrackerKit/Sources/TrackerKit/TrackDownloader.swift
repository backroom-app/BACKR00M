import Foundation

/// Reports download progress to `TrackDownloader`.
public final class DownloadProgressDelegate: NSObject, URLSessionTaskDelegate, URLSessionDownloadDelegate, @unchecked Sendable {
    private let onProgress: @Sendable (Int64, Int64) -> Void

    public init(onProgress: @escaping @Sendable (Int64, Int64) -> Void) {
        self.onProgress = onProgress
    }

    public func urlSession(
        _ session: URLSession,
        downloadTask: URLSessionDownloadTask,
        didWriteData bytesWritten: Int64,
        totalBytesWritten: Int64,
        totalBytesExpectedToWrite: Int64
    ) {
        onProgress(totalBytesWritten, totalBytesExpectedToWrite)
    }

    public func urlSession(
        _ session: URLSession,
        downloadTask: URLSessionDownloadTask,
        didFinishDownloadingTo location: URL
    ) {
        // The async `download(for:delegate:)` call hands us the temp URL; nothing to do here.
    }
}

/// Downloads resolved track URLs to disk with optional progress reporting.
public enum TrackDownloader {

    private static let audioExtensions: Set<String> = [
        "mp3", "m4a", "ogg", "wav", "flac", "opus", "aac", "weba", "webm",
    ]

    /// Downloads `url` to `destination`, creating intermediate directories as needed.
    @discardableResult
    public static func download(
        from url: URL,
        to destination: URL,
        session: URLSession = .shared,
        progress: (@Sendable (Double) -> Void)? = nil
    ) async throws -> URL {
        if url.isFileURL {
            try FileManager.default.createDirectory(
                at: destination.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            if url.standardizedFileURL != destination.standardizedFileURL {
                let copy = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
                defer { try? FileManager.default.removeItem(at: copy) }
                try FileManager.default.copyItem(at: url, to: copy)
                if FileManager.default.fileExists(atPath: destination.path) {
                    _ = try FileManager.default.replaceItemAt(destination, withItemAt: copy)
                } else {
                    try FileManager.default.moveItem(at: copy, to: destination)
                }
            }
            progress?(1)
            return destination
        }
        let delegate: DownloadProgressDelegate? = progress.map { handler in
            DownloadProgressDelegate { written, total in
                guard total > 0 else { return }
                handler(Double(written) / Double(total))
            }
        }

        let (temporaryURL, response) = try await session.download(for: URLRequest(url: url), delegate: delegate)
        defer { try? FileManager.default.removeItem(at: temporaryURL) }
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            let status = (response as? HTTPURLResponse)?.statusCode ?? -1
            throw TrackerError.httpStatus(status)
        }
        if http.mimeType?.lowercased() == "text/html" { throw TrackerError.invalidResponse }

        try FileManager.default.createDirectory(
            at: destination.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        // Swap, never delete-then-move: a failed move after a remove would
        // destroy the working copy (re-downloading to repair must not be
        // able to delete the playable file).
        if FileManager.default.fileExists(atPath: destination.path) {
            _ = try FileManager.default.replaceItemAt(destination, withItemAt: temporaryURL)
        } else {
            try FileManager.default.moveItem(at: temporaryURL, to: destination)
        }
        return destination
    }

    /// Best-effort file extension for a resolved URL / content type.
    public static func fileExtension(for url: URL, contentType: String? = nil) -> String {
        if let contentType {
            if contentType.contains("audio/mpeg") || contentType.contains("audio/mp3") { return "mp3" }
            if contentType.contains("audio/mp4") || contentType.contains("audio/m4a") { return "m4a" }
            if contentType.contains("audio/ogg") { return contentType.contains("opus") ? "opus" : "ogg" }
            if contentType.contains("audio/wav") { return "wav" }
            if contentType.contains("audio/flac") { return "flac" }
        }
        let ext = url.pathExtension.lowercased()
        return audioExtensions.contains(ext) ? ext : "mp3"
    }

    /// A sanitized filename for a track, e.g. `"10 in a Benz.mp3"`.
    public static func suggestedFilename(for track: V3Track, fileExtension ext: String = "mp3") -> String {
        let base = track.name.title.isEmpty ? "track" : track.name.title
        let invalid = CharacterSet(charactersIn: "/\\:*?\"<>|")
        let cleaned = base.components(separatedBy: invalid).joined()
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return "\(cleaned.isEmpty ? "track" : cleaned).\(ext)"
    }
}
