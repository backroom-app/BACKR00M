import Foundation

/// Whole-file download for range-gated hosts (googlevideo), where a plain GET
/// answers 403 and only CLOSED byte ranges are served (see StreamAssetLoader,
/// which documents these measurements). Closed 512 KB ranges fetched several at
/// a time into a pre-sized temp file, then an atomic move, so a half-written
/// file never reaches `dest`. Parallel because these hosts throttle a single
/// connection: one range at a time paid a full round trip per 512 KB.
///
/// shortcut: a URL the CDN caps to its first MiB answers 403 past it; that
/// throws here and the caller falls back to streaming (the playback path swaps
/// capped links via StreamAssetLoader.servesWholeFile).
enum RangedDownload {
    struct Failure: Error, CustomStringConvertible {
        let description: String
    }

    private static let chunk: Int64 = 512 * 1024
    /// Ranges in flight at once for one file.
    private static let parallel = 4

    /// Positional writer shared by the range tasks.
    private final class Sink: @unchecked Sendable {
        private let handle: FileHandle
        private let lock = Locked<Void>(())
        init(url: URL) throws { handle = try FileHandle(forWritingTo: url) }
        func write(_ data: Data, at offset: Int64) throws {
            try lock.withLock { _ in
                try handle.seek(toOffset: UInt64(offset))
                try handle.write(contentsOf: data)
            }
        }
        func close() { try? handle.close() }
    }

    /// One closed range. Returns the bytes and the file's total length.
    private static func fetch(_ url: URL, _ start: Int64, _ end: Int64) async throws -> (Data, Int64) {
        var request = URLRequest(url: url)
        request.setValue("bytes=\(start)-\(end)", forHTTPHeaderField: "Range")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw Failure(description: "no HTTP response") }
        switch http.statusCode {
        case 206:
            // "bytes 0-524287/3456789"
            guard let range = http.value(forHTTPHeaderField: "Content-Range"),
                  let totalText = range.split(separator: "/").last,
                  let total = Int64(totalText) else {
                throw Failure(description: "206 without a usable Content-Range")
            }
            return (data, total)
        case 200 where start == 0:
            return (data, Int64(data.count)) // the host ignored Range: this is the whole file
        default:
            throw Failure(description: "HTTP \(http.statusCode) at byte \(start)")
        }
    }

    /// One retry: a dropped connection mid-song shouldn't sink the whole file.
    private static func fetchRetrying(_ url: URL, _ start: Int64, _ end: Int64) async throws -> (Data, Int64) {
        do { return try await fetch(url, start, end) } catch {
            try Task.checkCancellation()
            return try await fetch(url, start, end)
        }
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

        // First range alone: it tells us the total length.
        let (first, total) = try await fetchRetrying(url, 0, chunk - 1)
        guard !first.isEmpty, total > 0 else { throw Failure(description: "empty first range") }
        try sink.write(first, at: 0)
        var done = Int64(first.count)
        progress?(min(1, Double(done) / Double(total)))

        if done < total {
            let starts = Array(stride(from: done, to: total, by: Int(chunk)))
            let work: @Sendable (Int64) async throws -> Int64 = { start in
                let end = min(start + chunk - 1, total - 1)
                let (data, _) = try await fetchRetrying(url, start, end)
                guard Int64(data.count) == end - start + 1 else {
                    throw Failure(description: "short range at byte \(start)")
                }
                try sink.write(data, at: start)
                return Int64(data.count)
            }
            try await withThrowingTaskGroup(of: Int64.self) { group in
                var next = starts.makeIterator()
                for _ in 0..<parallel {
                    guard let start = next.next() else { break }
                    group.addTask { try await work(start) }
                }
                while let written = try await group.next() {
                    done += written
                    progress?(min(1, Double(done) / Double(total)))
                    if let start = next.next() { group.addTask { try await work(start) } }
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
