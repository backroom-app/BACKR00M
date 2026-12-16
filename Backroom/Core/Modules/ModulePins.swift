import Foundation

enum ModulePins {
    struct Pin: Equatable, Sendable {
        let url: String
        let commit: String
        let sha256: String
        let media: [String]
    }

    static let all: [Pin] = [
        Pin(url: ModuleMoves.youtubeMusicDirect, commit: "8e4023da03c3a31351f979ae8204b4df3fa6f57f",
            sha256: "3bdf3361d60a89e8e10f0e2d5853be3d2bb088aeb053d945551f211e22af4448",
            media: ["googlevideo.com", "googleusercontent.com", "ytimg.com", "ggpht.com"]),
        Pin(url: ModuleMoves.webCatalog, commit: "d013022ed7b729720e557239c62c3d485c8b9364",
            sha256: "e279366cfaccfb6768ed2ce9c4e7f65803f77c51295af2214ea5e318bcc94195",
            media: ["mzstatic.com", "itunes.apple.com"]),
        Pin(url: ModuleMoves.lyrics, commit: "1860b79125617c05feb681ffb183789b4923d0b6",
            sha256: "aa4bb3645e8beb652a730bc8edafda5e4b5553089048ded8af1b2d52a90faca4",
            media: []),
        Pin(url: ModuleMoves.trackers, commit: "adee6b52e15020db6c1410c0ce4dc18ce71583ce",
            sha256: "610087e2c935057d9bece5fd191dd2b8c3a1eac64186d07fdd6841661f8bc849",
            media: ["pillows.su", "pixeldrain.com", "drive.usercontent.google.com", "monochrome.tf", "imgur.gg", "juicewrldapi.com"]),
        Pin(url: ModuleMoves.artistGrid, commit: "adee6b52e15020db6c1410c0ce4dc18ce71583ce",
            sha256: "289f090c0fb4593bce981f7e69f2646f4f6348961709279267d9f50fba50230c",
            media: ["pillows.su", "artistgrid.cx", "monochrome.tf", "imgur.gg", "juicewrldapi.com"]),
    ]

    static func pin(for url: String) -> Pin? {
        all.first { $0.url == url }
    }

    static func problem(url: String, sha256: String) -> String? {
        guard let pin = pin(for: url), pin.sha256 != sha256.lowercased() else { return nil }
        return "A newer copy of this module is waiting for a Backroom update, which checks it first."
    }

    static func media(for url: String) -> [String] {
        pin(for: url)?.media ?? []
    }
}
