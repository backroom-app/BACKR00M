import Foundation
import os

struct ModuleSearchSection: Identifiable {
    var id: String { moduleID }
    let moduleID: String
    let name: String
    let hits: [MediaItem]
}

extension ModuleRegistry {
    func searchSections(query trimmed: String, sources: [ModuleInfo],
                        limit: Duration = .seconds(12)) async -> [ModuleSearchSection]? {
        var found: [Int: ModuleSearchSection] = [:]
        await withTaskGroup(of: (Int, ModuleSearchSection?).self) { group in
            for (index, module) in sources.enumerated() {
                group.addTask {
                    do {
                        let hits = try await Work.deadline(limit) {
                            try await self.search(query: trimmed, module: module)
                        }
                        guard !hits.isEmpty else { return (index, nil) }
                        return (index, ModuleSearchSection(moduleID: module.moduleID, name: module.name, hits: hits))
                    } catch {
                        os_log(.error, "[Modules] search failed for %{public}@: %{public}@",
                               module.moduleID, error.localizedDescription)
                        return (index, nil)
                    }
                }
            }
            for await (index, section) in group { found[index] = section }
        }
        guard !Task.isCancelled else { return nil }
        return found.keys.sorted().compactMap { found[$0] }
    }
}
