import Foundation

extension LibraryFiles {
    static let disk = startingSearch(LibraryFiles(
        isLoaded: { MediaLibrary.shared.isFullyLoaded },
        isScanning: { MediaLibrary.shared.isScanning },
        loaded: { await MediaLibrary.shared.ready() },
        rescan: { await MediaLibrary.shared.refresh(forceScan: true) },
        sameRecordings: { MediaLibrary.shared.duplicateRecordings() },
        soundVerdicts: { SameRecording.heard },
        dropFileRows: { DatabaseStore.regenerateDatabase() },
        discCover: { album, disc, contentID in
            await Work.background(.userInitiated) {
                ArtworkStore.saveDiscChoice(albumKey: album, disc: disc, contentID: contentID)
                guard !DatabaseStore.loadEntries().isEmpty else { return }
                DatabaseStore.mutate { _ = ArtworkStore.reconcileArtwork(&$0) }
                ArtworkStore.removeUnreferencedArtwork()
            }
        },
        downloadRows: { repairs, retiredIDs, reapplyingTagEdits in
            DatabaseStore.mutate { entries in
                entries = OfflineDownloadManager.applyingBatchWrites(to: entries, repairs: repairs, retiredIDs: retiredIDs,
                                                                     overrides: reapplyingTagEdits ? DatabaseStore.loadTagOverrides() : nil,
                                                                     isCancelled: OfflineDownloadManager.isRemovedFromLibrary)
            }
        },
        duplicatePairs: {
            let library = MediaLibrary.shared
            await library.refresh()
            await library.indexed()
            return LibraryDuplicatePairs(versions: library.duplicateVersionPairs(), unchecked: library.uncheckedDuplicatePairs())
        },
        archive: { songs in
            let exists = { (file: URL) in FileManager.default.fileExists(atPath: file.path) }
            return LibraryScanner.archiveAlbum(tracks: ArchivePick.songs(songs, archive: LibraryScanner.archiveFolder, exists: exists))
        },
        replaceAudio: { original, file in
            guard FileManager.default.fileExists(atPath: original.path) else { throw CocoaError(.fileNoSuchFile) }
            let archived = try LibraryScanner.archiveFile(at: original).archivedURL
            do {
                try FileManager.default.moveItem(at: file, to: original)
            } catch {
                try FileManager.default.moveItem(at: archived, to: original)
                throw error
            }
        },
        catalogCover: { file, match in DatabaseStore.replaceArtwork(file: file, where: match) },
        archived: {
            await Work.background {
                LibraryScanner.listArchivedFiles().map {
                    ArchivedSong(url: $0.url, filename: $0.filename, byteSize: $0.byteSize, modifiedDate: $0.modifiedDate)
                }
            }
        },
        archivedInfo: { file in
            if let saved = LibraryScanner.archivedInfo(for: file) { return saved }
            return try? await LibraryScanner.track(for: file, fallbackTitle: file.deletingPathExtension().lastPathComponent)
        },
        restoreArchived: { files in
            for file in files { _ = try? LibraryScanner.restoreArchivedFile(file) }
        },
        deleteArchived: { files in
            for file in files { try? LibraryScanner.deleteArchivedFile(file) }
        },
        emptyArchive: { try? LibraryScanner.emptyArchive() },
        removeEmptiedFolder: { folder in _ = LibraryScanner.removeEmptiedFolder(folder) },
        importItem: { file in try await LibraryScanner.importAnyItem(from: file) },
        search: { text in LocalSearchIndex.shared.ranked(text) },
        versions: { MediaLibrary.shared.versions(of: $0) },
        related: { album in
            let index = MediaLibrary.shared.albumIndex
            return (index.sameArtist(as: album), index.sameTitle(as: album))
        },
        checkSounds: { await MediaLibrary.shared.checkDuplicateSounds(of: $0) },
        savedID: { AlbumDownloads.savedFile(for: $0).map(DatabaseStore.localID) }))
}

extension LibraryFiles {
    private static func startingSearch(_ files: LibraryFiles) -> LibraryFiles {
        Task { @MainActor in
            await files.loaded()
            _ = LocalSearchIndex.shared
        }
        return files
    }
}
