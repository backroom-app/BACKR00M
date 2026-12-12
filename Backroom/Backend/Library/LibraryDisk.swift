import Foundation

extension LibraryFiles {
    static let disk = LibraryFiles(
        isLoaded: { MediaLibrary.shared.isFullyLoaded },
        isScanning: { MediaLibrary.shared.isScanning },
        loaded: { await MediaLibrary.shared.ready() },
        rescan: { await MediaLibrary.shared.refresh(forceScan: true) },
        sameRecordings: { MediaLibrary.shared.duplicateRecordings() },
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
        catalogCover: { file, match in DatabaseStore.replaceArtwork(file: file, where: match) })
}
