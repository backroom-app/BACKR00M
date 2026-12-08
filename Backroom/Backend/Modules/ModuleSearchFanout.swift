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
                        limit: Duration = .seconds(12)) async -> (sections: [ModuleSearchSection], answered: Bool)? {
        var found: [Int: ModuleSearchSection] = [:]
        var answered = false
        await withTaskGroup(of: (Int, ModuleSearchSection?, Bool).self) { group in
            for (index, module) in sources.enumerated() {
                group.addTask {
                    do {
                        let hits = try await Work.deadline(limit) {
                            try await self.search(query: trimmed, module: module)
                        }
                        guard !hits.isEmpty else { return (index, nil, true) }
                        return (index, ModuleSearchSection(moduleID: module.moduleID, name: module.name, hits: hits), true)
                    } catch {
                        os_log(.error, "[Modules] search failed for %{public}@: %{public}@ %{private}@",
                               module.moduleID, SafeLog.error(error), error.localizedDescription)
                        return (index, nil, false)
                    }
                }
            }
            for await (index, section, ok) in group {
                found[index] = section
                answered = answered || ok
            }
        }
        guard !Task.isCancelled else { return nil }
        return (found.keys.sorted().compactMap { found[$0] }, answered)
    }
}
