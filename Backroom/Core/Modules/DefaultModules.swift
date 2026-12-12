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
    ]

    static let urls: [String] = all.map(\.url)

    static func toInstall(installed: [String], offered: [String]) -> [String] {
        urls.filter { !installed.contains($0) && !offered.contains($0) }
    }

    static func plan(installed: [String], offered: [String], busy: Bool) -> Plan {
        let missing = toInstall(installed: installed, offered: offered)
        return Plan(install: all.filter { missing.contains($0.url) }, offered: offered)
    }

    static func offering(_ id: String, to offered: [String]) -> [String] {
        offered + [id]
    }
}
