@testable import Backroom
import Foundation

extension LibraryFiles {
    static let unused = LibraryFiles(isLoaded: { false }, isScanning: { false }, loaded: {}, rescan: {}, sameRecordings: { nil }, soundVerdicts: { 0 },
                                     dropFileRows: {}, discCover: { _, _, _ in }, downloadRows: { _, _, _ in },
                                     duplicatePairs: { LibraryDuplicatePairs(versions: [], unchecked: []) },
                                     archive: { _ in LibraryArchive(moved: [], emptiedFolders: []) },
                                     replaceAudio: { _, _ in }, catalogCover: { _, _ in },
                                     archived: { [] }, archivedInfo: { _ in nil }, restoreArchived: { _ in }, deleteArchived: { _ in },
                                     emptyArchive: {}, removeEmptiedFolder: { _ in }, importItem: { _ in 0 }, search: { _ in [] },
                                     versions: { [$0] }, related: { _ in ([], []) }, checkSounds: { _ in false }, savedID: { _ in nil })
}
