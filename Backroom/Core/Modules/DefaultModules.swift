import Foundation

enum DefaultModules {
    struct Module: Equatable, Sendable {
        let id: String
        let url: String
    }

    struct Plan: Equatable, Sendable {
        let install: [Module]
        let offered: [String]
    }

    static let all = [
        Module(id: "youtube-music-direct", url: ModuleMoves.youtubeMusicDirect),
        Module(id: "web-catalog", url: ModuleMoves.webCatalog),
        Module(id: "backroom-lyrics", url: ModuleMoves.lyrics),
        Module(id: "trackers", url: ModuleMoves.trackers),
        Module(id: "wikipedia", url: ModuleMoves.wikipedia),
    ]

    static let offeredKey = "AMRDefaultModulesOffered.v1"

    @MainActor
    struct Record {
        let read: (String) -> [String]?
        let write: ([String], String) -> Void
    }

    @MainActor
    static func start(installed: [String], hasModuleList: Bool, busy: Bool, record: Record) -> [Module] {
        let plan = plan(installed: installed, hasModuleList: hasModuleList, stored: record.read, busy: busy)
        record.write(plan.offered, offeredKey)
        return plan.install
    }

    @MainActor
    static func install(_ modules: [Module], record: Record, adding add: (Module) async -> Bool) async {
        for module in modules where await add(module) {
            record.write(offering(module.id, stored: record.read), offeredKey)
        }
    }

    static func plan(installed: [String], hasModuleList: Bool, stored read: (String) -> [String]?, busy: Bool) -> Plan {
        plan(installed: installed, hasModuleList: hasModuleList, offered: read(offeredKey), busy: busy)
    }

    static func offering(_ id: String, stored read: (String) -> [String]?) -> [String] {
        offering(id, to: read(offeredKey) ?? [])
    }

    private static func plan(installed: [String], hasModuleList: Bool, offered: [String]?, busy: Bool) -> Plan {
        let named = (offered ?? []).map { entry in all.first { $0.url == entry }?.id ?? entry }
        if hasModuleList, offered == nil { return Plan(install: [], offered: all.map(\.id)) }
        let onPhone = all.map(\.id).filter(installed.contains)
        let nowOffered = (named + onPhone).reduce(into: [String]()) { list, id in
            list = offering(id, to: list)
        }
        let install = busy ? [] : all.filter { !nowOffered.contains($0.id) }
        return Plan(install: install, offered: nowOffered)
    }

    private static func offering(_ id: String, to offered: [String]) -> [String] {
        offered.contains(id) ? offered : offered + [id]
    }
}
