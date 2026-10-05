import AVFoundation
import Foundation

/// Owns the folder side of the local library: walking the music folder,
/// parsing audio tags via AVFoundation, running the incremental scan
/// (re-parse only new/changed files, write results to DatabaseStore), the
/// Files-app folder seeding, and file import. Reading tags is never guessed
/// from filenames — metadata comes from each file's own tags.
enum LibraryScanner {
    enum ImportError: Error {
        case unsupportedFormat(String)
        case copyFailed
        case unreadable(String)
    }

    static let supportedExtensions: Set<String> = [
        "mp3", "m4a", "aac", "wav", "flac", "aiff", "aif", "caf",
    ]

    /// One concurrent parse result from the scan worker pool (see
    /// scanIncremental) — path of the audio file + the parsed track (nil when
    /// a file failed to read; it's skipped, not fatal).
    private struct TrackParseResult: Sendable {
        let path: String
        let track: MediaItem?
    }

    /// What Files shows as the app's music folder (the Documents root).
    private static var folder: URL { DatabaseStore.folder }

    /// Where swipe-deleted songs go: Documents/Archive, next to (not inside)
    /// the user's music. Created on demand by `archiveFile(at:)`.
    static var archiveFolder: URL {
        folder.appendingPathComponent("Archive", isDirectory: true)
    }

    /// Moves an audio file into Archive (creating it on first use),
    /// uniquifying the name on collision. Returns the new location.
    /// Throws on create/move failure — the caller keeps the row in that case.
    static func archiveFile(at url: URL) throws -> URL {
        try FileManager.default.createDirectory(
            at: archiveFolder, withIntermediateDirectories: true)
        let stem = url.deletingPathExtension().lastPathComponent
        let ext = url.pathExtension
        var dest = archiveFolder.appendingPathComponent(url.lastPathComponent)
        var n = 2
        while FileManager.default.fileExists(atPath: dest.path) {
            dest = archiveFolder.appendingPathComponent("\(stem) \(n).\(ext)")
            n += 1
        }
        try FileManager.default.moveItem(at: url, to: dest)
        return dest
    }

    // MARK: - Incremental scan

    /// Recursively rescans the folder, but only parses audio files that are
    /// new or whose modification time changed since the database wrote them.
    /// Rewrites the database when anything changed. Called in the background
    /// after the cached library is already on screen.
    ///
    /// `onProgress` is invoked (in small batches, as rows finish parsing) so
    /// the caller can show a library that grows as it's discovered instead of
    /// a blank grid until the last file lands — Apple-style progressive
    /// loading on a first scan or a big folder drop. Batching keeps the UI
    /// updates coarse enough not to stutter.
    static func scanIncremental(
        onProgress: @MainActor @Sendable ([MediaItem]) async -> Void = { _ in }
    ) async -> [MediaItem] {
        ensureVisibleFolder()

        // Synchronous enumerator pass (DirectoryEnumerator is unusable inside
        // async functions under Swift 6), then reuse/parse off the main
        // thread.
        let urls = audioFiles(in: folder)
        let oldEntries = DatabaseStore.loadEntries()

        // Modification times for the folder's current files (one stat each),
        // then a pure diff — which rows to drop (file gone) and which files to
        // parse (new, mtime-changed, or written by an older parser). The diff
        // itself is `planScan`, kept free of I/O so the rules are testable.
        var modifiedTimes: [String: TimeInterval] = [:]
        for url in urls { modifiedTimes[url.path] = modificationDate(of: url) }
        let plan = planScan(urls: urls, modifiedTimes: modifiedTimes, oldEntries: oldEntries)

        var changed = false
        var byPath: [String: DatabaseStore.StoredEntry] = oldEntries

        // 1) Drop database rows whose file no longer exists.
        for path in plan.removedPaths {
            byPath.removeValue(forKey: path)
            changed = true
        }

        // 2) Parse only new or modified files — CONCURRENTLY with a bounded
        // worker pool, so even a full re-parse (first launch after a wipe,
        // parser-version bump, repaired DB) finishes in seconds instead of
        // minutes. Untouched files skip without a single AVFoundation read.
        let toParse = plan.toParse
        let parsed: [String: MediaItem] = await withTaskGroup(
            of: TrackParseResult.self,
            returning: [String: MediaItem].self
        ) { group in
            var results: [String: MediaItem] = [:]
            var iterator = toParse.makeIterator()
            let workers = min(max(1, toParse.count), 6)
            for _ in 0..<workers {
                guard let next = iterator.next() else { break }
                let url = next, path = url.path
                group.addTask {
                    let track = try? await track(for: url,
                                                 fallbackTitle: url.deletingPathExtension().lastPathComponent)
                    return TrackParseResult(path: path, track: track)
                }
            }
            var ready: [MediaItem] = []
            let batch = 8 // rows per progress callback
            while let result = await group.next() {
                if let track = result.track {
                    results[result.path] = track
                    ready.append(track)
                    if ready.count >= batch {
                        await onProgress(ready)
                        ready.removeAll(keepingCapacity: true)
                    }
                }
                if let next = iterator.next() {
                    let url = next, path = url.path
                    group.addTask {
                        let track = try? await track(for: url,
                                                     fallbackTitle: url.deletingPathExtension().lastPathComponent)
                        return TrackParseResult(path: path, track: track)
                    }
                }
            }
            if !ready.isEmpty { await onProgress(ready) }
            return results
        }
        for (path, track) in parsed {
            byPath[path] = DatabaseStore.StoredEntry(modified: modifiedTimes[path] ?? 0,
                                                     item: track,
                                                     version: DatabaseStore.databaseVersion)
            changed = true
        }

        // 3) Album artwork: one shared cover per (album, disc). Freshly
        // parsed art is authoritative, rows are collapsed onto each disc's
        // chosen cover (user assignment, or the cover most of its songs
        // carry), and the Registry/choices files are refreshed.
        if ArtworkStore.reconcileArtwork(&byPath) {
            changed = true
        }

        if changed || oldEntries.isEmpty {
            if DatabaseStore.persist(entries: byPath) {
                // Drop extracted files nothing references anymore: per-song
                // duplicates from older builds, superseded covers, rows
                // deleted from the DB. The Registry's candidate covers stay.
                ArtworkStore.removeUnreferencedArtwork(
                    referenced: ArtworkStore.artworkKeepSet(entries: byPath))
            }
        }
        return byPath.values.map(\.item)
    }

