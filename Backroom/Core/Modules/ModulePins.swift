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
        Pin(url: ModuleMoves.trackers, commit: "bec20d6e6f4e8027252afee7466d4e17bcc206a1",
            sha256: "0c0d02798f4772e6fd229aaca358c49c2f2b64000799023aacfd5a09b51db490",
            media: ["pillows.su", "artistgrid.cx", "monochrome.tf", "imgur.gg", "juicewrldapi.com"]),
        Pin(url: ModuleMoves.importer, commit: "3c5d443c0c2ee5d077b752f1f01d77d54a891463",
            sha256: "1650bcee3e380e017f58037608285729f712918767782ba35c24803306f158e0",
            media: []),
        Pin(url: ModuleMoves.scrobble, commit: "729dc042c2dcf9b9943a03ea2ff0c4bf2eb185d1",
            sha256: "1734c30fa7b7a3fc77091a3f9b4151c684f7f1c62dce9de7a7444dd03277b0a3",
            media: []),
        Pin(url: ModuleMoves.covers, commit: "61b5b4cdab945732ab04edab428542c64f0e4e09",
            sha256: "287677d28ca7363f1dbba7e9a8c1869b7f3dc729f3e4cea5440dc01c74803718",
            media: []),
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
