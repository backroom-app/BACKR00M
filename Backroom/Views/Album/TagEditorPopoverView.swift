import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

// MARK: - B2: In-App Tag & Artwork Override Editor (Popover)

struct TagEditorPopoverView: View {
    enum Mode {
        case track(MediaItem)
        case album(LocalAlbum)
    }

    let mode: Mode
    var opensPhotos = false
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var artistName: String = ""
    @State private var albumTitle: String = ""
    @State private var albumArtistName: String = ""
    @State private var trackNumberText: String = ""
    @State private var discNumberText: String = ""
    @State private var genre: String = ""
    @State private var yearText: String = ""
    @State private var customArtworkPath: String?
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var coverTask: Task<Void, Never>?
    @State private var pickingPhoto = false

    private var isSingleTrack: Bool {
        if case .track = mode { return true }
        return false
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Artwork") {
                    ArtworkView(
                        url: previewArtworkURL,
                        size: 68
                    )
                }

                ListActionSection {
                    HStack(spacing: Design.Space.m) {
                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            Label("Choose from Photos", icon: "photo.on.rectangle")
                        }
                        .buttonStyle(.glassPill)
                        Button {
                            pasteArtworkFromClipboard()
                        } label: {
                            Label("Paste Image", icon: "doc.on.clipboard")
                        }
                        .buttonStyle(.glassPill)
                    }
                }

                Section(isSingleTrack ? "Song & Album Tags" : "Album Batch Tags") {
                    if isSingleTrack {
                        LabeledContent("Title") {
                            TextField("Song Title", text: $title)
                                .multilineTextAlignment(.trailing)
                        }
                        LabeledContent("Artist") {
                            TextField("Track Artist", text: $artistName)
                                .multilineTextAlignment(.trailing)
                        }
                    }
                    LabeledContent("Album") {
                        TextField("Album Title", text: $albumTitle)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Album Artist") {
                        TextField("Album Artist", text: $albumArtistName)
                            .multilineTextAlignment(.trailing)
                    }
                    if isSingleTrack {
                        LabeledContent("Track #") {
                            TextField("—", text: $trackNumberText)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                        }
                        LabeledContent("Disc #") {
                            TextField("1", text: $discNumberText)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                        }
                    }
                    LabeledContent("Genre") {
                        TextField("Hip-Hop/Rap, Pop…", text: $genre)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Year") {
                        TextField("2026", text: $yearText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                }

                ListActionSection {
                    Button("Reset to Embedded File Tags", role: .destructive) {
                        resetOverrides()
                    }
                    .buttonStyle(.glassPill)
                }
            }
            .listBoxGap()
            .navigationTitle(isSingleTrack ? "Edit Song Tags" : "Edit Album Tags")
            .navigationBarTitleDisplayMode(.inline)
            .hidesToolbarBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveOverrides()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                populateInitialValues()
                pickingPhoto = opensPhotos
            }
            .photosPicker(isPresented: $pickingPhoto, selection: $selectedPhotoItem, matching: .images)
            .onChange(of: selectedPhotoItem) { _, newItem in
                guard let newItem else { return }
                selectedPhotoItem = nil
                storeCustomCover { try? await newItem.loadTransferable(type: Data.self) }
            }
        }
        .tint(nil)
        // Explicit popover size in BOTH dimensions: width-only sizing is
        // what collapsed the popover into the clipped box. The Form scrolls
        // if content ever exceeds the height.
        .frame(idealWidth: Design.Album.tagEditorWidth, idealHeight: Design.Album.tagEditorHeight)
        .preferredColorScheme(.dark)
    }

    private var previewArtworkURL: URL? {
        if let customArtworkPath {
            return URL(fileURLWithPath: customArtworkPath)
        }
        switch mode {
        case .track(let item): return item.artworkURL
        case .album(let album): return album.artworkURL
        }
    }

    private func populateInitialValues() {
        switch mode {
        case .track(let item):
            title = item.title
            artistName = item.artistName
            albumTitle = item.albumTitle ?? ""
            albumArtistName = item.albumArtistName ?? item.artistName
            trackNumberText = item.trackNumber.map(String.init) ?? ""
            discNumberText = item.discNumber.map(String.init) ?? ""
            genre = item.genre ?? ""
            yearText = item.year.map(String.init) ?? ""
            customArtworkPath = DatabaseStore.tagOverride(for: item)?.customArtworkPath
        case .album(let album):
            albumTitle = album.title
            albumArtistName = album.artistName
            genre = album.tracks.compactMap(\.genre).first ?? ""
            yearText = album.tracks.compactMap(\.year).first.map(String.init) ?? ""
            if let first = album.tracks.first {
                customArtworkPath = DatabaseStore.tagOverride(for: first)?.customArtworkPath
            }
        }
    }

    private func pasteArtworkFromClipboard() {
        guard let cover = AlbumEdits.pastedCover() else { return }
        storeCustomCover(cover)
    }

    private func storeCustomCover(_ makeData: @escaping @Sendable () async -> Data?) {
        let title = albumTitle
        let disc = Int(discNumberText) ?? 1
        coverTask?.cancel()
        coverTask = Task {
            let stored = await AlbumEdits.storeCover(albumTitle: title, disc: disc, makeData)
            guard !Task.isCancelled, let stored else { return }
            customArtworkPath = stored.path
        }
    }

    private func saveOverrides() {
        switch mode {
        case .track(let item):
            let ov = DatabaseStore.TagOverride(
                title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                artistName: artistName.trimmingCharacters(in: .whitespacesAndNewlines),
                albumTitle: albumTitle.trimmingCharacters(in: .whitespacesAndNewlines),
                albumArtistName: albumArtistName.trimmingCharacters(in: .whitespacesAndNewlines),
                discNumber: Int(discNumberText),
                trackNumber: Int(trackNumberText),
                genre: genre.trimmingCharacters(in: .whitespacesAndNewlines),
                year: Int(yearText),
                customArtworkPath: customArtworkPath
            )
            LibraryState.shared.apply(.tags([item.id: ov]))
        case .album(let album):
            let current = DatabaseStore.loadTagOverrides()
            var updates: [String: DatabaseStore.TagOverride?] = [:]
            let cleanAlbum = albumTitle.trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanAlbumArtist = albumArtistName.trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanGenre = genre.trimmingCharacters(in: .whitespacesAndNewlines)
            let parsedYear = Int(yearText)
            for track in album.tracks {
                var ov = current[DatabaseStore.overrideKey(for: track)] ?? DatabaseStore.TagOverride()
                if !cleanAlbum.isEmpty { ov.albumTitle = cleanAlbum }
                if !cleanAlbumArtist.isEmpty { ov.albumArtistName = cleanAlbumArtist }
                if !cleanGenre.isEmpty { ov.genre = cleanGenre }
                if let parsedYear { ov.year = parsedYear }
                if let customArtworkPath { ov.customArtworkPath = customArtworkPath }
                updates[track.id] = .some(ov)
            }
            LibraryState.shared.apply(.tags(updates))
        }
        Task {
            await LibraryWriter.settled()
            await MediaLibrary.shared.refresh()
            dismiss()
        }
    }

    private func resetOverrides() {
        switch mode {
        case .track(let item):
            let cleared: [String: DatabaseStore.TagOverride?] = [item.id: nil]
            LibraryState.shared.apply(.tags(cleared))
            Task {
                await LibraryWriter.settled()
                await MediaLibrary.shared.refreshAfterTagEdit()
            }
        case .album(let album):
            AlbumEdits.resetTags(of: album)
        }
        dismiss()
    }
}
