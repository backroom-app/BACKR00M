import AVFoundation
import Foundation

@MainActor
final class DuplicateLibrary: ObservableObject {
    static let shared = DuplicateLibrary()

    struct Info: Sendable, Equatable {
        let quality: String
        let bytes: Int64
        let isLossless: Bool
        let bitrate: Int
    }

    @Published private(set) var groups: [DuplicateFinder.Group] = []
    @Published private(set) var checked = 0
    @Published private(set) var toCheck = 0
    @Published private(set) var tracks: [String: MediaItem] = [:]
    @Published private(set) var info: [String: Info] = [:]
    @Published var offerShown = false

    private var running: Task<Void, Never>?
    private static let dismissedKey = "amr.duplicates.offered.v1"

    var isChecking: Bool { toCheck > 0 && checked < toCheck }
    var archiveCount: Int { DuplicateFinder.archiveCount(groups) }
    var archiveBytes: Int64 { groups.flatMap(\.archive).reduce(0) { $0 + (info[$1]?.bytes ?? 0) } }

    func refresh() {
        running?.cancel()
        running = Task { await run() }
    }

    private func run() async {
        let library = MediaLibrary.shared
        await library.ready()
        let pairs = library.uncheckedDuplicatePairs()
        toCheck = pairs.count
        checked = 0
        for (a, b) in pairs {
            guard !Task.isCancelled else { return }
            if let pathA = a.path, let pathB = b.path {
                _ = await SameRecording.check(a.trackID, URL(fileURLWithPath: pathA), b.trackID, URL(fileURLWithPath: pathB))
            }
            checked += 1
        }
        let recordings = library.duplicateRecordings()
        let wanted = Set(recordings.joined())
        let byID = Dictionary(library.albums.flatMap(\.tracks).filter { wanted.contains($0.id) }.map { ($0.id, $0) },
                              uniquingKeysWith: { first, _ in first })
        let files = byID.compactMapValues { item in item.localFileURL.map { ($0, item.duration ?? 0) } }
        let read = await Work.background(.utility) { await Self.readInfo(files) }
        guard !Task.isCancelled else { return }
        let quality = Dictionary(uniqueKeysWithValues: read.map { id, info in
            (id, DuplicateFinder.Copy(trackID: id, isLossless: info.isLossless, bitrate: info.bitrate, bytes: info.bytes))
        })
        tracks = byID
        info = read
        groups = DuplicateFinder.groups(recordings, quality: quality)
        offerShown = !groups.isEmpty && FileDefaults.shared.string(forKey: Self.dismissedKey) != offerKey
    }

    private var offerKey: String { groups.map(\.id).sorted().joined(separator: ",") }

    func offerDismissed() {
        FileDefaults.shared.set(offerKey, forKey: Self.dismissedKey)
        offerShown = false
    }

    func choose(_ kept: Set<String>, in group: DuplicateFinder.Group) {
        guard let index = groups.firstIndex(where: { $0.id == group.id }) else { return }
        groups[index] = group.keeping(kept)
    }

    func keepBest() {
        archive(groups.flatMap(\.archive))
    }

    func keepSelected(in group: DuplicateFinder.Group) {
        archive(group.archive)
    }

    func archive(_ ids: [String]) {
        let items = ids.compactMap { tracks[$0] }
        guard !items.isEmpty else { return }
        let archived = LibraryScanner.archiveAlbum(tracks: items)
        EmptiedFolderPrompt.shared.offer(archived.emptiedFolders)
        let gone = Set(archived.moved.map(\.id))
        groups = groups.compactMap { group in
            let left = group.ids.filter { !gone.contains($0) }
            guard left.count > 1 else { return nil }
            return DuplicateFinder.Group(ids: left, kept: group.kept.intersection(left).isEmpty ? [left[0]] : group.kept.intersection(left))
        }
        offerShown = false
        Task { await MediaLibrary.shared.refresh(forceScan: true) }
    }

    nonisolated private static func readInfo(_ files: [String: (URL, TimeInterval)]) async -> [String: Info] {
        var result: [String: Info] = [:]
        for (id, file) in files {
            let (url, duration) = file
            guard let size = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize,
                  let format = await AudioFileFormat.read(url) else { continue }
            let kbps = duration > 0.5 ? Int((Double(size) * 8 / duration / 1000).rounded()) : 0
            let label: String
            if format.isLossless {
                label = format.codec
            } else {
                label = kbps > 0 ? "\(format.codec) \(kbps)" : format.codec
            }
            result[id] = Info(quality: label, bytes: Int64(size), isLossless: format.isLossless, bitrate: kbps)
        }
        return result
    }
}
