import Foundation

var failures = 0
func check(_ ok: Bool, _ name: String) { if !ok { print("FAIL \(name)"); failures += 1 } }

let fm = FileManager.default
let work = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let name = "Credentials.json"

func scene(_ label: String) -> (place: SealedPlace, documents: URL, backups: URL) {
    let root = work.appendingPathComponent(label, isDirectory: true)
    let documents = root.appendingPathComponent("Documents", isDirectory: true)
    let backups = root.appendingPathComponent("AppData/backup", isDirectory: true)
    try? fm.createDirectory(at: documents, withIntermediateDirectories: true)
    try? fm.createDirectory(at: backups, withIntermediateDirectories: true)
    return (SealedPlace(folder: root.appendingPathComponent("Application Support/Sealed", isDirectory: true)), documents, backups)
}

func write(_ text: String, _ url: URL) { try? Data(text.utf8).write(to: url) }
func text(_ url: URL) -> String? { (try? Data(contentsOf: url)).map { String(decoding: $0, as: UTF8.self) } }
func exists(_ url: URL) -> Bool { fm.fileExists(atPath: url.path) }

do {
    let s = scene("move")
    let old = s.documents.appendingPathComponent(name)
    let oldBackup = s.backups.appendingPathComponent(name)
    write("sealed", old)
    write("sealed backup", oldBackup)
    write("aside", old.appendingPathExtension("unreadable"))
    let got = s.place.adopt(name, movingFrom: old, backup: oldBackup)
    check(got.url == s.place.url(name), "the sealed file is read from its new place")
    check(got.backupURL == s.place.backupURL(name), "its backup copy is read from the new place")
    check(text(s.place.url(name)) == "sealed", "the sealed file keeps its bytes when it moves")
    check(!exists(old), "no copy of the sealed file is left in Documents")
    check(text(s.place.backupURL(name)) == "sealed backup", "the backup copy moves with it")
    check(!exists(oldBackup), "no backup copy is left in the old backup folder")
    check(text(s.place.url(name).appendingPathExtension("unreadable")) == "aside", "a file kept aside as unreadable moves too")
    check(!exists(old.appendingPathExtension("unreadable")), "no unreadable copy is left in Documents")
    let again = s.place.adopt(name, movingFrom: old, backup: oldBackup)
    check(again.url == s.place.url(name) && text(s.place.url(name)) == "sealed", "a second launch keeps the moved file as it is")
}

do {
    let s = scene("rollback")
    let old = s.documents.appendingPathComponent(name)
    let oldBackup = s.backups.appendingPathComponent(name)
    try? fm.createDirectory(at: s.place.folder, withIntermediateDirectories: true)
    write("current", s.place.url(name))
    write("older copy put back from Files", old)
    let got = s.place.adopt(name, movingFrom: old, backup: oldBackup)
    check(got.url == s.place.url(name), "the sealed file in its new place wins over a copy in Documents")
    check(text(s.place.url(name)) == "current", "an older copy put back in Documents never replaces the sealed file")
    check(!exists(old), "a copy put back in Documents is removed")
}

do {
    let s = scene("fresh")
    let old = s.documents.appendingPathComponent(name)
    let oldBackup = s.backups.appendingPathComponent(name)
    let got = s.place.adopt(name, movingFrom: old, backup: oldBackup)
    check(got.url == s.place.url(name), "a fresh install uses the new place")
    check(!exists(s.place.url(name)) && !exists(old), "a fresh install makes no sealed file")
    var isFolder: ObjCBool = false
    check(fm.fileExists(atPath: s.place.folder.path, isDirectory: &isFolder) && isFolder.boolValue, "the sealed folder is made")
}

do {
    let s = scene("deleted")
    let old = s.documents.appendingPathComponent(name)
    let oldBackup = s.backups.appendingPathComponent(name)
    write("sealed backup", oldBackup)
    let got = s.place.adopt(name, movingFrom: old, backup: oldBackup)
    check(got.url == s.place.url(name) && !exists(s.place.url(name)), "a sealed file deleted in Files stays deleted")
    check(text(s.place.backupURL(name)) == "sealed backup" && !exists(oldBackup), "its backup copy still moves out of the old folder")
}

do {
    let s = scene("stuck")
    let old = s.documents.appendingPathComponent(name)
    let oldBackup = s.backups.appendingPathComponent(name)
    write("sealed", old)
    let blocker = work.appendingPathComponent("stuck/blocker")
    write("a file where the folder should be", blocker)
    let place = SealedPlace(folder: blocker.appendingPathComponent("Sealed", isDirectory: true))
    let got = place.adopt(name, movingFrom: old, backup: oldBackup)
    check(got.url == old && got.backupURL == oldBackup, "when the move fails the sealed file is still read where it is")
    check(text(old) == "sealed", "a failed move never loses the sealed file")
}

check(SealedPlace.live.folder.lastPathComponent == "Sealed", "the sealed folder is named Sealed")
let documents = fm.urls(for: .documentDirectory, in: .userDomainMask)[0].standardizedFileURL.path
let support = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].standardizedFileURL.path
let live = SealedPlace.live.folder.standardizedFileURL.path
check(!live.hasPrefix(documents + "/") && live != documents, "the sealed folder is not in Documents")
check(live.hasPrefix(support + "/"), "the sealed folder is in Application Support")
check(!SealedPlace.live.backupURL(name).standardizedFileURL.path.hasPrefix(documents + "/"), "the sealed backup copy is not in Documents")

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: sealed place")
