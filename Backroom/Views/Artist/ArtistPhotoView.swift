import SwiftUI

struct ArtistPhotoView: View {
    let name: String
    let size: CGFloat
    var known: URL? = nil
    var fallback: URL? = nil

    private let state = LibraryState.shared
    @State private var found: (name: String, url: URL?)?

    private var photo: URL? {
        if let known { return known }
        if let found, found.name == name, let url = found.url { return url }
        return ArtistPhotos.cached(name)
    }

    private var album: URL? {
        fallback ?? ArtistPhotoRules.albumCover(LibraryListsMemo.shared.artistLookup(state).songs(named: name).map(\.artworkURL))
    }

    var body: some View {
        let photo = self.photo
        ArtworkView(url: ArtistPhotoRules.shown(photo: photo, album: photo == nil ? album : nil),
                    size: size, fit: .person, keepsOnDisk: known == nil && photo != nil)
            .task(id: name) {
                guard known == nil else { return }
                found = (name, await ArtistPhotos.photo(name))
                for await url in ArtistPhotos.finds(of: name) { found = (name, url) }
            }
    }
}
