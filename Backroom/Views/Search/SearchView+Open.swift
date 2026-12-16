import LNPopupController
import SwiftUI
import TipKit

extension SearchView {
    /// The row's disclosure chevron. Drawn rather than left to the
    /// `NavigationLink`, because a list's own indicator cannot be nudged at all.
    ///
    /// Colour and weight, not size — but sized up 2 px on request. The trace's
    /// chevron measures 20 × 35 px at every threshold, exactly what our 14 pt
    /// glyph measured; what differed was its ink: 229 px at grey 117 where ours
    /// was 307 at grey 59, a bolder, dimmer chevron. `.tertiary` → white 0.50 and
    /// `.semibold` → `.medium` brought that to 265 px at grey 110. The extra 2 px
    /// of height is vertical-only so the exact x and width are untouched.
    ///
    /// Shared, so an album row and a ranked *album* row are the same glyph in the
    /// same place.
    func openOnline(_ album: OnlineAlbum, zoomID: String) {
        zoomGrid.open(id: zoomID, title: album.title, page: OnlineAlbumVersionsPage(album: album))
    }

    func openOnlineArtist(_ item: AppleSearchRanking.CatalogItem) {
        let artist = OnlineArtist(provider: .itunes,
                                  artistID: item.id,
                                  name: item.title,
                                  artworkURL: item.artworkURL,
                                  subtitle: item.subtitle)
        zoomGrid.open(id: "artist:\(item.id)", title: item.title, page: OnlineArtistView(artist: artist))
    }

    func openOnlinePlaylist(_ item: AppleSearchRanking.CatalogItem) {
        let playlist = OnlinePlaylist(id: item.id,
                                      title: item.title,
                                      curator: AppleSearchRanking.artist(from: item.subtitle),
                                      subtitle: item.subtitle,
                                      artworkURL: item.artworkURL,
                                      url: item.url,
                                      isExplicit: item.isExplicit)
        zoomGrid.open(id: "ranked:\(item.id)", title: item.title, page: OnlinePlaylistView(playlist: playlist))
    }
}
