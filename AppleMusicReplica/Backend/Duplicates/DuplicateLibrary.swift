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
        var codec = ""
    }

    @Published private(set) var groups: [DuplicateFinder.Group] = []
    @Published private(set) var checked = 0
    @Published private(set) var toCheck = 0
    @Published private(set) var looking = false
    @Published private(set) var tracks: [String: MediaItem] = [:]
    @Published private(set) var info: [String: Info] = [:]
    @Published var offerShown = false

    private var running: Task<Void, Never>?
    private static let dismissedKey = "amr.duplicates.offered.v1"

    var isChecking: Bool { toCheck > 0 && checked < toCheck }
    private var sample = false
    private var keptSamples: Set<String> = []
    private static let keptKey = "amr.duplicates.kept.v1"
    var found: [DuplicateFinder.Group] { groups.filter { !$0.archive.isEmpty } }
    var archiveCount: Int { DuplicateFinder.archiveCount(groups) }
    var archiveBytes: Int64 { groups.flatMap(\.archive).reduce(0) { $0 + (info[$1]?.bytes ?? 0) } }

    func refresh(offering: Bool = false) {
        running?.cancel()
        looking = true
        running = Task {
            await run(offering: offering)
            if !Task.isCancelled { looking = false }
        }
    }

    private func run(offering: Bool) async {
        #if DEBUG
        if ProcessInfo.processInfo.environment["AMR_SAMPLE_DUPLICATES"] != nil
            || FileManager.default.fileExists(atPath: DatabaseStore.folder.appendingPathComponent("sample-duplicates-flag.txt").path) {
            showSample(offering: offering)
            return
        }
        #endif
        if sample {
            sample = false
            groups = []
            tracks = [:]
            info = [:]
            offerShown = false
        }
        let library = MediaLibrary.shared
        await library.refresh()
        await library.indexed()
        guard !Task.isCancelled else { return }
        let versions = library.duplicateVersionPairs()
        TouchLog.log("duplicates: \(versions.count) same-name pairs skipped as versions of one album")
        for (a, b) in versions.prefix(20) {
            TouchLog.log("duplicates: skipped version pair \(a.albumTitle) / \(b.albumTitle): \(a.key.replacingOccurrences(of: "\n", with: " | "))")
        }
        let pairs = library.uncheckedDuplicatePairs()
        let ids = pairs.map { ($0.0.trackID, $0.1.trackID) }
        TouchLog.log("duplicates: \(pairs.count) same-name pairs to listen to")
        (checked, toCheck) = DuplicateFinder.songProgress(ids, done: 0)
        for (index, pair) in pairs.enumerated() {
            guard !Task.isCancelled else { return }
            let (a, b) = pair
            if let pathA = a.path, let pathB = b.path {
                let same = await SameRecording.check(a.trackID, URL(fileURLWithPath: pathA), b.trackID, URL(fileURLWithPath: pathB))
                TouchLog.log("duplicates: \(a.albumTitle) / \(b.albumTitle) \(same ? "same" : "different") recording")
            }
            checked = DuplicateFinder.songProgress(ids, done: index + 1).checked
        }
        let recordings = SongCopies.recordings()
        let wanted = Set(recordings.joined())
        let byID = Dictionary(library.albums.flatMap(\.tracks).filter { wanted.contains($0.id) }.map { ($0.id, $0) },
                              uniquingKeysWith: { first, _ in first })
        let files = byID.compactMapValues { item in item.localFileURL.map { ($0, item.duration ?? 0) } }
        let read = await Work.background(.utility) { await Self.readInfo(files) }
        guard !Task.isCancelled else { return }
        let quality = Dictionary(uniqueKeysWithValues: read.map { id, info in
            (id, DuplicateFinder.Copy(trackID: id, isLossless: info.isLossless, bitrate: info.bitrate, bytes: info.bytes,
                                      codec: info.codec))
        })
        tracks = byID
        info = read
        groups = grouped(recordings, quality: quality)
        let byHand = Set(groups.flatMap(\.ids).filter { savedKey($0).map(savedKeeps.contains) ?? false })
        let automatic = DuplicateFinder.automatic(groups, quality: quality, keptByHand: byHand)
        if !automatic.isEmpty {
            TouchLog.log("duplicates: \(automatic.count) identical copies archived without asking")
            archive(automatic)
        }
        TouchLog.log("duplicates: \(groups.count) songs saved more than once, \(archiveCount) copies to archive")
        if offering {
            offerShown = !found.isEmpty && FileDefaults.shared.string(forKey: Self.dismissedKey) != offerKey
        }
    }

    #if DEBUG
    private func showSample(offering: Bool) {
        sample = true
        let songs: [(String, [(String, String, Bool, Int, Int64, TimeInterval)])] = [
            ("Nights", [("Blonde", "ALAC", true, 1100, 52_000_000, 307), ("Nights - Single", "AAC 256", false, 256, 9_800_000, 307)]),
            ("Dreams", [("Rumours", "FLAC", true, 900, 31_000_000, 254), ("Rumours", "MP3 320", false, 320, 9_900_000, 254),
                        ("Greatest Hits", "MP3 192", false, 192, 6_100_000, 254)]),
            ("Karma Police", [("OK Computer", "ALAC", true, 1000, 44_000_000, 264), ("OK Computer", "AAC 256", false, 256, 8_500_000, 264)])
        ]
        var items: [String: MediaItem] = [:]
        var details: [String: Info] = [:]
        var recordings: [[String]] = []
        for (s, song) in songs.enumerated() {
            var ids: [String] = []
            for (c, copy) in song.1.enumerated() {
                let id = "sample-\(s)-\(c)"
                ids.append(id)
                items[id] = MediaItem(id: id, title: song.0, artistName: "Sample", albumTitle: copy.0, albumArtistName: nil,
                                      duration: copy.5, artworkURL: nil,
                                      source: .localFile(fileURL: URL(fileURLWithPath: "/sample/\(id).m4a")))
                details[id] = Info(quality: copy.1, bytes: copy.4, isLossless: copy.2, bitrate: copy.3)
            }
            recordings.append(ids)
        }
        tracks = items
        info = details
        let quality = Dictionary(uniqueKeysWithValues: details.map { id, info in
            (id, DuplicateFinder.Copy(trackID: id, isLossless: info.isLossless, bitrate: info.bitrate, bytes: info.bytes))
        })
        groups = grouped(recordings, quality: quality)
        if offering { offerShown = true }
    }
    #endif

    private func grouped(_ recordings: [[String]], quality: [String: DuplicateFinder.Copy]) -> [DuplicateFinder.Group] {
        let saved = savedKeeps
        return DuplicateFinder.groups(recordings, quality: quality).map { group in
            let byHand = group.ids.filter { id in
                sample ? keptSamples.contains(id) : savedKey(id).map(saved.contains) ?? false
            }
            return group.keeping(group.kept.union(byHand))
        }
    }

    private var savedKeeps: Set<String> { Set(FileDefaults.shared.stringArray(forKey: Self.keptKey) ?? []) }

    private func savedKey(_ id: String) -> String? {
        tracks[id]?.localFileURL.map { DatabaseStore.canonicalOverrideKey($0.path) }
    }

    private var offerKey: String { found.map(\.id).sorted().joined(separator: ",") }

    func offerDismissed() {
        FileDefaults.shared.set(offerKey, forKey: Self.dismissedKey)
        offerShown = false
    }

    func keep(_ id: String) {
        if sample {
            keptSamples.insert(id)
        } else if let key = savedKey(id) {
            FileDefaults.shared.set(savedKeeps.union([key]).sorted(), forKey: Self.keptKey)
        }
        groups = groups.map { $0.ids.contains(id) ? $0.keeping($0.kept.union([id])) : $0 }
    }

    func keepBest() {
        archive(groups.flatMap(\.archive))
        offerShown = false
    }

    func archive(_ ids: [String]) {
        let items = ids.compactMap { tracks[$0] }
        guard !items.isEmpty else { return }
        let gone: Set<String>
        if sample {
            gone = Set(ids)
        } else {
            let archived = LibraryScanner.archiveAlbum(tracks: items)
            EmptiedFolderPrompt.shared.offer(archived.emptiedFolders)
            gone = Set(archived.moved.map(\.id))
        }
        groups = groups.compactMap { group in
            let left = group.ids.filter { !gone.contains($0) }
            guard left.count > 1 else { return nil }
            return DuplicateFinder.Group(ids: left, kept: group.kept.intersection(left).isEmpty ? [left[0]] : group.kept.intersection(left))
        }
        guard !sample else { return }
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
            result[id] = Info(quality: label, bytes: Int64(size), isLossless: format.isLossless, bitrate: kbps, codec: format.codec)
        }
        return result
    }
}
