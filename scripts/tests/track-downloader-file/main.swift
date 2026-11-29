import Foundation

let dir = FileManager.default.temporaryDirectory.appendingPathComponent("track-downloader-file-\(UUID().uuidString)")
try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
let source = dir.appendingPathComponent("Deluxe/01 - KING.m4a")
try FileManager.default.createDirectory(at: source.deletingLastPathComponent(), withIntermediateDirectories: true)
try Data("song".utf8).write(to: source)
let destination = dir.appendingPathComponent("Regular/01 - KING.m4a")

let done = DispatchSemaphore(value: 0)
nonisolated(unsafe) var failure: String?
Task {
    do {
        let saved = try await TrackDownloader.download(from: source, to: destination)
        if (try? Data(contentsOf: saved)) != Data("song".utf8) { failure = "copied file has the wrong contents" }
        if !FileManager.default.fileExists(atPath: source.path) { failure = "the song already on the phone was moved away" }
    } catch {
        failure = "a song already on the phone failed to download: \(error.localizedDescription)"
    }
    done.signal()
}
done.wait()
try? FileManager.default.removeItem(at: dir)
if let failure { print("FAIL: \(failure)"); exit(1) }
print("ok: a song already on the phone is copied")
