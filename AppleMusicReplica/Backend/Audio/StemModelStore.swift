import Foundation
import CoreML

/// The ~470 MB CoreML vocal-separation model (spoti.pw's tier): lifecycle,
/// download with progress, checksum-verified install, storage readout.
///
/// The model is a Demucs-style 2-stem separator (vocals / accompaniment)
/// converted to CoreML fp16. `ModelConfiguration` states the expected
/// SHA-256 of the artifact — set it when the hosted conversion is verified
/// (see the morning checklist). Until the URL is configured, `isConfigured`
/// is false and the Settings UI presents Tier 1 as unavailable: the app
/// NEVER downloads a model binary from an unverified source, and Tier 0
/// (built-in DSP separation) works without any download at all.
@MainActor
final class StemModelStore: ObservableObject {
    static let shared = StemModelStore()

    enum State: Equatable {
        case notDownloaded
        case downloading(progress: Double) // 0…1
        case ready
        case failed(reason: String)
    }

    @Published private(set) var state: State = .notDownloaded

    // CONFIGURE WHEN VERIFIED: hosted CoreML conversion (fp16, ~470 MB) and
    // its SHA-256. Hugging Face release assets are the intended host. Both
    // nil = feature intentionally dormant (UI shows "not yet available").
    nonisolated static let modelURL: URL? = nil
    nonisolated static let expectedSHA256: String? = nil

    nonisolated static var isConfigured: Bool {
        modelURL != nil && expectedSHA256 != nil
    }

    /// Application Support/StemModel/model.mlmodelc — the compiled model.
    nonisolated static var installURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("StemModel", isDirectory: true)
        return base.appendingPathComponent("model.mlmodelc")
    }

    nonisolated var isReady: Bool {
        (try? StemModelStore.installURL.checkResourceIsReachable()) == true
    }

    /// Bytes on disk, for the Settings storage readout.
    nonisolated var diskBytes: Int64 {
        let url = Self.installURL
        guard let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
              let size = attrs[.size] as? Int64 else { return 0 }
        return size
    }

    private var downloadTask: Task<Void, Never>?

    private init() {
        state = isReady ? .ready : .notDownloaded
    }

    /// Start the verified download. No-ops when unconfigured or already
    /// running/done. Progress lands on `state` as it goes.
    func startDownload() {
        guard Self.isConfigured, !isReady, downloadTask == nil else { return }
        guard let url = Self.modelURL, let expected = Self.expectedSHA256 else { return }
        state = .downloading(progress: 0)
        downloadTask = Task { [weak self] in
            let fm = FileManager.default
            let tmp = Self.installURL.deletingLastPathComponent()
                .appendingPathComponent("model-\(UUID().uuidString).tmp")
            do {
                let (asyncBytes, response) = try await URLSession.shared.bytes(from: url)
                guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                    self?.state = .failed(reason: "HTTP error")
                    self?.downloadTask = nil
                    return
                }
                // Stream to a temp FILE while hashing — a 470 MB artifact
                // never lives in memory. Atomic install: the move only
                // happens after the checksum passes, so a killed or tampered
                // download can never leave a half model in place.
                try fm.createDirectory(at: Self.installURL.deletingLastPathComponent(),
                                       withIntermediateDirectories: true)
                fm.createFile(atPath: tmp.path, contents: nil)
                let handle = try FileHandle(forWritingTo: tmp)
                defer { try? handle.close() }
                let expectedBytes = Int64(http.expectedContentLength)
                var hasher = SHA256()
                var received: Int64 = 0
                var chunk = Data()
                chunk.reserveCapacity(1 << 20)
                for try await byte in asyncBytes {
                    chunk.append(byte)
                    if chunk.count >= 1 << 20 {
                        hasher.update(data: chunk)
                        try handle.write(contentsOf: chunk)
                        chunk.removeAll(keepingCapacity: true)
                    }
                    received += 1
                    if expectedBytes > 0, received % (8 << 20) == 0 {
                        let progress = Double(received) / Double(expectedBytes)
                        self?.state = .downloading(progress: min(max(progress, 0), 1))
                    }
                }
                hasher.update(data: chunk)
                try handle.write(contentsOf: chunk)
                let digest = hasher.finalize().map { String(format: "%02x", $0) }.joined()
                guard digest == expected else {
                    try? fm.removeItem(at: tmp)
                    self?.state = .failed(reason: "Checksum mismatch — download deleted.")
                    self?.downloadTask = nil
                    return
                }
                _ = try? fm.removeItem(at: Self.installURL)
                try fm.moveItem(at: tmp, to: Self.installURL)
                self?.state = .ready
            } catch is CancellationError {
                try? fm.removeItem(at: tmp)
                self?.state = .notDownloaded
            } catch {
                try? fm.removeItem(at: tmp)
                self?.state = .failed(reason: error.localizedDescription)
            }
            self?.downloadTask = nil
        }
    }

    func cancelDownload() {
        downloadTask?.cancel()
        downloadTask = nil
        if case .downloading = state { state = .notDownloaded }
    }

    /// Free the disk: remove the model, return to notDownloaded.
    func deleteModel() {
        try? FileManager.default.removeItem(at: Self.installURL)
        state = .notDownloaded
    }
}

import CryptoKit
