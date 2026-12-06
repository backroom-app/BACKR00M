import SwiftUI

@MainActor
final class LibraryPins: ObservableObject {
    static let shared = LibraryPins()
    private static let key = "amr.libraryPins.v1"

    @Published private(set) var pins: [LibraryPin]

    private init() {
        pins = LibraryPinList.decode(FileDefaults.shared.stringArray(forKey: Self.key) ?? [])
    }

    var canPin: Bool { LibraryPinList.canPin(shown) }

    private var shown: [LibraryPin] {
        let library = MediaLibrary.shared
        guard library.isFullyLoaded, !library.isScanning else { return pins }
        let state = LibraryState.shared
        return LibraryPinList.keeping(pins) { pin in
            switch pin.kind {
            case .album: library.albums.contains { $0.id == pin.key }
            case .playlist: state.playlistNames[pin.key] != nil
            case .artist: LibraryListsMemo.shared.artists(state).contains { $0.name == pin.key }
            }
        }
    }

    func isPinned(_ pin: LibraryPin) -> Bool { pins.contains(pin) }

    func pin(_ pin: LibraryPin, at index: Int? = nil) {
        save(LibraryPinList.pinning(pin, in: LibraryPinList.makingRoom(in: pins, shown: shown), at: index))
    }

    func unpin(_ pin: LibraryPin) {
        save(LibraryPinList.unpinning(pin, in: pins))
    }

    func reorder(_ ids: [String]) {
        save(LibraryPinList.reordering(ids, in: pins))
    }

    func drop(_ payloads: [String]) -> Bool {
        let kept = LibraryPinList.makingRoom(in: pins, shown: shown)
        let next = LibraryPinList.dropping(payloads, in: kept)
        guard next != kept else { return false }
        save(next)
        return true
    }

    private func save(_ next: [LibraryPin]) {
        guard next != pins else { return }
        withAnimation(.smooth(duration: 0.3)) { pins = next }
        FileDefaults.shared.set(LibraryPinList.encode(next), forKey: Self.key)
    }
}

struct PinMenuItem: View {
    enum Spot { case pin, unpin }

    let pin: LibraryPin
    let spot: Spot
    @ObservedObject private var pins = LibraryPins.shared

    var body: some View {
        let pinned = pins.isPinned(pin)
        switch spot {
        case .pin:
            if !pinned {
                Button { pins.pin(pin) } label: {
                    Label("Pin \(pin.kind.noun)", systemImage: "pin")
                }
                .disabled(!pins.canPin)
            }
        case .unpin:
            if pinned {
                Divider()
                Button { pins.unpin(pin) } label: {
                    Label("Unpin \(pin.kind.noun)", systemImage: "pin.slash")
                }
            }
        }
    }
}

struct PlaylistMenu: View {
    let id: String
    private let state = LibraryState.shared

    var body: some View {
        let songs = state.playlistSongs(id)
        let pin = LibraryPin(kind: .playlist, key: id)
        Group {
            Button { StartPlayback.album(songs, shuffled: false) } label: { Label("Play", systemImage: "play.fill") }
                .disabled(songs.isEmpty)
            Button { StartPlayback.album(songs, shuffled: true) } label: { Label("Shuffle", systemImage: "shuffle") }
                .disabled(songs.isEmpty)
            Divider()
            PinMenuItem(pin: pin, spot: .pin)
            PinMenuItem(pin: pin, spot: .unpin)
        }
    }
}

struct ArtistMenu: View {
    let name: String
    private let state = LibraryState.shared

    var body: some View {
        let songs = LibraryListsMemo.shared.libraryTracks(state).filter { $0.libraryArtist == name }
        let pin = LibraryPin(kind: .artist, key: name)
        Group {
            Button { StartPlayback.album(songs, shuffled: false) } label: { Label("Play", systemImage: "play.fill") }
            Button { StartPlayback.album(songs, shuffled: true) } label: { Label("Shuffle", systemImage: "shuffle") }
            Divider()
            PinMenuItem(pin: pin, spot: .pin)
            PinMenuItem(pin: pin, spot: .unpin)
        }
    }
}
