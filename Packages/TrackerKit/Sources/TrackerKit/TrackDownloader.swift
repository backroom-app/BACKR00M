import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Reports download progress to `TrackDownloader`.
public final class DownloadProgressDelegate: NSObject, URLSessionTaskDelegate, URLSessionDownloadDelegate, @unchecked Sendable {
    private let onProgress: @Sendable (Int64, Int64) -> Void
    private let byteLimit: Int64

    public init(byteLimit: Int64 = .max, onProgress: @escaping @Sendable (Int64, Int64) -> Void) {
        self.byteLimit = byteLimit
        self.onProgress = onProgress
    }

    public func urlSession(
        _ session: URLSession,
        downloadTask: URLSessionDownloadTask,
        didWriteData bytesWritten: Int64,
        totalBytesWritten: Int64,
        totalBytesExpectedToWrite: Int64
    ) {
        if totalBytesWritten > byteLimit || totalBytesExpectedToWrite > byteLimit {
            downloadTask.cancel()
            return
        }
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

    public static let maxDownloadBytes: Int64 = 4 * 1024 * 1024 * 1024

    /// Downloads `url` to `destination`, creating intermediate directories as needed.
    @discardableResult
    public static func download(
        from url: URL,
        to destination: URL,
        session: URLSession = .shared,
        maxBytes: Int64 = maxDownloadBytes,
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
        let limit = freeBytes().map { min(maxBytes, $0) } ?? maxBytes
        let delegate = DownloadProgressDelegate(byteLimit: limit) { written, total in
            guard let progress, total > 0 else { return }
            progress(Double(written) / Double(total))
        }

        let temporaryURL: URL
        let response: URLResponse
        do {
            (temporaryURL, response) = try await session.download(for: URLRequest(url: url), delegate: delegate)
        } catch let error as URLError where error.code == .cancelled && !Task.isCancelled {
            throw tooLarge(limit: limit, maxBytes: maxBytes)
        }
        defer { try? FileManager.default.removeItem(at: temporaryURL) }
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            let status = (response as? HTTPURLResponse)?.statusCode ?? -1
            throw TrackerError.httpStatus(status)
        }
        if http.mimeType?.lowercased() == "text/html" { throw TrackerError.invalidResponse }
        let size = Int64((try? temporaryURL.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0)
        guard response.expectedContentLength <= limit, size <= limit else {
            throw tooLarge(limit: limit, maxBytes: maxBytes)
        }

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

    private static func tooLarge(limit: Int64, maxBytes: Int64) -> Error {
        limit < maxBytes ? CocoaError(.fileWriteOutOfSpace) : TrackerError.invalidResponse
    }

    private static func freeBytes() -> Int64? {
        #if os(iOS) || os(macOS)
        try? FileManager.default.temporaryDirectory
            .resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
            .volumeAvailableCapacityForImportantUsage
        #else
        nil
        #endif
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
