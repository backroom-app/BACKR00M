import Foundation

enum DefaultModules {
    static let urls: [String] = [ModuleMoves.youtubeMusicDirect, ModuleMoves.webCatalog]

    static func toInstall(installed: [String], offered: [String]) -> [String] {
        urls.filter { !installed.contains($0) && !offered.contains($0) }
    }
}
