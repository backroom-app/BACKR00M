import TrackerKit
import SwiftUI
import UniformTypeIdentifiers

// The Settings sheet (opened from each tab's ellipsis). The screens it pushes
// live beside it in Views/Settings/: ArchiveView, TrimManagerView,
// ArtworkManagerView, DirectoryListingView, RoadmapView.

// MARK: - Last.fm settings (credentials set by the user, persisted)

struct BackendSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var settings = LastFMSettings.shared
    @ObservedObject private var scrobbles = MusicBackend.shared.scrobbleService
    @ObservedObject private var spotify = SpotifySettings.shared
    @ObservedObject private var spotifyClient = SpotifyClient.shared
    @ObservedObject private var mod = ModSettings.shared


    @State private var username = ""
    @State private var password = ""
    @State private var message: String?
    @State private var busy = false
    @State private var spotifyBusy = false

    @ObservedObject private var library = MediaLibrary.shared
    @State private var missingTracks: [MediaItem] = []
    /// TEMP DEBUG (owner): one-tap staging of the problem-era list.
    /// Delete with the debug Section + DebugEraStaging.swift.
    /// Not private: stageDebugEras() in that file writes them.
    @State var debugEraBusy = false
    @State var debugEraStatus: String?
    @State private var archivedFiles: [LibraryScanner.ArchivedAudioFile] = []
    @State private var confirmRegenerate = false
    @State private var databaseMessage: String?
    @State private var artworkAlbums: [ArtworkStore.AlbumArtworkOptions] = []
    @State private var showFileImporter = false
    @State private var showAlbumMergerSheet = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    settingsPage("Credentials", icon: "key.fill") { lastFMSection; spotifySection }
                    settingsPage("Customization", icon: "paintpalette.fill") { modSettingsSection }
                    NavigationLink { ModulesScreen() } label: { settingsTile("Modules", icon: "puzzlepiece.extension.fill") }
                }
                Section {
                    settingsPage("Files", icon: "folder.fill") { filesSection }
                    settingsPage("Metadata", icon: "tag.fill") { metadataSection }
                    NavigationLink { ArchiveView() } label: { settingsTile("Deleted Songs", icon: "trash.fill", detail: archivedFiles.isEmpty ? "" : "\(archivedFiles.count)") }
                    settingsPage("Fix Songs", icon: "wrench.and.screwdriver.fill") { fixSongsSection }
                }
                Section {
                    NavigationLink { RoadmapView() } label: { settingsTile("Changelog", icon: "list.bullet.rectangle.fill") }
                    NavigationLink { LegalListView() } label: { settingsTile("Legal", icon: "doc.text.fill") }
                    if let url = URL(string: "mailto:developer@example.com?subject=Feedback") {
                        Link(destination: url) { settingsTile("Suggest a feature/change", icon: "envelope.fill") }
                    }
                }
                // TEMP DEBUG (owner): one-tap staging of the problem-era
                // list → Library + offline. Delete with the state above +
                // the extension at the bottom of this file when done.
                Section {
                    Button(debugEraBusy ? "Staging debug eras…" : "DEBUG: Stage problem eras (offline)") {
                        stageDebugEras()
                    }
                    .disabled(debugEraBusy)
                    if let debugEraStatus {
                        Text(debugEraStatus)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("TEMP DEBUG — delete me")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .usesToolbarBackgroundSetting()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            // White, always: never the tab tint (the leak
                            // that painted it red).
                            .foregroundStyle(.white)
                    }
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
            // Cancel must read as Cancel, not as an app-accent action: the
            // app-wide `.tint(ModSettings.themeRed)` is scoped onto the TabView
            // and reaches alert buttons, painting Cancel red (or blue when the
            // theme is blue). Apple's own alerts tint only the DESTRUCTIVE
            // button; the rest are neutral. `.tint(.primary)` here is scoped to
            // this alert only, so the destructive Regenerate stays red.
            .tint(.primary)
            .alert("Database", isPresented: Binding(
                get: { databaseMessage != nil },
                set: { if !$0 { databaseMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(databaseMessage ?? "")
            }
            .fileImporter(
                isPresented: $showFileImporter,
                allowedContentTypes: [.audio, .zip, .folder],
                allowsMultipleSelection: true
            ) { result in
                guard case .success(let urls) = result, !urls.isEmpty else { return }
                Task {
                    var totalImported = 0
                    for url in urls {
                        totalImported += (try? await LibraryScanner.importAnyItem(from: url)) ?? 0
                    }
                    await library.refresh(forceScan: true)
                    databaseMessage = "Imported \(totalImported) audio file\(totalImported == 1 ? "" : "s")."
                }
            }
            .sheet(isPresented: $showAlbumMergerSheet) {
                AlbumMergerSheet(sourceAlbum: nil)
            }
            .task {
                // Don't snapshot the missing list mid-scan: every file reads
                // as missing until the scan lands. It recomputes below.
                if !library.isScanning {
                    missingTracks = DatabaseStore.missingTracks()
                }
                // Count rows only (the pushed Archive/Artwork managers
                // load their own full lists on open).
                archivedFiles = LibraryScanner.listArchivedFiles()
                artworkAlbums = ArtworkStore.artworkChoicesModel().filter { $0.hasChoices }
            }
            .onChange(of: library.isScanning) { _, scanning in
                if !scanning {
                    missingTracks = DatabaseStore.missingTracks()
                    archivedFiles = LibraryScanner.listArchivedFiles()
                    artworkAlbums = ArtworkStore.artworkChoicesModel().filter { $0.hasChoices }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Mod Settings

    private var lastFMSection: some View {
        Section {
            // Last.fm: ONE section, not two. Credentials and the
            // account sign-in used to be separate sections, with
            // Spotify / Mod / artwork wedged between them, so the
            // whole Last.fm flow was scattered across the screen.
            TextField("API key", text: $settings.apiKey)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            SecureField("Secret", text: $settings.apiSecret)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            if let username = scrobbles.username {
                LabeledContent("Connected as", value: username)
                Button("Sign out", role: .destructive) {
                    Task {
                        await LastFMClient().signOut()
                        message = "Signed out."
                    }
                }
            } else {
                TextField("last.fm username", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("last.fm password", text: $password)
                Button(busy ? "Connecting…" : "Connect") {
                    connect()
                }
                .buttonStyle(.universal)
                .disabled(!settings.isConfigured || busy)
                .universalButtonRow()
                if !settings.isConfigured {
                    Text("Fill in API key & Secret")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        } header: {
            Text("Last.fm")
        } footer: {
            Text("Logs every song you play to your Last.fm profile (scrobbling). Create an API key and secret at [last.fm/api/account](https://www.last.fm/api/account)")
                .tint(ModSettings.themeRed)
        }
    }


    /// The feature switches the owner asked for, in one place:
    /// lock-screen lyrics, artist logos, animated-cover pin — plus the
    /// stem-cache management.
    private var modSettingsSection: some View {
        Section {
            // OWNER REQUEST: every switch carries a one-line description of
            // what it actually does, so the section is self-documenting.
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Fetch lyrics for offline songs", isOn: $mod.fetchOfflineLyrics)
                    .tint(.green)
                settingDescription("Look up lyrics online for downloaded songs. Off keeps only lyrics already saved, attached or in the file")
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Lockscreen lyrics", isOn: $mod.lockScreenLyrics)
                    // Switches stay system green — never the tab tint.
                    .tint(.green)
                settingDescription("Time synced lyrics show on lock screen with fullscreen animated album art")
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Hide iOS 27 toolbar background", isOn: $mod.hideToolbarBackground)
                    .tint(.green)
                settingDescription("Hides the rectangle background behind the toolbar across the app")
            }
            VStack(alignment: .leading, spacing: 3) {
                // The system color picker: a plain row with the standard color well.
                ColorPicker("Accent Color", selection: $mod.accentColor, supportsOpacity: false)
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Use animated album art as wallpaper", isOn: $mod.pinAnimatedArtwork)
                    .tint(.green)
                settingDescription("Whenever the app is open it displays the same animated album art regardless of what song is playing")
                if mod.pinAnimatedArtwork {
                    pinnedCoverRow
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Waveform playback bar in Now Playing", isOn: $mod.waveformScrubber)
                    .tint(.green)
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Skip downloads for older track [v#] versions", isOn: $mod.downloadLatestVersion)
                    .tint(.green)
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Disable colorful context menus", isOn: $mod.plainContextMenus)
                    .tint(.green)
                settingDescription("Context menus render monochrome white instead of the red/blue accent color.")
            }
            LibraryPreviewCardView()
                .frame(height: 220)
                .listRowInsets(EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))
            VStack(alignment: .leading, spacing: 3) {
                Picker("Library grid", selection: $mod.libraryGridColumns) {
                    Text("2 columns").tag(2)
                    Text("3 columns").tag(3)
                    Text("4 columns").tag(4)
                }
                .pickerStyle(.segmented)
                settingDescription("2 columns show album + artist names under each cover. 3 columns show shrunken names. 4 columns show mini names.")
            }
        } header: {
            Text("Mod settings")
        } footer: {
            Text("Lyrics display with no account.")
        }
    }

    // MARK: - Files, Imports & Folder Browser

    // MARK: - Files & Organization

    /// Red icon + white text, the Settings-wide row language. Only for
    /// rows that already had an icon — icon-less rows stay icon-less.
    private func settingsLabel(_ title: String, icon: String) -> some View {
        Label {
            Text(title).foregroundStyle(.white)
        } icon: {
            Image(systemName: icon).foregroundStyle(ModSettings.themeRed)
        }
    }

    private var filesSection: some View {
        Section {
            Button {
                showFileImporter = true
            } label: {
                HStack {
                    settingsLabel("Import audio, folders, or zip files", icon: "square.and.arrow.down.on.square")
                    Spacer()
                    // A popover, not a push — points up, not right.
                    Image(systemName: "chevron.up")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)
            NavigationLink {
                DirectoryListingView(directoryURL: DatabaseStore.folder, isRoot: true)
                    .navigationTitle("Music files")
                    .navigationBarTitleDisplayMode(.inline)
                    .usesToolbarBackgroundSetting()
            } label: {
                HStack {
                    settingsLabel("Manage Music files", icon: "folder")
                    Spacer()
                    Text("\(songCount) song\(songCount == 1 ? "" : "s")")
                        .foregroundStyle(.secondary)
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Auto Download Library", isOn: $mod.autoDownloadLibrary)
                    .tint(.green)
                settingDescription("Downloads every streamed song in your library and playlists to this device, and keeps downloading new ones as they appear. Uses cellular data when Wi-Fi isn't available.")
            }
            VStack(alignment: .leading, spacing: 3) {
                Picker("Songs to preload", selection: $mod.preloadWindow) {
                    Text("Off").tag(0)
                    Text("1").tag(1)
                    Text("3").tag(3)
                    Text("5").tag(5)
                    Text("10").tag(10)
                }
                .pickerStyle(.segmented)
                settingDescription("How many streamed songs before and after the current one are downloaded ahead of time, so skipping and reopening the app start instantly. They are kept for the session and cleaned up next launch.")
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Only preload on Wi-Fi", isOn: $mod.preloadWifiOnly)
                    .tint(.green)
                settingDescription("Waits for Wi-Fi instead of using cellular data or a hotspot to preload.")
            }
        } footer: {
            Text("Import single songs, folders, or leaked .zip archives. Each file's parsed tags live in Library Database.json, inside this app's Files folder.")
        }
    }

    private var metadataSection: some View {
        Section {
            NavigationLink {
                ArtworkManagerView()
            } label: {
                HStack {
                    settingsLabel("Album artwork", icon: "photo.on.rectangle.angled")
                    Spacer()
                    Text(artworkAlbums.isEmpty ? "" : "\(artworkAlbums.count)")
                        .foregroundStyle(.secondary)
                }
            }
            if !mergeSuggestionGroups.isEmpty {
                NavigationLink {
                    AlbumMergerView()
                        .navigationTitle("Merge Albums")
                        .navigationBarTitleDisplayMode(.inline)
                } label: {
                    HStack {
                        settingsLabel("Merge split albums…", icon: "arrow.triangle.merge")
                        Spacer()
                        Text("\(mergeSuggestionGroups.count) potential")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    private var fixSongsSection: some View {
        Section {
            Button {
                confirmRegenerate = true
            } label: {
                HStack {
                    settingsLabel("Manage missing songs", icon: "externaldrive")
                    Spacer()
                    if !library.isScanning, missingTracks.isEmpty {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    } else {
                        Text("\(missingTracks.count) missing")
                            .foregroundStyle(.orange)
                    }
                    // Buttons get no automatic chevron — add one so it
                    // reads as tappable like the rows around it. An action,
                    // not a push, so it points down.
                    Image(systemName: "chevron.down")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)
            .disabled(library.isScanning)
            if library.isScanning {
                Text("Scanning files…")
                    .foregroundStyle(.secondary)
                // While the first scan is still running, every file looks
                // "missing" — say so instead of flashing the whole library
                // orange. The real missing list lands when the scan ends.
                Text("Reloading songs…")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(missingTracks) { song in
                    missingRow(song)
                }
                if missingTracks.count > 1 {
                    Button("Remove all \(missingTracks.count) missing songs", role: .destructive) {
                        deleteMissing(Set(missingTracks.map(\.id)))
                    }
                }
            }
            NavigationLink {
                TrimManagerView()
            } label: {
                HStack {
                    settingsLabel("Trim silence", icon: "scissors")
                }
            }
        }
    }

    private func settingsPage<Content: View>(_ title: String, icon: String, @ViewBuilder content: @escaping () -> Content) -> some View {
        NavigationLink {
            Form { content() }
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .usesToolbarBackgroundSetting()
        } label: {
            settingsTile(title, icon: icon)
        }
    }

    private func settingsTile(_ title: String, icon: String, detail: String = "") -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 29, height: 29)
                .background(ModSettings.themeRed, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            Text(title).foregroundStyle(.white)
            Spacer()
            if !detail.isEmpty {
                Text(detail).foregroundStyle(.secondary)
            }
        }
    }

    /// Every song in the library, for the Manage row's trailing status.
    private var songCount: Int {
        library.albums.reduce(0) { $0 + $1.tracks.count }
    }

    /// Fuzzy split-album groups for the Merge row's trailing status
    /// (same title-fold as the merger sheet's suggestions).
    private var mergeSuggestionGroups: [[LocalAlbum]] {
        AlbumMergeSuggestions.suggestionGroups(in: library.albums)
    }

    // MARK: - Archive Manager (list lives in ArchiveView, pushed — the
    // main Settings screen only shows the count row).

    // MARK: - More (roadmap + suggestions)

    /// The grey explanatory line under a Mod Settings toggle.
    private func settingDescription(_ text: String) -> some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Pin picker: which song's animated cover the lock screen keeps.
    /// Nothing chosen = per-track behavior (no default pin).
    @ViewBuilder
    private var pinnedCoverRow: some View {
        if let label = mod.pinnedArtworkLabel {
            HStack {
                Text("Pinned: \(label)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer()
                Button("Clear") { mod.pinnedArtworkTrack = nil }
                    .font(.footnote)
            }
        } else {
            Text("No cover chosen — each song shows its own (or none).")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        Button("Use current song") {
            guard let current = MusicBackend.shared.player.currentTrack else { return }
            mod.pinnedArtworkTrack = current
            Task {
                await AnimatedArtworkService.shared.prepare(for: current)
                MusicBackend.shared.player.republishNowPlaying()
            }
        }
        .font(.footnote)
        .disabled(MusicBackend.shared.player.currentTrack == nil)
    }

    // MARK: - Spotify search ranking

    /// Spotify is not a source and not a login — it only orders the catalog,
    /// so this section is explicit about that. Nothing here can play or show a
    /// track that the app's own providers cannot.
    private var spotifySection: some View {
        Section {
            TextField("Client ID", text: $spotify.clientID)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            SecureField("Client Secret", text: $spotify.clientSecret)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if spotify.isConfigured, spotifyClient.lastError == nil {
                Label("Connected", systemImage: "checkmark.circle")
                    .foregroundStyle(.green)
                Button("Disconnect", role: .destructive) {
                    spotify.isEnabled = false
                }
            } else {
                if let error = spotifyClient.lastError, spotify.isEnabled || spotifyBusy {
                    Label(error, systemImage: "exclamationmark.triangle")
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
                Button(spotifyBusy ? "Connecting…" : "Connect") {
                    connectSpotify()
                }
                .buttonStyle(.universal)
                .disabled(spotifyBusy)
                .universalButtonRow()
            }
        } header: {
            Text("Spotify")
        } footer: {
            Text("Orders your search results the way Spotify ranks them, so the song you meant shows up first. Nothing plays from Spotify. Create a client ID and secret at [developer.spotify.com/dashboard](https://developer.spotify.com/dashboard)")
                .tint(ModSettings.themeRed)
        }
    }
}

extension BackendSettingsView {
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
        DatabaseStore.deleteFromDatabase(itemIDs: ids)
        missingTracks = DatabaseStore.missingTracks()
    }

    /// Full rebuild: wipe the database + extracted artwork, then force a scan
    /// that re-parses every file's tags in the background.
    private func regenerate() {
        DatabaseStore.regenerateDatabase()
        missingTracks = []
        Task {
            await library.refresh(forceScan: true)
            let count = library.albums.count
            let trackCount = library.albums.reduce(0) { $0 + $1.tracks.count }
            databaseMessage = "Database regenerated — \(count) album\(count == 1 ? "" : "s"), \(trackCount) track(s) rescanned."
        }
    }

    private func connectSpotify() {
        spotifyBusy = true
        Task {
            spotify.isEnabled = await spotifyClient.connect()
            spotifyBusy = false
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
