import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

let folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let server = CommandLine.arguments[2]
let session = URLSession(configuration: .ephemeral)

func run(_ name: String) -> (saved: Bool, error: Error?) {
    let destination = folder.appendingPathComponent("Artist/Album/\(name)")
    let done = DispatchSemaphore(value: 0)
    nonisolated(unsafe) var thrown: Error?
    Task {
        do {
            _ = try await TrackDownloader.download(from: URL(string: "\(server)/\(name)")!, to: destination,
                                                   session: session, maxBytes: 1000)
        } catch {
            thrown = error
        }
        done.signal()
    }
    if done.wait(timeout: .now() + 30) == .timedOut {
        print("FAIL downloading \(name) never finished")
        exit(1)
    }
    return (FileManager.default.fileExists(atPath: destination.path), thrown)
}

var failures: [String] = []

let small = run("small.m4a")
if !small.saved || small.error != nil {
    failures.append("a song under the limit was not saved: \(String(describing: small.error))")
}

let sized = run("big.m4a")
if sized.saved || sized.error == nil {
    failures.append("a download whose length is over the limit was saved into the music folder")
}

let unsized = run("nolength.m4a")
if unsized.saved || unsized.error == nil {
    failures.append("a download with no length that runs over the limit was saved into the music folder")
}

if failures.isEmpty {
    print("ok: downloads over the size limit are refused and never land in the music folder")
} else {
    for failure in failures { print("FAIL \(failure)") }
    exit(1)
}
