import AVFoundation
import Compression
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
    static func archiveFile(at url: URL) throws -> ArchiveResult {
        try FileManager.default.createDirectory(
            at: archiveFolder, withIntermediateDirectories: true)
        let source = url.deletingLastPathComponent()
        let isLastFile = visibleNames(in: source) == [url.lastPathComponent]
        let cachedContents = isLastFile && canOfferRemoval(of: source)
            ? contentNames(of: source, in: DatabaseStore.loadEntries())
            : nil
        let stem = url.deletingPathExtension().lastPathComponent
        let ext = url.pathExtension
        var dest = archiveFolder.appendingPathComponent(url.lastPathComponent)
        var n = 2
        while FileManager.default.fileExists(atPath: dest.path) {
            dest = archiveFolder.appendingPathComponent("\(stem) \(n).\(ext)")
            n += 1
        }
        let info = DatabaseStore.loadEntries()[url.path]?.item
        try FileManager.default.moveItem(at: url, to: dest)
        if let info { saveArchivedInfo(info, for: dest) }
        return ArchiveResult(
            archivedURL: dest,
            emptiedFolder: cachedContents.map { EmptiedFolder(url: source, contents: $0) })
    }

    @discardableResult
    static func removeEmptiedFolder(_ emptied: EmptiedFolder) -> Bool {
        guard canOfferRemoval(of: emptied.url), visibleNames(in: emptied.url).isEmpty else { return false }
        return (try? FileManager.default.removeItem(at: emptied.url)) != nil
    }

    static func canOfferRemoval(of folderURL: URL) -> Bool {
        let path = folderURL.standardizedFileURL.path
        guard path.hasPrefix(folder.standardizedFileURL.path + "/") else { return false }
        let protected = [archiveFolder, DatabaseStore.favoritesFolder].map { $0.standardizedFileURL.path }
        return !protected.contains { path == $0 || path.hasPrefix($0 + "/") }
    }

    static func contentNames(of folderURL: URL, in entries: [String: DatabaseStore.StoredEntry]) -> [String] {
        let folderPath = folderURL.standardizedFileURL.path
        let items = entries.values.map(\.item).filter {
            $0.localFileURL?.deletingLastPathComponent().standardizedFileURL.path == folderPath
        }
        let albums = Set(items.compactMap(\.albumTitle).filter { !$0.isEmpty })
        return albums.isEmpty ? Array(Set(items.map(\.title))).sorted() : albums.sorted()
    }

    private static func visibleNames(in folderURL: URL) -> [String] {
        ((try? FileManager.default.contentsOfDirectory(
            at: folderURL, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])) ?? [])
            .map(\.lastPathComponent)
    }

    /// Whether an album has anything on disk to delete: at least one
    /// file-backed track whose file still exists. Streaming/module-only
    /// albums never show the Delete entry.
    static func albumHasLocalFiles(_ tracks: [MediaItem]) -> Bool {
        tracks.contains {
            if case .localFile(let url) = $0.source,
               FileManager.default.fileExists(atPath: url.path) { return true }
            return false
        }
    }

    /// Moves every file-backed track of an album into Archive (same
    /// per-file semantics as `archiveFile(at:)` — collisions uniquified,
    /// failures keep their rows). Returns the tracks actually moved, so the
    /// caller can drop their rows from the database at once (waiting for a
    /// rescan leaves the album visible — and playable via stream fallback —
    /// which reads as "delete didn't work").
    static func archiveAlbum(tracks: [MediaItem]) -> AlbumArchive {
        var moved: [MediaItem] = []
        var emptiedFolders: [EmptiedFolder] = []
        for track in tracks {
            guard case .localFile(let url) = track.source,
                  FileManager.default.fileExists(atPath: url.path),
                  let result = try? archiveFile(at: url) else { continue }
            moved.append(track)
            if let emptied = result.emptiedFolder { emptiedFolders.append(emptied) }
        }
        return AlbumArchive(moved: moved, emptiedFolders: emptiedFolders)
    }

    struct ArchiveResult {
        let archivedURL: URL
        let emptiedFolder: EmptiedFolder?
    }

    struct AlbumArchive {
        let moved: [MediaItem]
        let emptiedFolders: [EmptiedFolder]
    }

    struct EmptiedFolder: Equatable {
        let url: URL
        let contents: [String]

        var name: String { url.lastPathComponent }

        var contentsSummary: String {
            let shown = contents.prefix(5).joined(separator: ", ")
            let more = contents.count - 5
            return more > 0 ? "\(shown) and \(more) more" : shown
        }

        var message: String {
            guard !contents.isEmpty else { return "Would you like to delete the now empty folder?" }
            return "Before you deleted these, this folder contained: \(contentsSummary). Would you like to delete the now empty folder?"
        }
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
        // Rows this scan touched, committed onto a FRESH snapshot at the
        // end (see commitScanResults) — never the whole working dict, so a
        // concurrent batch flush's rows survive.
        var commitUpserts: [String: DatabaseStore.StoredEntry] = [:]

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
            var trackWithOverride = DatabaseStore.applyingOverride(to: track)
            // Never regress: a fresh parse of an untagged file must not wipe
            // known-good metadata already in the DB (download repair, user
            // retag). If the parse came back empty but the cached row has a
            // real title/album, keep the cached fields.
            if let old = byPath[path]?.item,
               (trackWithOverride.albumTitle?.isEmpty != false
                || trackWithOverride.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty),
               old.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                trackWithOverride = MediaItem(
                    id: old.id,
                    title: old.title,
                    artistName: MediaItem.coalesce(old.artistName, trackWithOverride.artistName)
                        ?? trackWithOverride.artistName,
                    albumTitle: MediaItem.coalesce(old.albumTitle, trackWithOverride.albumTitle),
                    albumArtistName: MediaItem.coalesce(old.albumArtistName, trackWithOverride.albumArtistName),
                    duration: trackWithOverride.duration,
                    artworkURL: old.artworkURL ?? trackWithOverride.artworkURL,
                    source: trackWithOverride.source,
                    discNumber: old.discNumber ?? trackWithOverride.discNumber,
                    trackNumber: old.trackNumber ?? trackWithOverride.trackNumber,
                    genre: old.genre ?? trackWithOverride.genre,
                    year: old.year ?? trackWithOverride.year,
                    dateAdded: old.dateAdded,
                    isExplicit: old.isExplicit,
                    isrc: old.isrc ?? trackWithOverride.isrc
                )
            }
            let entry = DatabaseStore.StoredEntry(modified: modifiedTimes[path] ?? 0,
                                                    item: trackWithOverride,
                                                    version: DatabaseStore.databaseVersion)
            byPath[path] = entry
            commitUpserts[path] = entry
            changed = true
        }

        // 3) Album artwork: one shared cover per (album, disc). Freshly
        // parsed art is authoritative, rows are collapsed onto each disc's
        // chosen cover (user assignment, or the cover most of its songs
        // carry), and the Registry/choices files are refreshed.
        let artBefore = byPath.mapValues { $0.item.artworkURL }
        let artChanged = ArtworkStore.reconcileArtwork(&byPath)
        if artChanged {
            changed = true
        }
        // Rows the artwork pass moved (not freshly parsed) still commit —
        // the commit writes touched keys only, never the whole dict.
        for (path, entry) in byPath where artBefore[path] != entry.item.artworkURL {
            commitUpserts[path] = entry
        }

        if changed || oldEntries.isEmpty {
            if DatabaseStore.commitScanResults(removed: plan.removedPaths, upserted: commitUpserts) {
                // Drop extracted files nothing references anymore: per-song
                // duplicates from older builds, superseded covers, rows
                // deleted from the DB. The Registry's candidate covers stay.
                ArtworkStore.removeUnreferencedArtwork(
                    referenced: ArtworkStore.artworkKeepSet(entries: byPath))
            }
        }
        return byPath.values.map(\.item)
    }

    static func identityKey(_ item: MediaItem) -> String {
        item.localFileURL.map { "file:" + $0.standardizedFileURL.path } ?? "id:" + item.id
    }

    static func mergingProgress(_ shown: [MediaItem], with batch: [MediaItem]) -> [MediaItem] {
        let incoming = Dictionary(batch.map { (identityKey($0), $0) }, uniquingKeysWith: { _, last in last })
        var kept = shown.filter { incoming[identityKey($0)] == nil }
        kept.append(contentsOf: incoming.values)
        return kept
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
        let removedPaths = oldEntries
            .filter { key, entry in
                guard case .localFile = entry.item.source else { return false }
                return key.hasPrefix("/") && !audioPaths.contains(key)
            }
            .keys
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
            do {
                try FileManager.default.copyReplacing(from: sourceURL, to: destination)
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
    /// stay on disk but must never resurface in the library. Both sides are
    /// `standardized` (symlinks resolved): comparing raw path strings would
    /// silently stop matching if the OS ever handed the enumerator and this
    /// folder different normalizations of the same directory (the classic
    /// `/var` vs `/private/var` split), resurrecting every archived song.
    private static func audioFiles(in folder: URL) -> [URL] {
        guard let enumerator = FileManager.default.enumerator(
            at: folder,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else { return [] }
        // Archive is skipped: moved-away songs stay on disk but must never
        // resurface. Belt-and-suspenders: raw prefix (enumerator URLs share
        // folder's exact base string), symlink-resolved prefix (/var vs
        // /private/var), and a top-level "/Archive/" segment check so no
        // normalization split can resurrect archived songs.
        let folderPath = folder.path
        let archiveBase = folderPath + "/Archive"
        let archivePrefix = archiveBase + "/"
        let archiveResolvedBase = archiveFolder.resolvingSymlinksInPath().path
        let archiveResolvedPrefix = archiveResolvedBase + "/"
        var urls: [URL] = []
        for case let url as URL in enumerator
        where supportedExtensions.contains(url.pathExtension.lowercased()) {
            let p = url.path
            if p == archiveBase || p.hasPrefix(archivePrefix) { continue }
            let rp = url.resolvingSymlinksInPath().path
            if rp == archiveResolvedBase || rp.hasPrefix(archiveResolvedPrefix) { continue }
            if p.hasPrefix(folderPath),
               p.dropFirst(folderPath.count).hasPrefix("/Archive/") { continue }
            if p.hasPrefix(folderPath),
               p.dropFirst(folderPath.count).hasPrefix("/Favorites/") { continue }
            urls.append(url)
        }
        return urls
    }

    private static func modificationDate(of url: URL) -> TimeInterval {
        let values = try? url.resourceValues(forKeys: [.contentModificationDateKey])
        return values?.contentModificationDate?.timeIntervalSinceReferenceDate ?? 0
    }

    // MARK: - Tag reading

    /// Leak filenames carry the track number (`"05 - Home"`); the number
    /// is debris once the title is parsed, so drop a leading `NN -` when
    /// no track-number tag vouches for the file's own numbering. Tagged,
    /// numbered files keep their titles verbatim.
    nonisolated static func stripTrackNumberPrefix(_ title: String, trackNumber: Int?) -> String {
        guard trackNumber == nil else { return title }
        guard let dash = title.firstIndex(of: "-"),
              title[..<dash].trimmingCharacters(in: .whitespaces).allSatisfy(\.isNumber),
              !title[..<dash].isEmpty,
              // Debris is "01 - Title"; "1-800-273-8255" is a real title.
              title[title.index(after: dash)...].first?.isWhitespace == true else { return title }
        let rest = title[title.index(after: dash)...].trimmingCharacters(in: .whitespaces)
        return rest.isEmpty ? title : rest
    }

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
        // Garbage-date guard: tagless downloads report the FILE's creation
        // date as their creation year (download day, e.g. 2026), and stray
        // tags can decode to far-future years — neither is a release year.
        // Catalog downloads carry the real year via TagOverride anyway.
        if let y = year {
            let thisYear = Calendar(identifier: .gregorian).component(.year, from: Date())
            if y < 1900 || y > thisYear { year = nil }
        }

        // "Disc 0" is not a disc: taggers write 0 for "no disc set", and a
        // stored 0 both invented a Disc 0 section (I AM MUSIC [V3] had two
        // files tagged 0 against one tagged 1) and wrote their art into a
        // separate _d0_ slot that the album then used as its cover. Treat
        // anything below 1 as untagged.
        if let d = discNumber, d < 1 { discNumber = nil }

        // Cache artwork to a file so domain MediaItems can carry a plain URL:
        // one shared file per (album, disc) — keyed by the disc tag when
        // present so multi-disc albums with per-disc covers keep them.
        var parsedItem = MediaItem(
            id: "local.\(url.path)",
            title: trimmed(title).map { stripTrackNumberPrefix($0, trackNumber: trackNumber) }
                ?? stripTrackNumberPrefix(fallbackTitle, trackNumber: nil),
            artistName: trimmed(artist) ?? "",
            albumTitle: trimmed(album),
            albumArtistName: trimmed(albumArtist),
            duration: duration.isFinite ? duration : nil,
            artworkURL: nil,
            source: .localFile(fileURL: url),
            discNumber: discNumber,
            trackNumber: trackNumber,
            genre: genre,
            year: year,
            dateAdded: dateAdded
        )
        // Slot under the same album key the grid and the cover pass use
        // (title-only keys merged same-titled albums by different artists).
        if let artworkData {
            if let key = ArtworkStore.albumKey(for: parsedItem) {
                parsedItem.artworkURL = ArtworkStore.storeSlotArtwork(
                    data: artworkData, key: key, disc: discNumber ?? 1)
            } else {
                parsedItem.artworkURL = ArtworkStore.storeFileArtwork(data: artworkData, for: url.path)
            }
        }
        return DatabaseStore.applyingOverride(to: parsedItem)
    }

    // MARK: - Archive Manager & ZIP / Folder Importer

    struct ArchivedAudioFile: Identifiable, Equatable, Sendable {
        var id: String { url.path }
        let url: URL
        let filename: String
        let byteSize: Int64
        let modifiedDate: Date
    }

    /// Lists every audio file currently sitting in `Documents/Archive`.
    static func listArchivedFiles() -> [ArchivedAudioFile] {
        let fm = FileManager.default
        guard let urls = try? fm.contentsOfDirectory(
            at: archiveFolder,
            includingPropertiesForKeys: [.fileSizeKey, .contentModificationDateKey],
            options: [.skipsHiddenFiles]
        ) else { return [] }
        return urls
            .filter { supportedExtensions.contains($0.pathExtension.lowercased()) }
            .map { url in
                let vals = try? url.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey])
                return ArchivedAudioFile(
                    url: url,
                    filename: url.lastPathComponent,
                    byteSize: Int64(vals?.fileSize ?? 0),
                    modifiedDate: vals?.contentModificationDate ?? .distantPast
                )
            }
            .sorted { $0.modifiedDate > $1.modifiedDate }
    }

    /// Restores an archived audio file back into the root music folder (`Documents/`).
    @discardableResult
    static func restoreArchivedFile(_ url: URL) throws -> URL {
        let fm = FileManager.default
        let stem = url.deletingPathExtension().lastPathComponent
        let ext = url.pathExtension
        var dest = folder.appendingPathComponent(url.lastPathComponent)
        var n = 2
        while fm.fileExists(atPath: dest.path) {
            dest = folder.appendingPathComponent("\(stem) \(n).\(ext)")
            n += 1
        }
        try fm.moveItem(at: url, to: dest)
        return dest
    }

    /// Permanently deletes a single file from `Documents/Archive`.
    static func deleteArchivedFile(_ url: URL) throws {
        try FileManager.default.removeItem(at: url)
        try? FileManager.default.removeItem(at: archivedInfoURL(for: url))
    }

    private static func archivedInfoURL(for archived: URL) -> URL {
        archiveFolder.appendingPathComponent(".info", isDirectory: true)
            .appendingPathComponent(archived.lastPathComponent + ".json")
    }

    private static func saveArchivedInfo(_ item: MediaItem, for archived: URL) {
        let url = archivedInfoURL(for: archived)
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(item) { try? data.write(to: url, options: .atomic) }
    }

    static func archivedInfo(for archived: URL) -> MediaItem? {
        guard let data = try? Data(contentsOf: archivedInfoURL(for: archived)) else { return nil }
        return try? JSONDecoder().decode(MediaItem.self, from: data)
    }

    /// Empties `Documents/Archive` completely.
    static func emptyArchive() throws {
        let fm = FileManager.default
        for item in listArchivedFiles() {
            try? fm.removeItem(at: item.url)
        }
        try? fm.removeItem(at: archiveFolder.appendingPathComponent(".info", isDirectory: true))
    }

    /// Imports an audio file, folder of audio files, or `.zip` archive into `Documents/`
    /// and returns the number of audio files imported.
    static func importAnyItem(from sourceURL: URL) async throws -> Int {
        let needsScope = sourceURL.startAccessingSecurityScopedResource()
        defer { if needsScope { sourceURL.stopAccessingSecurityScopedResource() } }

        let fm = FileManager.default
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: sourceURL.path, isDirectory: &isDir) else {
            throw ImportError.unreadable(sourceURL.lastPathComponent)
        }

        if isDir.boolValue {
            let folderName = sourceURL.lastPathComponent
            let targetRoot = folder.appendingPathComponent(folderName, isDirectory: true)
            try? fm.createDirectory(at: targetRoot, withIntermediateDirectories: true)
            guard let enumerator = fm.enumerator(at: sourceURL, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) else {
                return 0
            }
            var count = 0
            let allURLs = enumerator.allObjects.compactMap { $0 as? URL }
            for fileURL in allURLs {
                let ext = fileURL.pathExtension.lowercased()
                if ext == "zip" {
                    count += (try? extractZIPArchive(at: fileURL, into: targetRoot)) ?? 0
                } else if supportedExtensions.contains(ext) || ext == "lrc" || ext == "ttml" {
                    let rel = fileURL.path.replacingOccurrences(of: sourceURL.path + "/", with: "")
                    let dest = targetRoot.appendingPathComponent(rel)
                    try? fm.createDirectory(at: dest.deletingLastPathComponent(), withIntermediateDirectories: true)
                    if (try? fm.copyReplacing(from: fileURL, to: dest)) != nil,
                       supportedExtensions.contains(ext) {
                        count += 1
                    }
                }
            }
            return count
        }

        let ext = sourceURL.pathExtension.lowercased()
        if ext == "zip" {
            let subfolderName = sourceURL.deletingPathExtension().lastPathComponent
            let destFolder = folder.appendingPathComponent(subfolderName, isDirectory: true)
            return try extractZIPArchive(at: sourceURL, into: destFolder)
        } else if supportedExtensions.contains(ext) {
            _ = try await importFile(from: sourceURL)
            return 1
        } else {
            throw ImportError.unsupportedFormat(sourceURL.lastPathComponent)
        }
    }

    /// Pure-Swift `.zip` extractor using Apple's `Compression` framework (`COMPRESSION_ZLIB`
    /// for raw DEFLATE Method 8 and Store Method 0). Zero external dependencies.
    static func extractZIPArchive(at zipURL: URL, into destinationFolder: URL) throws -> Int {
        let data = try Data(contentsOf: zipURL, options: .mappedIfSafe)
        let bytes = [UInt8](data)
        let count = bytes.count
        guard count >= 22 else { throw ImportError.unreadable(zipURL.lastPathComponent) }

        func u16(_ offset: Int) -> UInt16 {
            guard offset + 2 <= count else { return 0 }
            return UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
        }
        func u32(_ offset: Int) -> UInt32 {
            guard offset + 4 <= count else { return 0 }
            return UInt32(bytes[offset])
                | (UInt32(bytes[offset + 1]) << 8)
                | (UInt32(bytes[offset + 2]) << 16)
                | (UInt32(bytes[offset + 3]) << 24)
        }

        // Locate End of Central Directory (EOCD) signature 0x06054b50 scanning backwards.
        var eocdOffset = -1
        let minSearch = max(0, count - 65_557)
        for idx in stride(from: count - 22, through: minSearch, by: -1) {
            if u32(idx) == 0x06054b50 {
                eocdOffset = idx
                break
            }
        }
        guard eocdOffset >= 0 else { throw ImportError.unreadable(zipURL.lastPathComponent) }

        let totalEntries = Int(u16(eocdOffset + 10))
        let cdOffset = Int(u32(eocdOffset + 16))
        let fm = FileManager.default
        try fm.createDirectory(at: destinationFolder, withIntermediateDirectories: true)

        var cursor = cdOffset
        var extractedAudioCount = 0

        for _ in 0..<totalEntries {
            guard cursor + 46 <= count, u32(cursor) == 0x02014b50 else { break }
            let method = u16(cursor + 10)
            let compressedSize = Int(u32(cursor + 20))
            let uncompressedSize = Int(u32(cursor + 24))
            let nameLen = Int(u16(cursor + 28))
            let extraLen = Int(u16(cursor + 30))
            let commentLen = Int(u16(cursor + 32))
            let localHeaderOffset = Int(u32(cursor + 42))

            let nameStart = cursor + 46
            guard nameStart + nameLen <= count else { break }
            let rawName = String(decoding: bytes[nameStart..<(nameStart + nameLen)], as: UTF8.self)
            cursor = nameStart + nameLen + extraLen + commentLen

            // Skip macOS resource forks, hidden files, and directories.
            if rawName.hasSuffix("/") || rawName.contains("__MACOSX/") || rawName.hasPrefix(".") {
                continue
            }
            let sanitizedRel = rawName
                .split(separator: "/")
                .filter { $0 != ".." && $0 != "." && !$0.hasPrefix(".") }
                .joined(separator: "/")
            guard !sanitizedRel.isEmpty else { continue }

            let ext = (sanitizedRel as NSString).pathExtension.lowercased()
            let isAudio = supportedExtensions.contains(ext)
            let isLyricOrArt = ["lrc", "ttml", "jpg", "jpeg", "png"].contains(ext)
            guard isAudio || isLyricOrArt else { continue }

            // Read Local File Header (0x04034b50)
            guard localHeaderOffset + 30 <= count, u32(localHeaderOffset) == 0x04034b50 else { continue }
            let localNameLen = Int(u16(localHeaderOffset + 26))
            let localExtraLen = Int(u16(localHeaderOffset + 28))
            let dataStart = localHeaderOffset + 30 + localNameLen + localExtraLen
            guard dataStart + compressedSize <= count else { continue }

            let outURL = destinationFolder.appendingPathComponent(sanitizedRel)
            try? fm.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)

            if method == 0 {
                // Stored (uncompressed)
                let slice = Data(bytes[dataStart..<(dataStart + compressedSize)])
                try? slice.write(to: outURL, options: .atomic)
                if isAudio { extractedAudioCount += 1 }
            } else if method == 8 && uncompressedSize > 0 && uncompressedSize <= 250_000_000 {
                // DEFLATE (raw deflate stream via COMPRESSION_ZLIB)
                var outBuffer = [UInt8](repeating: 0, count: uncompressedSize)
                let decodedSize = bytes[dataStart..<(dataStart + compressedSize)].withUnsafeBufferPointer { srcPtr -> Int in
                    guard let base = srcPtr.baseAddress else { return 0 }
                    return compression_decode_buffer(
                        &outBuffer,
                        uncompressedSize,
                        base,
                        compressedSize,
                        nil,
                        COMPRESSION_ZLIB
                    )
                }
                if decodedSize > 0 {
                    let outData = Data(outBuffer.prefix(decodedSize))
                    try? outData.write(to: outURL, options: .atomic)
                    if isAudio { extractedAudioCount += 1 }
                }
            }
        }
        return extractedAudioCount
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

extension FileManager {
    func copyReplacing(from source: URL, to destination: URL) throws {
        guard fileExists(atPath: destination.path) else {
            try copyItem(at: source, to: destination)
            return
        }
        let staging = destination.deletingLastPathComponent()
            .appendingPathComponent(".copy-\(UUID().uuidString)-\(destination.lastPathComponent)")
        do {
            try copyItem(at: source, to: staging)
            _ = try replaceItemAt(destination, withItemAt: staging)
        } catch {
            try? removeItem(at: staging)
            throw error
        }
    }
}
