import SwiftUI

// Backend-bound presentation glue: the traced AlbumDetailView and the cover
// artwork helpers, plus the Last.fm settings screen. The Now Playing /
// album screens are the traced designs (AlbumDetailView, NowPlayingView)
// fed with real MediaItems via AlbumPresentation.

// MARK: - Local album → traced album detail

struct LocalAlbumView: View {
    let album: LocalAlbum
    @ObservedObject private var player = MusicBackend.shared.player

    var body: some View {
        let tracks = album.tracks
        let display = AlbumPresentation.makeAlbum(title: album.title,
                                                  artists: album.artistName,
                                                  artworkURL: album.artworkURL,
                                                  tracks: tracks)
        AlbumDetailView(
            album: display,
            onPlay: { start(tracks, shuffled: false) },
            onShuffle: { start(tracks, shuffled: true) },
            onSelectSong: { index in playAt(tracks, index) }
        )
    }

    private func start(_ tracks: [MediaItem], shuffled: Bool) {
        guard !tracks.isEmpty else { return }
        if shuffled && !player.isShuffled { player.toggleShuffle() }
        let first = shuffled ? Int.random(in: 0..<tracks.count) : 0
        Task { try? await player.play(tracks[first], queue: tracks) }
    }

    private func playAt(_ tracks: [MediaItem], _ index: Int) {
        guard tracks.indices.contains(index) else { return }
        Task { try? await player.play(tracks[index], queue: tracks) }
    }
}

// MARK: - Square cover artwork (file URL or remote catalog art)

struct ArtworkView: View {
    let url: URL?
    let size: CGFloat
    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.04))
        .task(id: url?.absoluteString) {
            image = await ArtworkLoader.uiImage(from: url)
        }
    }

    private var placeholder: some View {
        RoundedRectangle(cornerRadius: size * 0.04)
            .fill(Palette.controlBackground)
            .overlay(Image(systemName: "music.note")
                .font(.system(size: size * 0.3))
                .foregroundStyle(.white.opacity(0.4)))
    }
}

/// Loads a track's cover art into a UIImage (for places that need one — the
/// popup bar item, the Now Playing palette background, every grid tile). File
/// URLs read from disk (off the main actor); results are cached in memory per
/// URL, so a screen that shows covers again never re-reads or re-decodes.
/// `preload(urls:)` warms the cache for a whole album grid at once so already
/// extracted covers appear on the first frame instead of popping in late.
@MainActor
enum ArtworkLoader {
    private static var cache: [String: UIImage] = [:]
    private static var inflight: [String: Task<UIImage?, Never>] = [:]

    static func uiImage(from url: URL?) async -> UIImage? {
        guard let url else { return nil }
        let key = url.absoluteString
        if let hit = cache[key] { return hit }
        if let task = inflight[key] { return await task.value }
        let task = Task(priority: .userInitiated) {
            await decode(url: url)
        }
        inflight[key] = task
        let image = await task.value
        inflight.removeValue(forKey: key)
        if let image { cache[key] = image }
        return image
    }

    /// Warm the memory cache for a set of covers (background priority). Safe
    /// to call with the full album list right after the cached library loads.
    static func preload(urls: [URL]) {
        for url in urls where cache[url.absoluteString] == nil {
            Task(priority: .utility) { _ = await uiImage(from: url) }
        }
    }

    private static func decode(url: URL) async -> UIImage? {
        guard let data = await readData(from: url) else { return nil }
        return UIImage(data: data)
    }

    /// The disk read / network fetch — deliberately nonisolated so the heavy
    /// I/O never blocks the main actor.
    private nonisolated static func readData(from url: URL) async -> Data? {
        if url.isFileURL {
            return try? Data(contentsOf: url)
        }
        return (try? await URLSession.shared.data(from: url))?.0
    }

    /// Placeholder glyph used before artwork loads (SF Symbol as an image).
    static var notePlaceholder: UIImage {
        UIImage(systemName: "music.note")?.withTintColor(.white) ?? UIImage()
    }
}

// MARK: - Last.fm settings (credentials set by the user, persisted)

