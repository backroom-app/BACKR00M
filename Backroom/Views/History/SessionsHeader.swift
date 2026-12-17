import SwiftUI

struct SessionFilters: View {
    @Binding var artist: String?
    @Binding var order: PlaySessions.Order
    let artistNames: [String]
    @State private var pickingArtist = false

    private var artistChoices: [String?] {
        [nil] + artistNames.prefix(60).map { Optional($0) }
    }

    var body: some View {
        HStack(spacing: Design.Space.m) {
            Button { pickingArtist = true } label: {
                FilterPill(text: artist ?? "All Artists", fills: true)
            }
            .buttonStyle(.plain)
            .popover(isPresented: $pickingArtist) {
                PickListPopover(items: artistChoices, name: { $0 ?? "All Artists" }, caption: "Artist",
                                picture: { picture($0) },
                                onPick: { picked in
                                    pickingArtist = false
                                    artist = picked
                                })
                .presentationCompactAdaptation(.popover)
            }
            Menu {
                Picker("Order", selection: $order) {
                    ForEach(PlaySessions.Order.allCases) { Text(orderTitle($0)).tag($0) }
                }
            } label: {
                FilterPill(text: orderTitle(order), fills: true)
            }
        }
    }

    @ViewBuilder private func picture(_ name: String?) -> some View {
        if let name {
            ArtistPhotoView(name: name, size: PickList.pictureSide)
        } else {
            Image(icon: "music.mic")
                .font(.title3)
                .foregroundStyle(Palette.secondaryText)
                .frame(width: PickList.pictureSide, height: PickList.pictureSide)
        }
    }

    private func orderTitle(_ order: PlaySessions.Order) -> String {
        order == .listening && artist != nil ? "Most \(artist ?? "") Listening" : order.rawValue
    }
}

struct FilterPill: View {
    let text: String
    var icon: String?
    var fills = false

    var body: some View {
        HStack(spacing: 4) {
            if let icon {
                Image(icon: icon)
                    .font(.caption2.weight(.semibold))
            }
            Text(text)
                .font(.footnote.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
            Image(icon: "chevron.down")
                .font(.caption2.weight(.semibold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, fills ? 10 : 12)
        .frame(maxWidth: fills ? .infinity : nil, minHeight: 32)
        .background(Capsule().fill(Color(uiColor: .tertiarySystemFill)))
    }
}
