import SwiftUI

struct PinHistoryView: View {
    @ObservedObject private var pins = LibraryPins.shared
    @State private var full = false
    private let state = LibraryState.shared
    private let library = MediaLibrary.shared

    var body: some View {
        let current = pins.current
        let earlier = pins.earlier
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Up to \(LibraryPinList.limit) show at the top of Library. Pin an old one again here.")
                    .font(.footnote)
                    .foregroundStyle(Palette.secondaryText)
                    .padding(.horizontal, Design.Page.side)
                if full {
                    Text("\(LibraryPinList.limit) pinned. Unpin one first.")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, Design.Page.side)
                        .padding(.top, Design.Space.m)
                }
                LibrarySeeAllHeader(title: "Pinned · \(current.count) of \(LibraryPinList.limit)")
                rows(current, pinned: true, empty: "Nothing pinned.")
                LibrarySeeAllHeader(title: "Earlier")
                rows(earlier, pinned: false, empty: "Nothing here yet.")
            }
            .padding(.bottom, Design.Space.xxxl)
        }
        .background(Color.black)
        .navigationTitle("Pin History")
        .navigationBarTitleDisplayMode(.large)
        .hidesToolbarBackground()
        .onChange(of: pins.pins.count) { _, _ in full = false }
    }

    @ViewBuilder
    private func rows(_ list: [LibraryPin], pinned: Bool, empty: String) -> some View {
        if list.isEmpty {
            Text(empty)
                .font(.footnote)
                .foregroundStyle(Palette.secondaryText)
                .padding(.horizontal, Design.Page.side)
        } else {
            ForEach(list) { pin in
                row(pin, pinned: pinned)
            }
        }
    }

    private func row(_ pin: LibraryPin, pinned: Bool) -> some View {
        HStack(spacing: Design.Space.l) {
            art(pin)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                Text(title(pin))
                    .font(.body)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(subtitle(pin))
                    .font(.caption)
                    .foregroundStyle(Palette.secondaryText)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            Button { toggle(pin, pinned: pinned) } label: {
                Image(icon: pinned ? "pin.fill" : "pin")
                    .font(.body)
                    .foregroundStyle(pinned ? Color.white : Palette.secondaryText)
                    .frame(width: Design.Control.tap, height: Design.Control.tap)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(pinned ? "Unpin \(title(pin))" : "Pin \(title(pin))")
        }
        .padding(.horizontal, Design.Page.side)
        .padding(.vertical, Design.Space.xs)
    }

    private func toggle(_ pin: LibraryPin, pinned: Bool) {
        if pinned {
            pins.unpin(pin)
        } else if pins.canPin {
            full = false
            pins.pin(pin)
        } else {
            full = true
        }
    }

    private func album(_ pin: LibraryPin) -> LocalAlbum? {
        library.albums.first { $0.id == pin.key }
    }

    @ViewBuilder
    private func art(_ pin: LibraryPin) -> some View {
        switch pin.kind {
        case .album:
            ArtworkView(url: album(pin)?.artworkURL, size: 44, cornerRadius: Design.Corner.small)
        case .playlist:
            MosaicArtworkView(items: state.playlistSongs(pin.key), size: 44)
                .clipShape(RoundedRectangle(cornerRadius: Design.Corner.small))
        case .artist:
            ArtistPhotoView(name: pin.key, size: 44)
        }
    }

    private func title(_ pin: LibraryPin) -> String {
        switch pin.kind {
        case .album: album(pin)?.title ?? pin.key
        case .playlist: state.playlistNames[pin.key] ?? pin.key
        case .artist: pin.key
        }
    }

    private func subtitle(_ pin: LibraryPin) -> String {
        switch pin.kind {
        case .album:
            return "Album · " + (album(pin)?.artistName ?? "")
        case .playlist:
            let count = state.playlistSongs(pin.key).count
            return "Playlist · \(count) \(count == 1 ? "song" : "songs")"
        case .artist:
            return "Artist"
        }
    }
}
