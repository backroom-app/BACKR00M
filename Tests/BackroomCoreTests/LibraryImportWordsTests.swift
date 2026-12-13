import Foundation
import Testing
@testable import BackroomCore

struct LibraryImportWordsTests {
    @Test func failuresSayHowManyOfAll() {
        let run = LibraryImport(total: 3, imported: 4, failed: 2)
        #expect(run.failureNotice?.text == "2 of 3 item(s) could not be imported")
    }

    @Test func noFailureShowsNoNotice() {
        #expect(LibraryImport(total: 2, imported: 5, failed: 0).failureNotice == nil, "a clean import clears the notice")
    }

    @Test func importedCountsFiles() {
        #expect(LibraryImport(total: 1, imported: 1).importedText == "Imported 1 audio file.")
        #expect(LibraryImport(total: 1, imported: 0).importedText == "Imported 0 audio files.")
        #expect(LibraryImport(total: 2, imported: 12).importedText == "Imported 12 audio files.")
    }
}
