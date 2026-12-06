import Foundation

/// A tiny ETag/If-Modified-Since aware HTTP cache with memory + disk persistence.
///
/// Two layers of protection for the upstream services:
/// 1. **Freshness window** — if a copy is younger than `freshness`, it is returned
///    with *no network request at all*.
/// 2. **Conditional revalidation** — otherwise we send `If-None-Match` /
///    `If-Modified-Since`, so an unchanged resource comes back as a bodyless `304`.
///
/// Tracker responses can be several megabytes, so revalidation (rather than
/// re-downloading) is what keeps the app fast and light on the upstream.
actor HTTPCache {
    struct Entry: Sendable {
        var etag: String?
        var lastModified: String?
        var data: Data
        var storedAt: Date
    }

    private let session: URLSession
    private let directory: URL
    private var memory: [String: Entry] = [:]

    init(session: URLSession = .shared) {
        self.session = session
        let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        self.directory = base.appendingPathComponent("TrackerKit", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    /// Fetches `url`, serving from cache while it is younger than `freshness`
    /// and otherwise revalidating with the previously stored validators.
    ///
    /// - Parameters:
    ///   - freshness: Seconds a stored copy is considered usable without any
    ///     network request. `0` means "always revalidate".
    ///   - allowCache: When `false`, bypasses the cache entirely and fetches fresh.
    func data(
        for url: URL,
        headers: [String: String] = [:],
        allowCache: Bool = true,
        freshness: TimeInterval = 0
    ) async throws -> Data {
        let key = url.absoluteString
        let entry = memory[key] ?? loadFromDisk(key)

        if allowCache, freshness > 0, let entry,
           Date().timeIntervalSince(entry.storedAt) < freshness {
            return entry.data
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 60
        request.setValue("application/json, text/csv, text/plain, */*", forHTTPHeaderField: "Accept")
        for (field, value) in headers { request.setValue(value, forHTTPHeaderField: field) }

        if allowCache, let etag = entry?.etag {
            request.setValue(etag, forHTTPHeaderField: "If-None-Match")
        }
        if allowCache, let lastModified = entry?.lastModified {
            request.setValue(lastModified, forHTTPHeaderField: "If-Modified-Since")
        }

        let fetched: (Data, URLResponse)
        do {
            fetched = try await session.data(for: request)
        } catch {
            if allowCache, let entry, !Task.isCancelled { return entry.data }
            throw error
        }
        let (data, response) = fetched
        guard let http = response as? HTTPURLResponse else {
            throw TrackerError.invalidResponse
        }

        switch http.statusCode {
        case 304:
            if let entry {
                // Refresh the timestamp so the freshness window restarts.
                let refreshed = Entry(
                    etag: entry.etag,
                    lastModified: entry.lastModified,
                    data: entry.data,
                    storedAt: Date()
                )
                remember(key, refreshed)
                saveMeta(key, refreshed)
                return entry.data
            }
            // We sent validators but had nothing cached; retry unconditionally.
            return try await self.data(for: url, headers: headers, allowCache: false, freshness: 0)

        case 200..<300:
            let fresh = Entry(
                etag: http.value(forHTTPHeaderField: "ETag"),
                lastModified: http.value(forHTTPHeaderField: "Last-Modified"),
                data: data,
                storedAt: Date()
            )
            remember(key, fresh)
            saveToDisk(key, fresh)
            return data

        default:
            // Serve a stale copy rather than failing outright, when we have one.
            if let entry, http.statusCode >= 500 || http.statusCode == 429 { return entry.data }
            throw TrackerError.httpStatus(http.statusCode)
        }
    }

    /// Drops everything in memory and on disk.
    func removeAll() {
        memory.removeAll()
        try? FileManager.default.removeItem(at: directory)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    // MARK: - Disk

    private func cacheFile(_ key: String, extension ext: String) -> URL {
        directory.appendingPathComponent("\(fnv1a(key)).\(ext)")
    }

    private func loadFromDisk(_ key: String) -> Entry? {
        let bodyURL = cacheFile(key, extension: "body")
        guard let data = try? Data(contentsOf: bodyURL) else { return nil }

        var etag: String?
        var lastModified: String?
        var storedAt = Date.distantPast
        if let metaData = try? Data(contentsOf: cacheFile(key, extension: "meta")),
           let meta = try? JSONSerialization.jsonObject(with: metaData) as? [String: Any] {
            etag = meta["etag"] as? String
            lastModified = meta["lastModified"] as? String
            if let timestamp = meta["storedAt"] as? TimeInterval {
                storedAt = Date(timeIntervalSince1970: timestamp)
            }
        }
        let entry = Entry(etag: etag, lastModified: lastModified, data: data, storedAt: storedAt)
        remember(key, entry)
        return entry
    }

    private func remember(_ key: String, _ entry: Entry) {
        if memory[key] == nil, memory.count >= 4 { memory.removeAll() }
        memory[key] = entry
    }

    private func saveToDisk(_ key: String, _ entry: Entry) {
        do {
            try entry.data.write(to: cacheFile(key, extension: "body"), options: .atomic)
        } catch {
            try? FileManager.default.removeItem(at: cacheFile(key, extension: "body"))
            try? FileManager.default.removeItem(at: cacheFile(key, extension: "meta"))
            return
        }
        saveMeta(key, entry)
    }

    private func saveMeta(_ key: String, _ entry: Entry) {
        var meta: [String: Any] = ["storedAt": entry.storedAt.timeIntervalSince1970]
        if let etag = entry.etag { meta["etag"] = etag }
        if let lastModified = entry.lastModified { meta["lastModified"] = lastModified }
        if let metaData = try? JSONSerialization.data(withJSONObject: meta) {
            try? metaData.write(to: cacheFile(key, extension: "meta"), options: .atomic)
        }
    }

    private func fnv1a(_ string: String) -> String {
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in string.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return String(hash, radix: 16)
    }
}
