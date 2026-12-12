import Foundation

extension LibraryState {
    func libraryArtist(of track: MediaItem) -> String? {
        let wanted = [track.libraryArtist, ArtistCredits.primary(track.artistName)]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
        for album in albumIDs.compactMap({ albums[$0] }) {
            if let hit = album.tracks.first(where: { wanted.contains($0.libraryArtist.lowercased()) }) {
                return hit.libraryArtist
            }
        }
        return nil
    }

    func folderContents(of folder: URL, isRoot: Bool) -> (folders: [URL], songFiles: [URL])? {
        guard let urls = try? FileManager.default.contentsOfDirectory(
            at: folder,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        ) else { return nil }
        let systemSkip: Set<String> = ["artwork", "archive", "lyrics", "flight", "snapshots"]
        var folders: [URL] = []
        var files: [URL] = []
        for url in urls {
            let isDir = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
            if isDir {
                if isRoot && systemSkip.contains(url.lastPathComponent.lowercased()) { continue }
                folders.append(url)
            } else if LibraryScanner.supportedExtensions.contains(url.pathExtension.lowercased()) {
                files.append(url)
            }
        }
        let byName: (URL, URL) -> Bool = {
            $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending
        }
        return (folders.sorted(by: byName), files.sorted(by: byName))
    }

    func silenceMarks() -> SilenceMarks {
        SilenceMarks(saved: DatabaseStore.loadSilenceCache())
    }

    func save(_ marks: SilenceMarks) {
        DatabaseStore.saveSilenceCache(marks.saved)
    }

    struct SilenceMarks {
        fileprivate var saved: [String: DatabaseStore.SilenceCacheEntry] = [:]

        init() {}

        fileprivate init(saved: [String: DatabaseStore.SilenceCacheEntry]) {
            self.saved = saved
        }

        func result(for url: URL) -> SilenceTrimmer.TrimResult? {
            guard let entry = saved[url.path] else { return nil }
            let stamp = Self.stamp(of: url)
            guard stamp.size == entry.fileSize && stamp.modified == entry.modifiedAt else { return nil }
            return SilenceTrimmer.TrimResult(headCut: entry.headCut,
                                             tailCut: entry.tailCut,
                                             duration: entry.duration)
        }

        mutating func record(_ result: SilenceTrimmer.TrimResult, for url: URL) {
            let stamp = Self.stamp(of: url)
            saved[url.path] = DatabaseStore.SilenceCacheEntry(
                headCut: result.headCut, tailCut: result.tailCut, duration: result.duration,
                fileSize: stamp.size, modifiedAt: stamp.modified)
        }

        mutating func forget(_ url: URL) {
            saved.removeValue(forKey: url.path)
        }

        private static func stamp(of url: URL) -> (size: Int, modified: Double) {
            let attrs = try? FileManager.default.attributesOfItem(atPath: url.path)
            return (attrs?[.size] as? Int ?? -1,
                    (attrs?[.modificationDate] as? Date)?.timeIntervalSince1970 ?? -1)
        }
    }
}
