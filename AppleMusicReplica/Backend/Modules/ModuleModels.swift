import Foundation

// Value models for the 8SPINE module contract (plaintext `.8spine` / module
// JS files). Modules return plain objects with the fields below; the engine
// decodes them into these Sendable structs so no JSValue ever leaves the
// engine. See ModuleModels' sibling ModuleEngine for the JS host.

/// A search hit as returned by a module's `searchTracks(query, limit)`.
/// Field names mirror the module contract (`id`, `title`, `artist`,
/// `album`, `duration`, `albumCover`) plus a few the community modules
/// actually ship (`albumArtist`, `year`, `type`).
struct ModuleTrack: Hashable, Sendable {
    let id: String
    let title: String
    let artistName: String
    let albumTitle: String?
    let albumArtistName: String?
    /// Seconds.
    let duration: TimeInterval?
    let artworkURL: URL?
}

/// `{ tracks: [...], total: n }` from `searchTracks`.
struct ModuleSearchResult: Sendable {
    let tracks: [ModuleTrack]
    let total: Int
}

/// The `{ streamUrl, track }` shape `getTrackStreamUrl(id, quality)` returns.
struct ModuleStreamResult: Sendable {
    let streamURL: URL
    /// The module may echo a refined track object (real duration, cover).
    let track: ModuleTrack?
    /// The module's own label for the format it chose ("HIGH", "LOW").
    let declaredQuality: String?
    /// Bits per second of the format it actually chose. The bundled YouTube
    /// module reports this nested under the echoed track — itag 140 (AAC-LC)
    /// comes back as 131,328, itag 139 (HE-AAC) as 50,609 — and it is the only
    /// *measured* figure the app gets about delivered audio, so it is kept
    /// rather than decoded away.
    let bitrate: Int?
}

/// Module-declared user setting (the extended contract — Qobuz/YT Music ship
/// a `settings` block the host renders).
struct ModuleSetting: Hashable, Sendable {
    struct Option: Hashable, Sendable {
        let label: String
        let value: String
    }

    let key: String
    let label: String
    /// "selector" (options), "text", "toggle", or "debrid" (API key, with
    /// an optional `verifyAction` method the host can call to check it).
    let type: String
    let description: String?
    let options: [Option]
    let defaultValue: String?
    var verifyAction: String? = nil
}

/// Installed module metadata (persisted + shown in Settings). The JS instance
/// itself lives only inside the engine, keyed by `id`.
struct ModuleInfo: Identifiable, Hashable, Sendable {
    var id: String { moduleID }
    let moduleID: String
    let name: String
    let version: String
    let author: String?
    let description: String?
    let labels: [String]
    /// "MODULE" (audio source) or "ARTWORK" (animated art/visuals).
    let type: String
    /// Capabilities derived at install from the methods the module actually
    /// exports — the 8SPINE contract's de-facto declaration: a source with
    /// `getAlbum` can open album pages, one with only `searchTracks` cannot.
    /// Possible values: "search", "album", "artist", "playlist",
    /// "animatedArtwork". The UI renders only what a module declares here.
    let capabilities: [String]
    /// Where the script was installed from.
    let sourceURL: URL
    let settings: [ModuleSetting]

    func hasCapability(_ capability: String) -> Bool {
        capabilities.contains(capability)
    }
}
