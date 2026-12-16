import SwiftUI
import TrackerKit

@MainActor
final class LibraryPins: ObservableObject {
    static let shared = LibraryPins()
    private static let key = "amr.libraryPins.v1"

    private static let historyFile = SavedFile<[String]>("Pin History.json", format: .json)

    @Published private(set) var pins: [LibraryPin]
    @Published private(set) var history: [LibraryPin]

    private init() {
        pins = LibraryPinList.decode(FileDefaults.shared.stringArray(forKey: Self.key) ?? [])
        history = LibraryPinList.decodeHistory(Self.historyFile.value ?? [])
    }

    var canPin: Bool { LibraryPinList.canPin(shown) }

    var current: [LibraryPin] { shown }

    var earlier: [LibraryPin] {
        let older = LibraryPinList.earlier(history, pins: pins)
        return settled ? LibraryPinList.keeping(older) { exists($0) } : older
    }

    private var settled: Bool {
        let state = LibraryState.shared
        return state.isLoaded && !state.isScanning
    }

    private func exists(_ pin: LibraryPin) -> Bool {
        let state = LibraryState.shared
        switch pin.kind {
        case .album: return state.albums[pin.key] != nil
        case .playlist: return state.playlistNames[pin.key] != nil
        case .artist: return state.artists().contains { $0.name == pin.key }
        }
    }

    private var shown: [LibraryPin] {
        guard settled else { return pins }
        return LibraryPinList.keeping(pins) { exists($0) }
    }

    func isPinned(_ pin: LibraryPin) -> Bool { pins.contains(pin) }

    func pin(_ pin: LibraryPin, at index: Int? = nil) {
        save(LibraryPinList.pinning(pin, in: LibraryPinList.makingRoom(in: pins, shown: shown), at: index))
    }

    func unpin(_ pin: LibraryPin) {
        if pins.contains(pin) { remember(pin) }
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

    private func remember(_ pin: LibraryPin) {
        let next = LibraryPinList.remembering(pin, in: history)
        history = next
        Self.historyFile.save(LibraryPinList.encode(next))
    }

    private func save(_ next: [LibraryPin]) {
        guard next != pins else { return }
        withAnimation(.smooth(duration: 0.3)) { pins = next }
        FileDefaults.shared.set(LibraryPinList.encode(next), forKey: Self.key)
    }
}

@MainActor
final class PinEditMode: ObservableObject {
    static let shared = PinEditMode()
    @Published var editing = false
    @Published var showingHistory = false
}

struct PinManageMenuItems: View {
    let pin: LibraryPin
    @ObservedObject private var pins = LibraryPins.shared

    var body: some View {
        if pins.isPinned(pin) {
            Button {
                withAnimation(.smooth(duration: 0.3)) { PinEditMode.shared.editing = true }
            } label: {
                Label("Edit Pins", icon: "pencil")
            }
            Button { PinEditMode.shared.showingHistory = true } label: {
                Label("Pin History", icon: "clock.arrow.circlepath")
            }
        }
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
                    Label("Pin \(pin.kind.noun)", menuIcon: "pin")
                }
                .disabled(!pins.canPin)
            }
        case .unpin:
            if pinned {
                Divider()
                Button { pins.unpin(pin) } label: {
                    Label("Unpin \(pin.kind.noun)", menuIcon: "pin.slash")
                }
            }
        }
    }
}

struct PlaylistMenu: View {
    let id: String
    var managesPins = false
    private let state = LibraryState.shared

    var body: some View {
        let songs = state.playlistSongs(id)
        let pin = LibraryPin(kind: .playlist, key: id)
        Group {
            Button { StartPlayback.album(songs, shuffled: false) } label: { Label("Play", icon: "play.fill") }
                .disabled(songs.isEmpty)
            Button { StartPlayback.album(songs, shuffled: true) } label: { Label("Shuffle", icon: "shuffle") }
                .disabled(songs.isEmpty)
            Divider()
            PinMenuItem(pin: pin, spot: .pin)
            PinMenuItem(pin: pin, spot: .unpin)
            if managesPins { PinManageMenuItems(pin: pin) }
            if let playlistID = UUID(uuidString: id) {
                Divider()
                Button { PlaylistActions.askRename(playlistID) } label: { Label("Rename", icon: "pencil") }
                Button(role: .destructive) { PlaylistActions.delete(playlistID) } label: {
                    DestructiveMenuLabel("Delete Playlist", menuIcon: "trash")
                }
            }
        }
    }
}

struct ArtistMenu: View {
    enum From {
        case library
        case search
        case tracker(Artist)

        var place: ArtistMenuPlace {
            switch self {
            case .library: .library
            case .search: .search
            case .tracker: .trackers
            }
        }
    }

    let name: String
    var from: From = .library
    var managesPins = false
    private let state = LibraryState.shared

    var body: some View {
        let songs = state.songs(byArtist: name)
        let pin = LibraryPin(kind: .artist, key: name)
        Group {
            Button { play(owned: songs, shuffled: false) } label: { Label("Play", icon: "play.fill") }
            Button { play(owned: songs, shuffled: true) } label: { Label("Shuffle", icon: "shuffle") }
            if !songs.isEmpty {
                Divider()
                PinMenuItem(pin: pin, spot: .pin)
                PinMenuItem(pin: pin, spot: .unpin)
                if managesPins { PinManageMenuItems(pin: pin) }
            }
        }
    }

    private func play(owned: [MediaItem], shuffled: Bool) {
        let artist = name
        let from = from
        Task { @MainActor in
            let songs = await from.place.songs { source in
                await ArtistMenu.songs(of: artist, from: source, origin: from, owned: owned)
            }
            guard !songs.isEmpty else { return }
            StartPlayback.album(songs, shuffled: shuffled)
        }
    }

    private static func songs(of artist: String, from source: ArtistSongSource,
                              origin: From, owned: [MediaItem]) async -> [MediaItem] {
        switch source {
        case .library:
            return owned
        case .apple:
            guard let found = await ArtistPageLink.find(artist),
                  let content = try? await SearchService.shared.artistContent(for: found) else { return [] }
            return content.songs
        case .tracker:
            guard case .tracker(let sheet) = origin else { return [] }
            return await TrackerSongs.playable(for: sheet)
        }
    }
}
