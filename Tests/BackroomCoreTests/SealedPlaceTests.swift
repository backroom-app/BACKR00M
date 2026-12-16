import Foundation
import Testing
@testable import BackroomCore

struct SealedPlaceTests {
    private let fm = FileManager.default
    private let name = "Credentials.json"

    private func scene(_ work: URL, _ label: String) -> (place: SealedPlace, documents: URL, backups: URL) {
        let root = work.appendingPathComponent(label, isDirectory: true)
        let documents = root.appendingPathComponent("Documents", isDirectory: true)
        let backups = root.appendingPathComponent("AppData/backup", isDirectory: true)
        try? fm.createDirectory(at: documents, withIntermediateDirectories: true)
        try? fm.createDirectory(at: backups, withIntermediateDirectories: true)
        return (SealedPlace(folder: root.appendingPathComponent("Application Support/Sealed", isDirectory: true)), documents, backups)
    }

    private func write(_ text: String, _ url: URL) { try? Data(text.utf8).write(to: url) }
    private func text(_ url: URL) -> String? { (try? Data(contentsOf: url)).map { String(decoding: $0, as: UTF8.self) } }
    private func exists(_ url: URL) -> Bool { fm.fileExists(atPath: url.path) }

    @Test func place() throws {
        let work = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try fm.createDirectory(at: work, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: work) }

        do {
            let s = scene(work, "move")
            let old = s.documents.appendingPathComponent(name)
            let oldBackup = s.backups.appendingPathComponent(name)
            write("sealed", old)
            write("sealed backup", oldBackup)
            write("aside", old.appendingPathExtension("unreadable"))
            let got = s.place.adopt(name, movingFrom: old, backup: oldBackup)
            #expect(got.url == s.place.url(name), "the sealed file is read from its new place")
            #expect(got.backupURL == s.place.backupURL(name), "its backup copy is read from the new place")
            #expect(text(s.place.url(name)) == "sealed", "the sealed file keeps its bytes when it moves")
            #expect(!exists(old), "no copy of the sealed file is left in Documents")
            #expect(text(s.place.backupURL(name)) == "sealed backup", "the backup copy moves with it")
            #expect(!exists(oldBackup), "no backup copy is left in the old backup folder")
            #expect(text(s.place.url(name).appendingPathExtension("unreadable")) == "aside", "a file kept aside as unreadable moves too")
            #expect(!exists(old.appendingPathExtension("unreadable")), "no unreadable copy is left in Documents")
            let again = s.place.adopt(name, movingFrom: old, backup: oldBackup)
            #expect(again.url == s.place.url(name) && text(s.place.url(name)) == "sealed", "a second launch keeps the moved file as it is")
        }

        do {
            let s = scene(work, "rollback")
            let old = s.documents.appendingPathComponent(name)
            let oldBackup = s.backups.appendingPathComponent(name)
            try? fm.createDirectory(at: s.place.folder, withIntermediateDirectories: true)
            write("current", s.place.url(name))
            write("older copy put back from Files", old)
            let got = s.place.adopt(name, movingFrom: old, backup: oldBackup)
            #expect(got.url == s.place.url(name), "the sealed file in its new place wins over a copy in Documents")
            #expect(text(s.place.url(name)) == "current", "an older copy put back in Documents never replaces the sealed file")
            #expect(!exists(old), "a copy put back in Documents is removed")
        }

        do {
            let s = scene(work, "fresh")
            let old = s.documents.appendingPathComponent(name)
            let oldBackup = s.backups.appendingPathComponent(name)
            let got = s.place.adopt(name, movingFrom: old, backup: oldBackup)
            #expect(got.url == s.place.url(name), "a fresh install uses the new place")
            #expect(!exists(s.place.url(name)) && !exists(old), "a fresh install makes no sealed file")
            var isFolder: ObjCBool = false
            #expect(fm.fileExists(atPath: s.place.folder.path, isDirectory: &isFolder) && isFolder.boolValue, "the sealed folder is made")
        }

        do {
            let s = scene(work, "deleted")
            let old = s.documents.appendingPathComponent(name)
            let oldBackup = s.backups.appendingPathComponent(name)
            write("sealed backup", oldBackup)
            let got = s.place.adopt(name, movingFrom: old, backup: oldBackup)
            #expect(got.url == s.place.url(name) && !exists(s.place.url(name)), "a sealed file deleted in Files stays deleted")
            #expect(text(s.place.backupURL(name)) == "sealed backup" && !exists(oldBackup), "its backup copy still moves out of the old folder")
        }

        do {
            let s = scene(work, "stuck")
            let old = s.documents.appendingPathComponent(name)
            let oldBackup = s.backups.appendingPathComponent(name)
            write("sealed", old)
            let blocker = work.appendingPathComponent("stuck/blocker")
            write("a file where the folder should be", blocker)
            let place = SealedPlace(folder: blocker.appendingPathComponent("Sealed", isDirectory: true))
            let got = place.adopt(name, movingFrom: old, backup: oldBackup)
            #expect(got.url == old && got.backupURL == oldBackup, "when the move fails the sealed file is still read where it is")
            #expect(text(old) == "sealed", "a failed move never loses the sealed file")
        }

        #expect(SealedPlace.live.folder.lastPathComponent == "Sealed", "the sealed folder is named Sealed")
        let documents = fm.urls(for: .documentDirectory, in: .userDomainMask)[0].standardizedFileURL.path
        let support = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].standardizedFileURL.path
        let live = SealedPlace.live.folder.standardizedFileURL.path
        #expect(!live.hasPrefix(documents + "/") && live != documents, "the sealed folder is not in Documents")
        #expect(live.hasPrefix(support + "/"), "the sealed folder is in Application Support")
        #expect(!SealedPlace.live.backupURL(name).standardizedFileURL.path.hasPrefix(documents + "/"), "the sealed backup copy is not in Documents")
    }
}