    // MARK: - Diff planning

    /// What a scan must do, decided WITHOUT touching the filesystem beyond the
    /// caller-supplied state — pure enough to unit-test the skip/reparse/drop
    /// rules (the review-flagged behaviors): an unchanged file with a current
    /// parser version is skipped, an mtime change or parser bump re-parses,
    /// and a file that vanished drops its row. `modifiedTimes` maps each
    /// current file's path to its content modification time.
    struct ScanPlan: Equatable, Sendable {
        /// New or changed files to parse (folder order preserved).
        let toParse: [URL]
        /// Database row paths whose audio file no longer exists.
        let removedPaths: [String]
    }

    static func planScan(urls: [URL],
                         modifiedTimes: [String: TimeInterval],
                         oldEntries: [String: DatabaseStore.StoredEntry]) -> ScanPlan {
        let audioPaths = Set(urls.map(\.path))
        // FIX(add-to-library): only file-backed keys can go stale — catalog
        // rows saved via "Add to Library" key by item id (never a path) and
        // must survive every scan.
        let removedPaths = oldEntries.keys
            .filter { $0.hasPrefix("/") && !audioPaths.contains($0) }
            .sorted()
        let toParse = urls.filter { url in
            let path = url.path
            guard let entry = oldEntries[path] else { return true }
            let modified = modifiedTimes[path] ?? 0
            if entry.version == DatabaseStore.databaseVersion,
               entry.modified == modified {
                return false // untouched + current parser → reuse cached row
            }
            return true
        }
        return ScanPlan(toParse: toParse, removedPaths: removedPaths)
    }

    // MARK: - Folder visibility

    /// Files hides the app's Documents folder entirely while it is empty, so
    /// seeding this marker at launch is what makes "Music" show up under
    /// On My iPhone. The Artwork subfolder is also created here (not lazily
    /// on first cover extraction) so the album-art cache is always visible.
    static func ensureVisibleFolder() {
        let fm = FileManager.default
        ArtworkStore.ensureFolderExists()
        let marker = folder.appendingPathComponent("Add music here.txt")
        guard !fm.fileExists(atPath: marker.path) else { return }
        let text = """
        Add music to Music

        Drag audio files (mp3, m4a, aac, wav, flac, aiff) into this folder.
        They appear in the app's Library tab automatically.

        Data files you can inspect/repair:
        - Library Database.json   (album/song metadata cache)
        - Scrobble Queue.json     (Last.fm scrobbles waiting to send)
        - Artwork/                (album cover art extracted from your files)
        """
        try? text.write(to: marker, atomically: true, encoding: .utf8)
    }

