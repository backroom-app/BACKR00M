import Foundation

@MainActor
enum SilenceScans {
    struct Saved: Codable, Sendable {
        var headCut: Double
        var tailCut: Double
        var duration: Double
        var fileSize: Int
        var modifiedAt: Double
        var rules: Int? = nil

        var result: SilenceTrimmer.TrimResult {
            SilenceTrimmer.TrimResult(headCut: headCut, tailCut: tailCut, duration: duration)
        }
    }

    private struct FileMark: Equatable, Sendable {
        let size: Int
        let modifiedAt: Double
    }

    private static let scans = Store<String, Saved>(StorePolicy(
        name: "SilenceScans",
        version: SilenceTrimmer.rulesVersion,
        memoryLimit: 20_000,
        isFresh: { _, _ in true },
        discardAfter: .infinity
    ))

    static func results(for urls: [URL]) async -> [URL: SilenceTrimmer.TrimResult] {
        await adopted()
        var saved: [URL: Saved] = [:]
        for url in urls {
            if let found = await scans.restore(url.path) { saved[url] = found }
        }
        let files = Array(saved.keys)
        let stamps = await Work.io.read { Dictionary(uniqueKeysWithValues: files.map { ($0, stamp($0)) }) }
        return saved.reduce(into: [:]) { found, pair in
            let file = FileMark(size: pair.value.fileSize, modifiedAt: pair.value.modifiedAt)
            if stamps[pair.key] == file { found[pair.key] = pair.value.result }
        }
    }

    static func keep(_ result: SilenceTrimmer.TrimResult, for url: URL) async {
        await adopted()
        let file = await Work.io.read { stamp(url) }
        scans.put(Saved(headCut: result.headCut, tailCut: result.tailCut, duration: result.duration,
                        fileSize: file.size, modifiedAt: file.modifiedAt, rules: SilenceTrimmer.rulesVersion),
                  for: url.path)
    }

    static func forget(_ url: URL) async {
        await adopted()
        scans.invalidate(url.path)
    }

    nonisolated static func isCurrent(_ saved: Saved) -> Bool {
        saved.rules == SilenceTrimmer.rulesVersion
    }

    private nonisolated static func stamp(_ url: URL) -> FileMark {
        let attrs = try? FileManager.default.attributesOfItem(atPath: url.path)
        return FileMark(size: attrs?[.size] as? Int ?? -1,
                     modifiedAt: (attrs?[.modificationDate] as? Date)?.timeIntervalSince1970 ?? -1)
    }

    private static func adopted() async {
        await scans.adoptSavedFile("Silence Cache.json", as: [String: Saved].self) { old in
            old.filter { isCurrent($0.value) }
        }
    }
}
