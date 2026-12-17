import Foundation

struct ModuleTrack: Hashable, Sendable {
    let id: String
    let title: String
    let artistName: String
    let albumTitle: String?
    let albumArtistName: String?
    let duration: TimeInterval?
    let artworkURL: URL?
}

struct ModuleStreamResult: Sendable {
    let streamURL: URL
    let declaredQuality: String?
    let bitrate: Int?
}

struct ModuleSetting: Hashable, Sendable {
    struct Option: Hashable, Sendable {
        let label: String
        let value: String
    }

    let key: String
    let label: String
    let type: String
    let description: String?
    let options: [Option]
    let defaultValue: String?
    var sendsTo: [String]? = nil
    var signs = false
}

struct ModuleInfo: Identifiable, Hashable, Sendable {
    var id: String { moduleID }
    let moduleID: String
    let name: String
    let version: String
    let author: String?
    let description: String?
    let capabilities: [String]
    let sourceURL: URL
    let settings: [ModuleSetting]
    var hosts: [String] = []

    func hasCapability(_ capability: String) -> Bool {
        capabilities.contains(capability)
    }
}