    // MARK: - Import

    /// Copy a picked/dropped file into the sandbox and parse its tags.
    @discardableResult
    static func importFile(from sourceURL: URL) async throws -> MediaItem {
        let ext = sourceURL.pathExtension.lowercased()
        guard supportedExtensions.contains(ext) else {
            throw ImportError.unsupportedFormat(sourceURL.lastPathComponent)
        }

        let needsScope = sourceURL.startAccessingSecurityScopedResource()
        defer { if needsScope { sourceURL.stopAccessingSecurityScopedResource() } }

        let destination = folder.appendingPathComponent(sourceURL.lastPathComponent)
        if sourceURL != destination {
            if FileManager.default.fileExists(atPath: destination.path) {
                try? FileManager.default.removeItem(at: destination) // re-import = replace
            }
            do {
                try FileManager.default.copyItem(at: sourceURL, to: destination)
            } catch {
                throw ImportError.copyFailed
            }
        }
        return try await track(for: destination,
                               fallbackTitle: sourceURL.deletingPathExtension().lastPathComponent)
    }

    /// Recursively list supported audio files under a folder (synchronous:
    /// `DirectoryEnumerator` is unusable inside async functions under
    /// Swift 6 strict concurrency). Archive is skipped: moved-away songs
    /// stay on disk but must never resurface in the library.
    private static func audioFiles(in folder: URL) -> [URL] {
        guard let enumerator = FileManager.default.enumerator(
            at: folder,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else { return [] }
        let archivedPrefix = archiveFolder.path + "/"
        var urls: [URL] = []
        for case let url as URL in enumerator
        where supportedExtensions.contains(url.pathExtension.lowercased())
            && !url.path.hasPrefix(archivedPrefix) {
            urls.append(url)
        }
        return urls
    }

    private static func modificationDate(of url: URL) -> TimeInterval {
        let values = try? url.resourceValues(forKeys: [.contentModificationDateKey])
        return values?.contentModificationDate?.timeIntervalSinceReferenceDate ?? 0
    }

    // MARK: - Tag reading

    static func track(for url: URL, fallbackTitle: String) async throws -> MediaItem {
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration).seconds
        let fileDates = try? url.resourceValues(forKeys: [.creationDateKey, .contentModificationDateKey])
        let dateAdded = fileDates?.creationDate ?? fileDates?.contentModificationDate

        // Common metadata (works across m4a/mp3/flac).
        var title: String?
        var artist: String?
        var album: String?
        var artworkData: Data?
        var genre: String?
        var year: Int?
        let common = try await asset.load(.commonMetadata)
        for item in common {
            guard let key = item.commonKey else { continue }
            switch key {
            case .commonKeyTitle: title = try await item.load(.stringValue)
            case .commonKeyArtist: artist = try await item.load(.stringValue)
            case .commonKeyAlbumName: album = try await item.load(.stringValue)
            case .commonKeyArtwork: artworkData = try await item.load(.dataValue)
            case .commonKeyCreationDate:
                year = releaseYear(fromString: try await item.load(.stringValue))
            default: break
            }
        }

        // Format-specific keys: album artist, track & disc numbers. ID3 files
        // (mp3) expose them under .id3Metadata, m4a under .iTunesMetadata —
        // scan both and keep the first value found. The identifier schemes
        // differ per format and don't map to the common keys:
        //   mp3 ID3:   TRCK (track), TPOS (disc)            → "id3/trck", "id3/tpos"
        //   m4a AAC:   trkn / disk 4CCs                     → "itsk/trkn", "itsk/disk"
        //   FLAC/ogg:  Vorbis comments TRACKNUMBER/DISCNUMBER
        // Match on all of them (lowercased substring) — a matcher written for
        // one format silently misses the others ("disk" is not "disc", and
        // ID3's keys aren't the full words).
        var albumArtist: String?
        var trackNumber: Int?
        var discNumber: Int?
        let itunes = try? await asset.loadMetadata(for: .iTunesMetadata)
        let id3 = try? await asset.loadMetadata(for: .id3Metadata)
        for item in (itunes ?? []) + (id3 ?? []) {
            guard let identifier = item.identifier?.rawValue.lowercased() else { continue }
            if albumArtist == nil,
               identifier == AVMetadataIdentifier.iTunesMetadataAlbumArtist.rawValue.lowercased()
                || identifier.contains("albumartist")
                || identifier.contains("tpe2") {
                albumArtist = try? await item.load(.stringValue)
            }
            if trackNumber == nil,
               identifier.contains("trck") || identifier.contains("trkn")
                || identifier.contains("tracknumber") {
                trackNumber = await number(from: item)
            }
            if discNumber == nil,
               identifier.contains("tpos") || identifier.contains("disk")
                || identifier.contains("disc") { // "discnumber" (vorbis) etc.
                discNumber = await number(from: item)
            }
            // Genre. There is no common key for it, so every format is matched
            // by its own identifier: iTunes "itsk/©gen", ID3 "id3/TCON",
            // Vorbis "genre". "itsk/gnre" also lands here but holds a numeric
            // ID3v1 genre INDEX ("18"), so numeric-only values are refused —
            // showing "18" as a genre is worse than showing nothing.
            if genre == nil,
               identifier.contains("genre") || identifier.contains("gnre")
                || identifier.contains("tcon") || identifier.contains("©gen") {
                let value = trimmed(try? await item.load(.stringValue))
                if let value, !value.allSatisfy({ $0.isNumber || $0 == "(" || $0 == ")" }) {
                    genre = value
                }
            }
            // Release year: iTunes "itsk/©day", ID3 TYER / TDRC / TDRL,
            // Vorbis "date".
            if year == nil,
               identifier.contains("year") || identifier.contains("tyer")
                || identifier.contains("tdrc") || identifier.contains("tdrl")
                || identifier.contains("date") || identifier.contains("day") {
                year = await releaseYear(from: item)
            }
        }

        // Cache artwork to a file so domain MediaItems can carry a plain URL:
        // one shared file per (album, disc) — keyed by the disc tag when
        // present so multi-disc albums with per-disc covers keep them.
        var artworkURL: URL?
        if let artworkData, let album = trimmed(album) {
            artworkURL = ArtworkStore.storeSlotArtwork(
                data: artworkData,
                key: album.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
                disc: discNumber ?? 1
            )
        } else if let artworkData {
            artworkURL = ArtworkStore.storeFileArtwork(data: artworkData, for: url.path)
        }

        return MediaItem(
            id: "local.\(url.path)",
            title: trimmed(title) ?? fallbackTitle,
            artistName: trimmed(artist) ?? "",
            albumTitle: trimmed(album),
            albumArtistName: trimmed(albumArtist),
            duration: duration.isFinite ? duration : nil,
            artworkURL: artworkURL,
            source: .localFile(fileURL: url),
            discNumber: discNumber,
            trackNumber: trackNumber,
            genre: genre,
            year: year,
            dateAdded: dateAdded
        )
    }

