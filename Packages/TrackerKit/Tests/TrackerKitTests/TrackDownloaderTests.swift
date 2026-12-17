import XCTest
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import TrackerKit

final class TrackDownloaderTests: XCTestCase {
    private var folder: URL!

    override func setUpWithError() throws {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("track-downloader-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: folder)
    }

    func testSongAlreadyOnThePhoneIsCopied() async throws {
        let source = folder.appendingPathComponent("Deluxe/01 - KING.m4a")
        try FileManager.default.createDirectory(at: source.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("song".utf8).write(to: source)
        let destination = folder.appendingPathComponent("Regular/01 - KING.m4a")
        let saved = try await TrackDownloader.download(from: source, to: destination)
        XCTAssertEqual(try? Data(contentsOf: saved), Data("song".utf8), "copied file has the wrong contents")
        XCTAssertTrue(FileManager.default.fileExists(atPath: source.path), "the song already on the phone was moved away")
    }

    func testDownloadsOverTheSizeLimitNeverLandInTheMusicFolder() throws {
        let server = try SongServer()
        defer { server.stop() }
        let session = URLSession(configuration: .ephemeral)

        let small = run("small.m4a", server: server.address, session: session)
        XCTAssertTrue(small.saved, "a song under the limit was not saved")
        XCTAssertNil(small.error, "a song under the limit was not saved")

        let sized = run("big.m4a", server: server.address, session: session)
        XCTAssertFalse(sized.saved, "a download whose length is over the limit was saved into the music folder")
        XCTAssertNotNil(sized.error, "a download whose length is over the limit did not fail")

        let unsized = run("nolength.m4a", server: server.address, session: session)
        XCTAssertFalse(unsized.saved, "a download with no length that runs over the limit was saved into the music folder")
        XCTAssertNotNil(unsized.error, "a download with no length that runs over the limit did not fail")
    }

    private func run(_ name: String, server: String, session: URLSession) -> (saved: Bool, error: Error?) {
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
            XCTFail("downloading \(name) never finished")
        }
        return (FileManager.default.fileExists(atPath: destination.path), thrown)
    }
}

private final class SongServer {
    let address: String
    private let process = Process()

    init() throws {
        let script = """
        import http.server
        class Song(http.server.BaseHTTPRequestHandler):
            def do_GET(self):
                body = b"song" if self.path.endswith("/small.m4a") else b"x" * 5000
                self.send_response(200)
                self.send_header("Content-Type", "audio/mp4")
                if not self.path.endswith("/nolength.m4a"):
                    self.send_header("Content-Length", str(len(body)))
                self.end_headers()
                self.wfile.write(body)
            def log_message(self, *args):
                pass
        s = http.server.HTTPServer(("127.0.0.1", 0), Song)
        print(s.server_port, flush=True)
        s.serve_forever()
        """
        let output = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = ["python3", "-I", "-c", script]
        process.standardOutput = output
        try process.run()
        var line = Data()
        while true {
            let byte = output.fileHandleForReading.readData(ofLength: 1)
            if byte.isEmpty || byte == Data("\n".utf8) { break }
            line.append(byte)
        }
        guard let port = Int(String(decoding: line, as: UTF8.self)) else {
            process.terminate()
            throw TrackerError.invalidResponse
        }
        address = "http://127.0.0.1:\(port)"
    }

    func stop() {
        process.terminate()
        process.waitUntilExit()
    }
}
