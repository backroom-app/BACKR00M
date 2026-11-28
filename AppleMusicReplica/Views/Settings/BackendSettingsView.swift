import TrackerKit
import SwiftUI
import UniformTypeIdentifiers

// The Settings sheet (opened from each tab's ellipsis). The screens it pushes
// live beside it in Views/Settings/: ArchiveView, TrimManagerView,
// ArtworkManagerView, DirectoryListingView, RoadmapView.

// MARK: - Last.fm settings (credentials set by the user, persisted)

struct BackendSettingsView: View {
    var embedded = false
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
    /// TEMP DEBUG (owner): one-tap staging of the problem-era list.
    /// Delete with the debug Section + DebugEraStaging.swift.
    /// Not private: stageDebugEras() in that file writes them.
    @State var debugEraBusy = false
    @State var debugEraStatus: String?
    @State private var databaseMessage: String?
    @State private var showFileImporter = false
    @State private var showAlbumMergerSheet = false

    var body: some View {
        if embedded {
            settingsForm
        } else {
            NavigationStack { settingsForm }
        }
    }

    private var settingsForm: some View {
            Form {
                Section {
                    settingsPage("Credentials", icon: "key.fill") { lastFMSection; spotifySection }
                    settingsPage("General", icon: "paintpalette.fill") { modSettingsSection; appearanceSection }
                    NavigationLink { ModulesScreen() } label: { settingsTile("Modules", icon: "puzzlepiece.extension.fill") }
                }
                Section {
                    NavigationLink { RoadmapView() } label: { settingsTile("Changelog", icon: "list.bullet.rectangle.fill") }
                    NavigationLink { LegalListView() } label: { settingsTile("Legal", icon: "doc.text.fill") }
                    ZoomLabRow { settingsTile("Zoom Lab", icon: "square.grid.2x2.fill") }
                    if let url = URL(string: "mailto:developer@example.com?subject=Feedback") {
                        Link(destination: url) { settingsTile("Suggest a feature/change", icon: "envelope.fill") }
                    }
                } footer: {
                    Text(BuildStamp.text)
                }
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
            .listBoxGap()
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .usesToolbarBackgroundSetting()
            .floatingUniversalButton("Import audio") {
                showFileImporter = true
            }
            .toolbar {
                if !embedded {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            // White, always: never the tab tint (the leak
                            // that painted it red).
                            .foregroundStyle(.white)
                    }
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
        .tint(nil)
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var lastFMSection: some View {
        Section {
            TextField("API key", text: $settings.apiKey)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            SecureField("Secret", text: $settings.apiSecret)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            if let username = scrobbles.username {
                LabeledContent("Connected as", value: username)
            } else {
                TextField("last.fm username", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("last.fm password", text: $password)
            }
        } header: {
            Text("Last.fm")
        }
        ListActionSection {
            Group {
                if scrobbles.username != nil {
                    DestructiveButton("Sign out") {
                        Task {
                            await LastFMClient().signOut()
                            message = "Signed out."
                        }
                    }
                } else {
                    Button(busy ? "Connecting…" : settings.isConfigured ? "Connect" : "Fill in API key & Secret") {
                        connect()
                    }
                    .buttonStyle(.universal)
                    .disabled(!settings.isConfigured || busy)
                }
            }
        } footer: {
            Text("Logs every song you play to your Last.fm profile (scrobbling). Create an API key and secret at [last.fm/api/account](https://www.last.fm/api/account)")
                .tint(ModSettings.accent)
        }
    }


    private var modSettingsSection: some View {
        Section {
            SettingRow {
                Toggle("Lockscreen lyrics", isOn: $mod.lockScreenLyrics)
                settingDescription("Time synced lyrics show on lock screen with fullscreen animated album art")
            }
            SettingRow {
                Toggle("Fetch lyrics for offline songs", isOn: $mod.fetchOfflineLyrics)
                settingDescription("Look up lyrics online for downloaded songs. Off keeps only lyrics already saved, attached or in the file")
            }
            LibrarySettingPreview(part: .grid)
            SettingRow(title: "Library grid") {
                Picker("Library grid", selection: $mod.libraryGridColumns) {
                    Text("2 columns").tag(2)
                    Text("3 columns").tag(3)
                    Text("4 columns").tag(4)
                }
                .pickerStyle(.segmented)
                settingDescription("2 columns show album + artist names under each cover. 3 columns show shrunken names. 4 columns show mini names.")
            }
            SettingRow {
                Toggle("Use animated album art as wallpaper", isOn: $mod.pinAnimatedArtwork)
                settingDescription("Whenever the app is open it displays the same animated album art regardless of what song is playing")
                if mod.pinAnimatedArtwork {
                    pinnedCoverRow
                }
            }
            SettingRow {
                Toggle("Waveform playback bar in Now Playing", isOn: $mod.waveformScrubber)
            }
            SettingRow {
                Toggle("Skip downloads for older track [v#] versions", isOn: $mod.downloadLatestVersion)
            }
            SettingRow {
                Toggle("Auto Download Library", isOn: $mod.autoDownloadLibrary)
                settingDescription("Downloads every streamed song in your library and playlists to this device, and keeps downloading new ones as they appear. Uses cellular data when Wi-Fi isn't available.")
            }
            SettingRow(title: "Songs to preload") {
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
            SettingRow {
                Toggle("Only preload on Wi-Fi", isOn: $mod.preloadWifiOnly)
                settingDescription("Waits for Wi-Fi instead of using cellular data or a hotspot to preload.")
            }
        } header: {
            Text("Mod settings")
        } footer: {
            Text("Lyrics display with no account.")
        }
    }

    private var appearanceSection: some View {
        Section {
            SettingRow {
                ColorPicker("Accent Color", selection: $mod.accentColor, supportsOpacity: false)
            }
            SettingRow {
                Toggle("Disable colorful context menus", isOn: $mod.plainContextMenus)
                settingDescription("Context menus render monochrome white instead of the red/blue accent color.")
            }
            LibrarySettingPreview(part: .toolbar)
            SettingRow {
                Toggle("Hide iOS 27 toolbar background", isOn: $mod.hideToolbarBackground)
                settingDescription("Hides the rectangle background behind the toolbar across the app")
            }
        } header: {
            Text("Accent Color")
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
            Image(systemName: icon).foregroundStyle(ModSettings.accent)
        }
    }

    private func settingsPage<Content: View>(_ title: String, icon: String, @ViewBuilder content: @escaping () -> Content) -> some View {
        NavigationLink {
            Form { content() }
                .listBoxGap()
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
                .background(ModSettings.accent, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            Text(title).foregroundStyle(.white)
            Spacer()
            if !detail.isEmpty {
                Text(detail).foregroundStyle(.secondary)
            }
        }
    }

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
                    .buttonStyle(.universalCompact)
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
        .buttonStyle(.universal)
        .universalButtonRow()
        .disabled(MusicBackend.shared.player.currentTrack == nil)
    }

    // MARK: - Spotify search ranking

    /// Spotify is not a source and not a login — it only orders the catalog,
    /// so this section is explicit about that. Nothing here can play or show a
    /// track that the app's own providers cannot.
    @ViewBuilder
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
            } else if let error = spotifyClient.lastError, spotify.isEnabled || spotifyBusy {
                Label(error, systemImage: "exclamationmark.triangle")
                    .font(.footnote)
                    .foregroundStyle(.orange)
            }
        } header: {
            Text("Spotify")
        }
        ListActionSection {
            Group {
                if spotify.isConfigured, spotifyClient.lastError == nil {
                    DestructiveButton("Disconnect") {
                        spotify.isEnabled = false
                    }
                } else {
                    Button(spotifyBusy ? "Connecting…" : "Connect") {
                        connectSpotify()
                    }
                    .buttonStyle(.universal)
                    .disabled(spotifyBusy)
                }
            }
        } footer: {
            Text("Orders your search results the way Spotify ranks them, so the song you meant shows up first. Nothing plays from Spotify. Create a client ID and secret at [developer.spotify.com/dashboard](https://developer.spotify.com/dashboard)")
                .tint(ModSettings.accent)
        }
    }
}

extension BackendSettingsView {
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
