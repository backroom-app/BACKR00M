import Foundation

enum ModuleRole: String, CaseIterable, Identifiable {
    case catalog, streaming, lyrics, trackers
    var id: String { rawValue }

    var icon: String {
        switch self {
        case .catalog: "magnifyingglass"
        case .streaming: "doc"
        case .lyrics: "quote.bubble"
        case .trackers: "list.bullet"
        }
    }

    var capabilities: Set<String> {
        switch self {
        case .catalog: ["web", "artistBio", "animatedArtwork"]
        case .streaming: ["search"]
        case .lyrics: ["lyrics"]
        case .trackers: ["tracker"]
        }
    }
}

enum ModuleRoles {
    private static let offKey = "AMRModuleRolesOff.v1"
    private static let orderKey = "AMRModuleRoleOrder.v1"

    private static func map(_ key: String) -> [String: [String]] {
        FileDefaults.shared.dictionary(forKey: key) as? [String: [String]] ?? [:]
    }

    static func isOn(_ moduleID: String, _ role: ModuleRole) -> Bool {
        !(map(offKey)[role.rawValue] ?? []).contains(moduleID)
    }

    static func setOn(_ on: Bool, moduleID: String, role: ModuleRole) {
        var all = map(offKey)
        var off = all[role.rawValue] ?? []
        off.removeAll { $0 == moduleID }
        if !on { off.append(moduleID) }
        all[role.rawValue] = off
        FileDefaults.shared.set(all, forKey: offKey)
    }

    static func eligible(_ role: ModuleRole, in installed: [ModuleInfo]) -> [ModuleInfo] {
        let mine = installed.filter { !role.capabilities.isDisjoint(with: $0.capabilities) }
        let ids = ModuleRank.ordered(mine.map(\.moduleID), saved: map(orderKey)[role.rawValue] ?? [], streaming: role == .streaming)
        return ids.compactMap { id in mine.first { $0.moduleID == id } }
    }

    static func active(_ role: ModuleRole, in installed: [ModuleInfo]) -> [ModuleInfo] {
        eligible(role, in: installed).filter { isOn($0.moduleID, role) }
    }

    static func hasOrder(_ role: ModuleRole) -> Bool { !(map(orderKey)[role.rawValue] ?? []).isEmpty }

    static func forget(_ moduleID: String) {
        for key in [offKey, orderKey] {
            let all = map(key)
            let kept = all.mapValues { $0.filter { $0 != moduleID } }
            if kept != all { FileDefaults.shared.set(kept, forKey: key) }
        }
    }

    static func setOrder(_ ids: [String], role: ModuleRole) {
        var all = map(orderKey)
        all[role.rawValue] = ids
        FileDefaults.shared.set(all, forKey: orderKey)
    }
}
