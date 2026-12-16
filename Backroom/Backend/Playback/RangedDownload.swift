import Foundation
import TrackerKit

/// Whole-file download for range-gated hosts (googlevideo), where a plain GET
/// answers 403 and only CLOSED byte ranges are served (see StreamAssetLoader,
/// which documents these measurements). Closed 512 KB ranges fetched several at
/// a time into a pre-sized temp file, then an atomic move, so a half-written
/// file never reaches `dest`. Parallel because these hosts throttle a single
/// connection: one range at a time paid a full round trip per 512 KB.
enum RangedDownload {
    struct Failure: Error, CustomStringConvertible {
        let description: String
    }

    private struct WholeFile: Error {}

    private static let chunk = URLRequest.rangePiece
    private static let parallel = 4

    private final class Sink: Sendable {
        private let handle: Locked<FileHandle>
        init(url: URL) throws { handle = Locked(try FileHandle(forWritingTo: url)) }
        func write(_ data: Data, at offset: Int64) throws {
            try handle.withLock {
                try $0.seek(toOffset: UInt64(offset))
                try $0.write(contentsOf: data)
            }
        }
        func close() { try? handle.withLock { try $0.close() } }
    }

    private static func fetch(_ url: URL, _ start: Int64, _ end: Int64) async throws -> (Data, Int64) {
        let answer = await BoundedFetch.answer(for: URLRequest(url: url, bytes: start...end), limit: Int(end - start + 1), onlyTooBigRefused: false)
        try Task.checkCancellation()
        guard let status = answer.status else { throw Failure(description: "no HTTP response") }
        guard let data = answer.outcome.data else {
            if status == 200, start == 0 { throw WholeFile() }
            throw Failure(description: "HTTP \(status) at byte \(start) was refused or cut off (pieces stop at \(end - start + 1) bytes)")
        }
        switch status {
        case 206:
            guard let range = answer.contentRange,
                  let totalText = range.split(separator: "/").last,
                  let total = Int64(totalText) else {
                throw Failure(description: "206 without a usable Content-Range")
            }
            return (data, total)
        case 200 where start == 0:
            return (data, Int64(data.count)) // the host ignored Range: this is the whole file
        default:
            throw Failure(description: "HTTP \(status) at byte \(start)")
        }
    }

    private static func fetchRetrying(_ url: URL, _ start: Int64, _ end: Int64) async throws -> (Data, Int64) {
        do { return try await fetch(url, start, end) } catch let whole as WholeFile { throw whole } catch {
            try Task.checkCancellation()
            return try await fetch(url, start, end)
        }
    }

    private static func fetchPiece(_ url: URL, at start: Int64, total: Int64, into sink: Sink) async throws -> Int64 {
        let end = min(start + chunk - 1, total - 1)
        let (data, _) = try await fetchRetrying(url, start, end)
        guard Int64(data.count) == end - start + 1 else {
            throw Failure(description: "short range at byte \(start)")
        }
        try sink.write(data, at: start)
        return Int64(data.count)
    }

    static func download(from url: URL, to dest: URL,
                         progress: (@Sendable (Double) -> Void)? = nil) async throws -> URL {
        let fm = FileManager.default
        let tmp = fm.temporaryDirectory.appendingPathComponent("ranged-\(UUID().uuidString)")
        fm.createFile(atPath: tmp.path, contents: nil)
        let sink = try Sink(url: tmp)
        var finished = false
        defer {
            sink.close()
            if !finished { try? fm.removeItem(at: tmp) }
        }

        let piece: (Data, Int64)
        do { piece = try await fetchRetrying(url, 0, chunk - 1) } catch is WholeFile {
            return try await TrackDownloader.download(from: url, to: dest, progress: progress)
        }
        let (first, total) = piece
        guard !first.isEmpty, total > 0 else { throw Failure(description: "empty first range") }
        switch RangeTotal.verdict(total, most: TrackDownloader.maxDownloadBytes, free: DiskSpace.free()) {
        case .fits: break
        case .tooBig: throw Failure(description: "\(total) bytes is over the download limit")
        case .noRoom: throw CocoaError(.fileWriteOutOfSpace)
        }
        try sink.write(first, at: 0)
        var done = Int64(first.count)
        func report() { progress?(min(1, Double(done) / Double(total))) }
        report()

        try await withThrowingTaskGroup(of: Int64.self) { group in
            var next = stride(from: done, to: total, by: Int(chunk)).makeIterator()
            for _ in 0..<parallel {
                guard let start = next.next() else { break }
                group.addTask { try await fetchPiece(url, at: start, total: total, into: sink) }
            }
            while let written = try await group.next() {
                done += written
                report()
                if let start = next.next() {
                    group.addTask { try await fetchPiece(url, at: start, total: total, into: sink) }
                }
            }
        }
        guard done == total else { throw Failure(description: "size mismatch \(done)/\(total)") }

        sink.close()
        try fm.createDirectory(at: dest.deletingLastPathComponent(), withIntermediateDirectories: true)
        if fm.fileExists(atPath: dest.path) {
            _ = try fm.replaceItemAt(dest, withItemAt: tmp)
        } else {
            try fm.moveItem(at: tmp, to: dest)
        }
        finished = true
        return dest
    }
}

enum SongDownload {
    static func fileExtension(for url: URL) -> String {
        isGated(url) && !ModuleServerKeys.holds(url) ? "m4a" : TrackDownloader.fileExtension(for: url)
    }

    static func file(from url: URL, to dest: URL,
                     progress: (@Sendable (Double) -> Void)? = nil) async throws -> URL {
        NetworkActivity.note(url, "Song downloads")
        if isGated(url) {
            return try await RangedDownload.download(from: url, to: dest, progress: progress)
        }
        return try await TrackDownloader.download(from: url, to: dest, progress: progress)
    }

    private static func isGated(_ url: URL) -> Bool {
        StreamAssetLoader.localURL(for: url) != nil
    }
}
