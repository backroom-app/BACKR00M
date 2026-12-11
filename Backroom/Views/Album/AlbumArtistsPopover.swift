import SwiftUI

struct AlbumArtistsPopover: View {
    let names: [String]
    let onPick: (String) -> Void

    var body: some View {
        PickListPopover(items: names, name: { $0 }, caption: "Artist",
                        picture: { ArtistPhotoView(name: $0, size: PickList.pictureSide) }, onPick: onPick)
    }
}
