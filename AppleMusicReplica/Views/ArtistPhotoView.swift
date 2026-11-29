import SwiftUI

struct ArtistPhotoView: View {
    let name: String
    let size: CGFloat
    var known: URL? = nil
    var fallback: URL? = nil

    private let state = LibraryState.shared
    private static let albumArt = VersionedMemo<URL?>()
    @State private var found: (name: String, url: URL?)?

    private var photo: URL? {
        if let known { return known }
        if let found, found.name == name, let url = found.url { return url }
        return ArtistPhotos.cached(name)
    }

    private var album: URL? {
        fallback ?? Self.albumArt.value(version: state.contentVersion, key: name) {
            LibraryListsMemo.shared.libraryTracks(state).first { $0.libraryArtist == name }?.artworkURL
        }
    }

    var body: some View {
        let photo = self.photo
        ArtworkView(url: ArtistPhotoRules.shown(photo: photo, album: photo == nil ? album : nil),
                    size: size, circular: true, keepsOnDisk: known == nil && photo != nil)
            .task(id: name) {
                guard known == nil else { return }
                found = (name, await ArtistPhotos.photo(name))
            }
    }
}
