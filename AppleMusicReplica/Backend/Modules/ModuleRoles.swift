import Foundation

/// The six jobs a module can do. A module belongs to every role whose
/// capabilities it exports (one module can feed several), and the user turns
/// each role on or off per module and orders modules inside a role.
enum ModuleRole: String, CaseIterable, Identifiable {
    case catalog, streaming, lyrics, trackers
    var id: String { rawValue }

    var title: String {
        switch self {
        case .catalog: "Search & metadata"
        case .streaming: "Streaming sources"
        case .lyrics: "Lyrics"
        case .trackers: "Trackers"
        }
    }

    var icon: String {
        switch self {
        case .catalog: "magnifyingglass"
        case .streaming: "dot.radiowaves.left.and.right"
        case .lyrics: "text.quote"
        case .trackers: "list.bullet.rectangle"
        }
    }

    var blurb: String {
        switch self {
        case .catalog: "The Search tab's engine, plus album and artist info and album art."
        case .streaming: "Plays the songs you find in Search."
        case .lyrics: "Synced lyrics and lyric meanings."
        case .trackers: "Powers everything on the Home tab."
        }
    }

    /// Exported-method capabilities (ModuleInfo.capabilities) that put a module in this role.
    var capabilities: Set<String> {
        switch self {
        case .catalog: ["web", "artistBio", "animatedArtwork"]   // album/artist/playlist pages belong to the streaming source that returned the song
        case .streaming: ["search"]
        case .lyrics: ["lyrics"]
        case .trackers: ["tracker"]
        }
    }
}

/// Per-role switches and order, kept in settings.json.
enum ModuleRoles {
    private static let offKey = "AMRModuleRolesOff.v1"       // role -> [moduleID] turned off
    private static let orderKey = "AMRModuleRoleOrder.v1"     // role -> [moduleID] in priority order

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

    /// Modules that can do `role`, in the user's order (unlisted ones keep install order, last).
    static func eligible(_ role: ModuleRole, in installed: [ModuleInfo]) -> [ModuleInfo] {
        let mine = installed.filter { !role.capabilities.isDisjoint(with: $0.capabilities) }
        let order = map(orderKey)[role.rawValue] ?? []
        return mine.enumerated().sorted { a, b in
            let ia = order.firstIndex(of: a.element.moduleID) ?? (order.count + a.offset)
            let ib = order.firstIndex(of: b.element.moduleID) ?? (order.count + b.offset)
            return ia < ib
        }.map(\.element)
    }

    /// Eligible AND switched on.
    static func active(_ role: ModuleRole, in installed: [ModuleInfo]) -> [ModuleInfo] {
        eligible(role, in: installed).filter { isOn($0.moduleID, role) }
    }

    /// True once the user has ranked this role at least once.
    static func hasOrder(_ role: ModuleRole) -> Bool { !(map(orderKey)[role.rawValue] ?? []).isEmpty }

    static func setOrder(_ ids: [String], role: ModuleRole) {
        var all = map(orderKey)
        all[role.rawValue] = ids
        FileDefaults.shared.set(all, forKey: orderKey)
    }
}
