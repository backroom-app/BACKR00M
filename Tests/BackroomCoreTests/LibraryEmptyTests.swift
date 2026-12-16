import Testing
@testable import BackroomCore

struct LibraryEmptyTests {
    @Test func noSongsAndNoPlaylistsIsEmpty() {
        #expect(LibraryEmpty.shows(loaded: true, albums: 0, playlists: 0, favorites: 0), "a loaded library with nothing in it does not show the empty page")
    }

    @Test func aPlaylistAloneIsNotEmpty() {
        #expect(!LibraryEmpty.shows(loaded: true, albums: 0, playlists: 1, favorites: 0), "a library with only an empty playlist shows the empty page")
    }

    @Test func favoritesAloneAreNotEmpty() {
        #expect(!LibraryEmpty.shows(loaded: true, albums: 0, playlists: 0, favorites: 2), "a library with only favorites shows the empty page")
    }

    @Test func songsAreNotEmpty() {
        #expect(!LibraryEmpty.shows(loaded: true, albums: 3, playlists: 0, favorites: 0), "a library with songs shows the empty page")
    }

    @Test func notLoadedYetShowsNothingEmpty() {
        #expect(!LibraryEmpty.shows(loaded: false, albums: 0, playlists: 0, favorites: 0), "the empty page flashes before the library has loaded")
    }
}
