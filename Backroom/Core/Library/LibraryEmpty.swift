import Foundation

enum LibraryEmpty {
    static func shows(loaded: Bool, albums: Int, playlists: Int, favorites: Int) -> Bool {
        loaded && albums == 0 && playlists == 0 && favorites == 0
    }
}
