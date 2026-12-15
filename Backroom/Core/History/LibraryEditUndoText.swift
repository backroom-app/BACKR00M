import Foundation

extension LibraryEditUndo {
    static func text(_ kind: Kind) -> Notice {
        switch kind {
        case .tags(1): "Tags changed"
        case .tags(let songs): "Tags changed on \(songs) songs"
        case .reset(1): "Reset to file tags"
        case .reset(let songs): "\(songs) songs reset to file tags"
        case .cover: "Cover changed"
        case .merge(1, let title): "Album merged into \(name: title)"
        case .merge(let albums, let title): "\(albums) albums merged into \(name: title)"
        }
    }
}