struct BackendSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var settings = LastFMSettings.shared
    @ObservedObject private var scrobbles = MusicBackend.shared.scrobbleService

    @State private var username = ""
    @State private var password = ""
    @State private var message: String?
    @State private var busy = false

    @ObservedObject private var library = MediaLibrary.shared
    @State private var missingTracks: [MediaItem] = []
    @State private var confirmRegenerate = false
    @State private var databaseMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("API key", text: $settings.apiKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Shared secret", text: $settings.apiSecret)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } header: {
                    Text("Last.fm API credentials")
                } footer: {
                    Text("Saved automatically and kept across launches. Get them at last.fm/api/account.")
                }

                databaseSection

                Section("Account") {
                    if let username = scrobbles.username {
                        LabeledContent("Connected as", value: username)
                        Button("Sign out", role: .destructive) {
                            Task {
                                await LastFMClient().signOut()
                                message = "Signed out."
                            }
                        }
                    } else {
                        TextField("Last.fm username", text: $username)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        SecureField("Last.fm password", text: $password)
                        Button(busy ? "Connecting…" : "Connect") {
                            connect()
                        }
                        .disabled(!settings.isConfigured || busy)
                        if !settings.isConfigured {
                            Text("Fill in the API credentials above first.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Last.fm", isPresented: Binding(
                get: { message != nil },
                set: { if !$0 { message = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(message ?? "")
            }
            .alert("Regenerate Database?", isPresented: $confirmRegenerate) {
                Button("Regenerate", role: .destructive) { regenerate() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Re-reads every audio file's tags from scratch and rebuilds Library Database.json. Albums already on screen stay visible while the background scan runs.")
            }
            .alert("Database", isPresented: Binding(
                get: { databaseMessage != nil },
                set: { if !$0 { databaseMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(databaseMessage ?? "")
            }
            .task { missingTracks = LocalLibrary.missingTracks() }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Database maintenance

    /// Settings → Library database: regenerate + missing-song repair.
    private var databaseSection: some View {
        Section {
            Button("Regenerate Database", role: .destructive) {
                confirmRegenerate = true
            }
            .disabled(library.isScanning)
            if library.isScanning {
                HStack(spacing: 8) {
                    ProgressView().controlSize(.small)
                    Text("Scanning files…")
                        .foregroundStyle(.secondary)
                }
            }
            if missingTracks.isEmpty {
                Label("No missing songs", systemImage: "checkmark.circle")
                    .foregroundStyle(.secondary)
            } else {
                Text("\(missingTracks.count) missing \(missingTracks.count == 1 ? "song" : "songs")")
                    .foregroundStyle(.orange)
                ForEach(missingTracks) { song in
                    missingRow(song)
                }
                if missingTracks.count > 1 {
                    Button("Remove all \(missingTracks.count) missing songs", role: .destructive) {
                        deleteMissing(Set(missingTracks.map(\.id)))
                    }
                }
            }
        } header: {
            Text("Library database")
        } footer: {
            Text("Each file's parsed tags live in Library Database.json, inside this app's Files folder. Songs whose audio file was deleted still show here until removed.")
        }
    }

    /// One stale row: what the database thinks exists but the audio file is
    /// gone. Deleting just clears that row — the file itself is already gone.
    private func missingRow(_ song: MediaItem) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(song.title)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(missingSubtitle(song))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)
            Button {
                deleteMissing([song.id])
            } label: {
                Image(systemName: "trash")
                    .foregroundStyle(.red)
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove \(song.title) from database")
        }
    }

    private func missingSubtitle(_ song: MediaItem) -> String {
        let file: String?
        if case .localFile(let url) = song.source {
            file = url.lastPathComponent
        } else {
            file = nil
        }
        let artist: String? = song.artistName.isEmpty ? nil : song.artistName
        return [file, artist].compactMap { $0 }.joined(separator: " — ")
    }

    /// Remove specific stale rows, then re-sync the visible library + search.
    private func deleteMissing(_ ids: Set<String>) {
        guard !ids.isEmpty else { return }
        LocalLibrary.deleteFromDatabase(itemIDs: ids)
        missingTracks = LocalLibrary.missingTracks()
        library.reloadFromDatabase()
    }

    /// Full rebuild: wipe the database + extracted artwork, then force a scan
    /// that re-parses every file's tags in the background and shows the result.
    private func regenerate() {
        missingTracks = []
        Task {
            let (albumCount, trackCount) = await library.regenerateAndRescan()
            databaseMessage = "Database regenerated — \(albumCount) album\(albumCount == 1 ? "" : "s"), \(trackCount) track(s) rescanned."
        }
    }

    private func connect() {
        guard !username.isEmpty, !password.isEmpty else { return }
        busy = true
        message = nil
        Task {
            defer { busy = false }
            do {
                let session = try await LastFMClient().authenticate(username: username, password: password)
                message = "Connected as \(session.username)."
                password = ""
            } catch {
                message = error.localizedDescription
            }
        }
    }
}
