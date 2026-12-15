import Foundation

@MainActor
enum AlbumEditOpen {
    private static var pending: String?

    static func open(_ album: LocalAlbum) {
        pending = album.id
        LibraryJump.shared.open(.localAlbum(album))
    }

    static func take(_ id: String) -> Bool {
        guard pending == id else { return false }
        pending = nil
        return true
    }
}