    /// Release year from a date tag, which may be a bare year ("2023"), an
    /// ISO date ("2023-06-30"), or a real Date. The year always leads the
    /// string form, so the first four digits are it.
    private static func releaseYear(from item: AVMetadataItem) async -> Int? {
        if let date = try? await item.load(.dateValue) {
            return Calendar(identifier: .gregorian).component(.year, from: date)
        }
        guard let string = try? await item.load(.stringValue) else { return nil }
        return releaseYear(fromString: string)
    }

    private static func releaseYear(fromString string: String?) -> Int? {
        guard let string else { return nil }
        let prefix = string.prefix(4)
        guard prefix.count == 4, prefix.allSatisfy(\.isNumber) else { return nil }
        return Int(prefix)
    }

    private static func number(from item: AVMetadataItem) async -> Int? {
        if let numberValue = try? await item.load(.numberValue) {
            return numberValue.intValue
        }
        if let string = try? await item.load(.stringValue) {
            // "1/19", "1 of 2", "05", or a raw description like "<0000000a ...>"
            let first = string.split(whereSeparator: { $0 == "/" || $0 == " " }).first
            if let value = first.flatMap({ Int($0) }) {
                return value
            }
        }
        // iTunes m4a packs trkn/disk as NSData (no string/number value):
        // 00 00 <track BE> <total BE> … — e.g. <0000000a 00140000> = 10/20.
        // (Apple docs + StackOverflow 10292913: dataValue is all you get.)
        if let data = try? await item.load(.dataValue), data.count >= 4 {
            let bytes = [UInt8](data)
            let value = Int(bytes[2]) << 8 | Int(bytes[3])
            if value > 0 {
                return value
            }
        }
        return nil
    }

    private static func trimmed(_ value: String?) -> String? {
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines)
        return (trimmed?.isEmpty ?? true) ? nil : trimmed
    }
}
