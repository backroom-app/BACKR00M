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

        func matches(size: Int, modifiedAt mtime: Double) -> Bool {
            fileSize == size && modifiedAt == mtime
        }
    }

    private static let scans = Store<String, Saved>(StorePolicy(
        name: "SilenceScans",
        version: SilenceTrimmer.rulesVersion,
        memoryLimit: 20_000,
        isFresh: { _, _ in true },
        discardAfter: .infinity
    ))
    private static var touched: Set<String> = []
    private static var adoption: Task<Void, Never>?

    static func shown(for url: URL) -> SilenceTrimmer.TrimResult? {
        valid(scans.cached(url.path).value, for: url)
    }

    static func saved(for url: URL) async -> SilenceTrimmer.TrimResult? {
        await adopted()
        let saved = await scans.restore(url.path)
        return valid(saved, for: url)
    }

    static func keep(_ result: SilenceTrimmer.TrimResult, for url: URL) {
        let file = stamp(url)
        touched.insert(url.path)
        scans.put(Saved(headCut: result.headCut, tailCut: result.tailCut, duration: result.duration,
                        fileSize: file.size, modifiedAt: file.modifiedAt, rules: SilenceTrimmer.rulesVersion),
                  for: url.path)
    }

    static func forget(_ url: URL) {
        touched.insert(url.path)
        scans.invalidate(url.path)
    }

    static func isCurrent(_ saved: Saved) -> Bool {
        saved.rules == SilenceTrimmer.rulesVersion
    }

    private static func valid(_ saved: Saved?, for url: URL) -> SilenceTrimmer.TrimResult? {
        guard let saved else { return nil }
        let file = stamp(url)
        return saved.matches(size: file.size, modifiedAt: file.modifiedAt) ? saved.result : nil
    }

    private static func stamp(_ url: URL) -> (size: Int, modifiedAt: Double) {
        let attrs = try? FileManager.default.attributesOfItem(atPath: url.path)
        return (attrs?[.size] as? Int ?? -1,
                (attrs?[.modificationDate] as? Date)?.timeIntervalSince1970 ?? -1)
    }

    private static func adopted() async {
        let running = adoption ?? Task {
            await scans.adoptSavedFile("Silence Cache.json") { path, saved in
                !touched.contains(path) && isCurrent(saved)
            }
        }
        adoption = running
        await running.value
    }
}
