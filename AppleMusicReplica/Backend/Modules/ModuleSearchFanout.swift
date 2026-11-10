import Foundation

/// One module's hits for a search query: a section of the Search tab's
/// per-module results.
struct ModuleSearchSection: Identifiable {
    var id: String { moduleID }
    let moduleID: String
    let name: String
    let hits: [MediaItem]
}

extension ModuleRegistry {
    /// Searches every module in `sources` at once and returns the non-empty
    /// sections in `sources` order. A module that throws, times out (12 s) or
    /// finds nothing is left out, so one broken source never blocks or fails
    /// the rest.
    ///
    /// Returns nil when the calling task was cancelled (a newer query took
    /// over); the caller must then leave its current sections alone.
    /// `trimmed` is the query already trimmed of whitespace.
    func searchSections(query trimmed: String, sources: [ModuleInfo]) async -> [ModuleSearchSection]? {
        // Fan-out concurrently; each source is isolated — one failing
        // (Qobuz/TorBox/Cerberus without keys, etc.) never blocks the
        // others and never shows an error. Timeout 12s per source.
        var collected: [ModuleSearchSection] = []
        await withTaskGroup(of: ModuleSearchSection?.self) { group in
            for module in sources {
                group.addTask {
                    // Per-module timeout race
                    await withTaskGroup(of: [MediaItem]?.self) { inner in
                        inner.addTask {
                            do { return try await self.search(query: trimmed, module: module) }
                            catch { return nil }
                        }
                        inner.addTask {
                            try? await Task.sleep(nanoseconds: 12_000_000_000)
                            return nil as [MediaItem]? // sentinel for timeout
                        }
                        var result: [MediaItem]? = nil
                        var gotReal = false
                        for await value in inner {
                            if !gotReal {
                                // First completion: if it's an array it's the real search;
                                // if the sleep won first, treat as timeout (nil).
                                // We detect by checking if task that completed was sleep's nil
                                // vs search's nil-on-error. Both are nil here, so we need
                                // a different signal — use isCancelled trick: prefer non-nil,
                                // but on timeout we return nil and cancel.
                                result = value
                                gotReal = true
                                inner.cancelAll()
                            }
                        }
                        guard let hits = result, !hits.isEmpty else { return nil }
                        return ModuleSearchSection(moduleID: module.moduleID, name: module.name, hits: hits)
                    }
                }
            }
            for await section in group {
                if Task.isCancelled { break }
                if let section { collected.append(section) }
            }
        }
        guard !Task.isCancelled else { return nil }
        // Keep catalog order
        let order = sources.map(\.moduleID)
        collected.sort { (order.firstIndex(of: $0.moduleID) ?? 999) < (order.firstIndex(of: $1.moduleID) ?? 999) }
        return collected
    }
}
