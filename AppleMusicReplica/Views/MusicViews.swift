import ArtistGridKit
import AVFoundation
import CoreMedia
import ImageIO
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

// Backend-bound presentation glue: the traced AlbumDetailView and the cover
// artwork helpers, plus the Last.fm settings screen. The Now Playing /
// album screens are the traced designs (AlbumDetailView, NowPlayingView)
// fed with real MediaItems via AlbumPresentation.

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

    @ObservedObject private var library = MediaLibrary.shared
    @State private var missingTracks: [MediaItem] = []
    /// TEMP DEBUG (owner): one-tap staging of the problem-era list.
    /// Delete with the debug Section + the extension at file bottom.
    @State private var debugEraBusy = false
    @State private var debugEraStatus: String?
    @State private var archivedFiles: [LibraryScanner.ArchivedAudioFile] = []
    @State private var confirmRegenerate = false
    @State private var databaseMessage: String?
    @State private var artworkAlbums: [ArtworkStore.AlbumArtworkOptions] = []
    @State private var showFileImporter = false
    @State private var showAlbumMergerSheet = false

    var body: some View {
        NavigationStack {
            Form {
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
                        .disabled(!settings.isConfigured || busy)
                        if !settings.isConfigured {
                            Text("Fill in API key & Secret")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("Last.fm")
                } footer: {
                    Text("Create a key/secret: [last.fm/api/account](https://www.last.fm/api/account)")
                        .tint(ModSettings.themeRed)
                }

                spotifySection

                modSettingsSection

                libraryManagementSection

                moreSection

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

    /// The feature switches the owner asked for, in one place:
    /// lock-screen lyrics, artist logos, animated-cover pin — plus the
    /// stem-cache management.
    private var modSettingsSection: some View {
        Section {
            // OWNER REQUEST: every switch carries a one-line description of
            // what it actually does, so the section is self-documenting.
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
                settingDescription("Context menus render monochrome white like Apple Music instead of the red/blue accent color.")
            }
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

    /// Library Management: imports, files, merges, covers, trims, archive
    /// and missing songs — everything that touches what's in the library.
    private var libraryManagementSection: some View {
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
            // No icon here on purpose — this row never had one.
            NavigationLink {
                TrimManagerView()
            } label: {
                HStack {
                    settingsLabel("Trim silence", icon: "scissors")
                }
            }
            NavigationLink {
                ArchiveView()
            } label: {
                HStack {
                    settingsLabel("Archived Songs", icon: "archivebox")
                    Spacer()
                    Text(archivedFiles.isEmpty ? "Empty" : "\(archivedFiles.count)")
                        .foregroundStyle(.secondary)
                }
            }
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
        } header: {
            Text("Library Management")
        } footer: {
            Text("Import single songs, folders, or leaked .zip archives · browse the folder hierarchy · merge splits · pick covers · trim dead air. Deleted songs wait in Archive; each file's parsed tags live in Library Database.json, inside this app's Files folder.")
        }
    }

    /// Every song in the library, for the Manage row's trailing status.
    private var songCount: Int {
        library.albums.reduce(0) { $0 + $1.tracks.count }
    }

    /// Fuzzy split-album groups for the Merge row's trailing status
    /// (same title-fold as the merger sheet's suggestions).
    private var mergeSuggestionGroups: [[LocalAlbum]] {
        Self.suggestionGroups(in: library.albums)
    }

    /// Fuzzy split-album detection, same idea as the download dedupe's
    /// version grouping: albums whose titles fold to the same key probably
    /// came from one era split across uploads. The merge itself is always
    /// user-confirmed, so near-misses are safe to suggest.
    static func suggestionGroups(in albums: [LocalAlbum]) -> [[LocalAlbum]] {
        var buckets: [String: [LocalAlbum]] = [:]
        for album in albums {
            buckets[foldAlbumTitle(album.title), default: []].append(album)
        }
        return buckets.values.filter { $0.count > 1 }
            .sorted { $0[0].title < $1[0].title }
    }

    /// Lowercase letters+digits only, with bracketed/parenthetical suffixes
    /// ([v2], (Disc 2), (Deluxe)…) stripped — the version noise that splits
    /// one album into several rows.
    static func foldAlbumTitle(_ title: String) -> String {
        var s = title.lowercased()
        // Strip bracketed runs first, then parenthesized ones.
        while let open = s.firstIndex(of: "["), let close = s[open...].firstIndex(of: "]") {
            s.removeSubrange(open...close)
        }
        while let open = s.firstIndex(of: "("), let close = s[open...].firstIndex(of: ")") {
            s.removeSubrange(open...close)
        }
        return s.filter { $0.isLetter || $0.isNumber }
    }

    // MARK: - Archive Manager (list lives in ArchiveView, pushed — the
    // main Settings screen only shows the count row).

    // MARK: - More (roadmap + suggestions)

    private var moreSection: some View {
        Section {
            NavigationLink {
                RoadmapView()
            } label: {
                settingsLabel("App roadmap", icon: "map")
            }
            // Placeholder address — swap for the real support inbox.
            if let url = URL(string: "mailto:developer@example.com?subject=Feedback") {
                Link(destination: url) {
                    HStack {
                        settingsLabel("Suggest a feature/change", icon: "envelope")
                        Spacer()
                        // A mail sheet, not a push — points up.
                        Image(systemName: "chevron.up")
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        } header: {
            Text("More")
        } footer: {
            Text("Found a bug? Want an era staged? Got an idea that would make this app insane? Send it in — every message gets read.")
        }
    }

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
            Toggle("Use Spotify search result ranking", isOn: $spotify.isEnabled)
                    .tint(.green)
                .disabled(!spotify.hasCredentials)

            if spotify.isConfigured {
                if let error = spotifyClient.lastError {
                    Label(error, systemImage: "exclamationmark.triangle")
                        .font(.footnote)
                        .foregroundStyle(.orange)
                } else {
                    Label("Connected", systemImage: "checkmark.circle")
                        .font(.footnote)
                        .foregroundStyle(.green)
                }
            }
        } header: {
            Text("Spotify — result ordering")
        } footer: {
            Text("Create a client id/secret: [developer.spotify.com/dashboard](https://developer.spotify.com/dashboard)")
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

// MARK: - TEMP DEBUG (owner): stage named eras → Library + offline

/// TEMP DEBUG — fetches the trackers for the owner's problem-era list,
/// matches eras by folded name, runs the EXISTING recording (<20s + dead
/// markings) and quality filters, resolves links, and downloads offline
/// (which also lands the rows in the Library). Features stay included —
/// nothing here excludes them. Delete this whole extension plus the debug
/// Section / state in BackendSettingsView when done.
extension BackendSettingsView {
    /// Artist keyword (folded substring of the archive artist name) + era
    /// keywords (folded substring of the era name, ANY matches) + label.
    /// `mergedAlbumTitle`: pool this target's eras with every OTHER target
    /// sharing the title into ONE album ("16*29" = the Uzi × Carti collab
    /// pool, both trackers). Same song on both sides dedupes to ONE winner;
    /// each song lands on the disc matching its LEAK year (pre-2020 →
    /// Disc 1, 2020+ → Disc 2, never-leaked → Disc 1 vault). nil = normal
    /// (album = era name, disc 1).
    private struct DebugEraTarget {
        let artistKeyword: String
        let eraKeywords: [String]
        let label: String
        /// True = bypass the latest-version filter for this target (stage
        /// EVERY [v#] instead of only the newest + ⭐ takes).
        let allVersions: Bool
        let mergedAlbumTitle: String?
        init(artistKeyword: String, eraKeywords: [String], label: String, allVersions: Bool = false, mergedAlbumTitle: String? = nil) {
            self.artistKeyword = artistKeyword
            self.eraKeywords = eraKeywords
            self.label = label
            self.allVersions = allVersions
            self.mergedAlbumTitle = mergedAlbumTitle
        }
    }

    private static var debugEraTargets: [DebugEraTarget] = [
        // One collab pool, two trackers: Uzi's 16*29 era + Carti's 16*29
        // era merge into a single album; discs split by leak year.
        DebugEraTarget(artistKeyword: "lil uzi vert", eraKeywords: ["16*29", "16 29", "1629"], label: "16*29 (Uzi side)", mergedAlbumTitle: "16*29"),
        DebugEraTarget(artistKeyword: "playboi carti", eraKeywords: ["16*29", "16 29", "1629"], label: "16*29 (Carti side)", mergedAlbumTitle: "16*29"),
        DebugEraTarget(artistKeyword: "kanye", eraKeywords: ["yandhi"], label: "Yandhi"),
        DebugEraTarget(artistKeyword: "kanye", eraKeywords: ["vultures"], label: "Vultures"),
        DebugEraTarget(artistKeyword: "kanye", eraKeywords: ["good ass job"], label: "Good Ass Job"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["whole lotta red v1"], label: "WLR v1"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["whole lotta red v2"], label: "WLR v2"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["die lit deluxe"], label: "Die Lit Deluxe"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["trackless"], label: "WLR released FLAC trackless"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["i am music v1"], label: "I Am Music v1", allVersions: true),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["i am music v2"], label: "I Am Music v2", allVersions: true),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["i am music v3"], label: "I Am Music v3", allVersions: true),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["narcissist"], label: "Narcissist v1"),
        DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["pink tape"], label: "Pink Tape sessions"),
        DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["eternal atake", "eternal awake"], label: "Eternal Atake sessions"),
        DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["barter 16"], label: "Barter 16 sessions"),
        DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["vs the world 2"], label: "LUV vs TW2 sessions"),
    ]

    /// TEMP DEBUG entry point (the button). Sequential per era so the
    /// status line says which era is resolving/downloading right now.
    fileprivate func stageDebugEras() {
        guard !debugEraBusy else { return }
        debugEraBusy = true
        debugEraStatus = "Fetching artist list…"
        Task {
            var stagedCount = 0
            var skippedCount = 0
            var stagedEras: [String] = []
            var missing: [String] = []
            var seen: Set<String> = []
            var seenIDs: Set<String> = []
            // The version filter is default-ON: if it got switched off,
            // every [v#] take downloads (the dupes). Force it back on.
            var filterNote = ""
            if !ModSettings.shared.downloadLatestVersion {
                ModSettings.shared.downloadLatestVersion = true
                filterNote = " (Version filter was OFF — turned back ON.)"
            }
            do {
                let artists = try await ArtistGridAPI.shared.fetchArtists()
                // Merged albums (16*29): accumulate every contributing
                // era's takes across targets, then stage the pool once.
                var mergedPools: [String: [(artist: Artist, tracks: [V3Track], cover: URL?)]] = [:]
                var mergedOrder: [String] = []
                for target in Self.debugEraTargets {
                    if Task.isCancelled { break }
                    debugEraStatus = "Finding \(target.label)…"
                    let candidates = artists.filter { Self.fold($0.name).contains(target.artistKeyword) }
                    var matched = false
                    for artist in candidates {
                        if Task.isCancelled { break }
                        guard let response = try? await ArtistGridAPI.shared.fetchTracker(for: artist) else { continue }
                        let groups = Self.matchingEraGroups(in: response, keywords: target.eraKeywords)
                        if groups.isEmpty { continue }
                        // First artist that owns these eras wins: one keyword
                        // (e.g. "kanye") can match several artist rows and
                        // restage the same songs under each — the "cycling".
                        matched = true
                        if let merged = target.mergedAlbumTitle {
                            if mergedPools[merged] == nil { mergedOrder.append(merged) }
                            for group in groups {
                                let key = "\(artist.sheetId)#\(Self.fold(group.name))"
                                guard seen.insert(key).inserted else { continue }
                                mergedPools[merged, default: []].append((artist, group.tracks, group.cover))
                            }
                            break
                        }
                        for (gi, group) in groups.enumerated() {
                            let key = "\(artist.sheetId)#\(Self.fold(group.name))"
                            guard seen.insert(key).inserted else { continue }
                            if Task.isCancelled { break }
                            debugEraStatus = "\(target.label): \(group.name) (\(gi + 1)/\(groups.count)) — resolving…"
                            let result = await Self.downloadEraGroup(artist: artist,
                                                                    eraName: group.name,
                                                                    tracks: group.tracks,
                                                                    cover: group.cover,
                                                                    alreadyHave: seenIDs,
                                                                    keepLatestOnly: !target.allVersions)
                            seenIDs.formUnion(result.ids)
                            stagedCount += result.downloaded
                            skippedCount += result.skipped
                            if result.downloaded > 0 {
                                var entry = "\(artist.name) — \(group.name) (\(result.downloaded) new)"
                                if result.skipped > 0 { entry += " [\(result.skipped) skipped]" }
                                stagedEras.append(entry)
                            }
                        }
                        break
                    }
                    if !matched { missing.append(target.label) }
                }
                // Flush merged pools: one album per title.
                for title in mergedOrder {
                    if Task.isCancelled { break }
                    let pools = mergedPools[title] ?? []
                    guard !pools.isEmpty else { continue }
                    debugEraStatus = "\(title): resolving \(pools.count) eras…"
                    let result = await Self.downloadMergedAlbum(pools: pools,
                                                                albumTitle: title,
                                                                alreadyHave: seenIDs)
                    seenIDs.formUnion(result.ids)
                    stagedCount += result.downloaded
                    skippedCount += result.skipped
                    if result.downloaded > 0 {
                        var entry = "\(title) (\(result.downloaded) new"
                        let discs = result.discCounts.sorted(by: { $0.key < $1.key })
                            .map { "D\($0.key): \($0.value)" }.joined(separator: ", ")
                        if !discs.isEmpty { entry += " [\(discs)]" }
                        if result.skipped > 0 { entry += " [\(result.skipped) skipped]" }
                        entry += ")"
                        stagedEras.append(entry)
                    }
                }
            } catch {
                debugEraStatus = "Artist list failed: \(error.localizedDescription)"
                debugEraBusy = false
                return
            }
            debugEraStatus = "Final library refresh…"
            await MediaLibrary.shared.refresh(forceScan: true)
            debugEraBusy = false
            var summary = "Staged \(stagedCount) tracks in \(stagedEras.count) eras, skipped \(skippedCount) dupes/already-have.\(filterNote)"
            if !missing.isEmpty { summary += " Missing: \(missing.joined(separator: ", "))." }
            debugEraStatus = summary
        }
    }

    /// Fold for matching: diacritic/case-insensitive, punctuation → space.
    fileprivate static func fold(_ s: String) -> String {
        let lowered = s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil).lowercased()
        let spaced = lowered.unicodeScalars.map { CharacterSet.alphanumerics.contains($0) ? Character($0) : " " }
        return String(spaced).split(separator: " ").joined(separator: " ")
    }

    /// Eras (or flat-representation era groups) whose folded name contains
    /// any keyword. Era order = tracker order; dupes by folded name skipped.
    fileprivate static func matchingEraGroups(in response: V3Response, keywords: [String])
    -> [(name: String, tracks: [V3Track], cover: URL?)] {
        var out: [(name: String, tracks: [V3Track], cover: URL?)] = []
        var seen: Set<String> = []
        if let eras = response.eras, !eras.isEmpty {
            for era in eras where keywords.contains(where: { fold(era.name).contains($0) }) {
                guard seen.insert(fold(era.name)).inserted else { continue }
                out.append((era.name, era.tracks, ArtistCatalogView.eraArtworkURL(era)))
            }
        } else if let flat = response.tracks, !flat.isEmpty {
            let byEra = Dictionary(grouping: flat, by: \.era)
            for eraName in byEra.keys.sorted() where keywords.contains(where: { fold(eraName).contains($0) }) {
                guard seen.insert(fold(eraName)).inserted else { continue }
                out.append((eraName, (byEra[eraName] ?? []).map(\.track), nil))
            }
        }
        return out
    }

    /// Filter (existing recording + quality logic) → resolve (bounded at 4,
    /// mirroring the artist screen — links are slow right now) → dupe-skip
    /// (same song across eras / re-runs / already on disk) → offline
    /// download through the existing latest-version filter (which also
    /// lands the rows in the Library). Returns downloaded + skipped counts
    /// and every considered id (so later eras skip them too).
    fileprivate static func downloadEraGroup(artist: Artist, eraName: String, tracks: [V3Track], cover: URL?, alreadyHave: Set<String>, keepLatestOnly: Bool = true) async -> (downloaded: Int, skipped: Int, ids: [String]) {
        var ordered: [(track: V3Track, index: Int)] = []
        var position = 0
        for track in tracks where !ArtistCatalogView.isLowQuality(track.quality) && ArtistCatalogView.isRecording(track) {
            ordered.append((track, position))
            position += 1
        }
        guard !ordered.isEmpty else { return (0, 0, []) }
        let resolved: [String: URL] = await withTaskGroup(of: (String, URL?).self, returning: [String: URL].self) { group in
            var upcoming = ordered.makeIterator()
            for _ in 0..<4 {
                guard let next = upcoming.next() else { break }
                group.addTask { (next.track.stableID, await TrackLinkResolver.resolve(track: next.track)) }
            }
            var out: [String: URL] = [:]
            for await (id, url) in group {
                if Task.isCancelled { break }
                if let url { out[id] = url }
                if let next = upcoming.next() {
                    group.addTask { (next.track.stableID, await TrackLinkResolver.resolve(track: next.track)) }
                }
            }
            return out
        }
        // The artist tag is the ACT that owns the take (tracker owner,
        // or the "Artist" half of an "Artist - Title" row) — never the
        // producer parenthetical from credits. Year is the session/file
        // date (when it was made), so albums show 2018, not download day.
        // Title drops the artist prefix + [v#] + emoji (row UI keeps raw).
        let items: [MediaItem] = ordered.compactMap { (track, index) in
            guard let url = resolved[track.stableID] else { return nil }
            return MediaItem(
                id: "artistgrid.\(artist.sheetId).\(track.stableID)",
                title: ArtistCatalogView.cleanTrackTitle(track.name.title),
                artistName: ArtistCatalogView.trackArtistName(track, trackerArtist: artist.name),
                albumTitle: eraName,
                albumArtistName: artist.name,
                duration: ArtistCatalogView.seconds(track.trackLength),
                artworkURL: cover,
                source: .catalogTrack(provider: "artistgrid", trackID: track.stableID, streamURL: url),
                discNumber: 1,
                trackNumber: index + 1,
                year: ArtistCatalogView.trackYear(track))
        }
        let final = keepLatestOnly ? OfflineDownloadManager.filterLatestVersions(items) : items
        // Dupe guard: the same song shows up in several eras (and re-runs
        // restage everything). Skip ids seen this run and anything whose
        // audio is already on disk from before — no double downloads.
        var fresh: [MediaItem] = []
        var skipped = 0
        for item in final {
            var remoteIDs = [item.id]
            if case .catalogTrack(_, let trackID, _) = item.source { remoteIDs.append(trackID) }
            if remoteIDs.contains(where: { alreadyHave.contains($0) }) { skipped += 1; continue }
            if remoteIDs.contains(where: { OfflineDownloadManager.localURL(forRemoteID: $0) != nil }) { skipped += 1; continue }
            fresh.append(item)
        }
        let ids = final.map(\.id)
        guard !fresh.isEmpty else { return (0, skipped, ids) }
        // No per-era refresh: the stager refreshes once for all eras.
        // (Single-era callers keep the default refresh via downloadBatch.)
        await OfflineDownloadManager.shared.downloadBatch(fresh, resolvedURLs: resolved, label: "\(artist.name) — \(eraName)", refreshAfter: false, keepLatestOnly: keepLatestOnly)
        return (fresh.count, skipped, ids)
    }

    /// Pooled multi-tracker album ("16*29"): takes from every contributing
    /// era (Uzi's + Carti's) merge into ONE song pool — the same song on
    /// both sides dedupes to a single winner via the shared version
    /// filter — then each song lands on the disc matching its LEAK year
    /// (pre-2020 → Disc 1, 2020+ → Disc 2, never-leaked → Disc 1 vault).
    /// Album artist joins the contributing acts; track artists stay
    /// per-take (see trackArtistName). Ids carry the disc so re-runs are
    /// stable and discs never collide on disk.
    fileprivate static func downloadMergedAlbum(pools: [(artist: Artist, tracks: [V3Track], cover: URL?)], albumTitle: String, alreadyHave: Set<String>) async -> (downloaded: Int, skipped: Int, ids: [String], discCounts: [Int: Int]) {
        var ordered: [(artist: Artist, track: V3Track, poolIdx: Int)] = []
        for pool in pools {
            for track in pool.tracks where !ArtistCatalogView.isLowQuality(track.quality) && ArtistCatalogView.isRecording(track) {
                ordered.append((pool.artist, track, ordered.count))
            }
        }
        guard !ordered.isEmpty else { return (0, 0, [], [:]) }
        let resolved: [String: URL] = await withTaskGroup(of: (String, URL?).self, returning: [String: URL].self) { group in
            var upcoming = ordered.makeIterator()
            for _ in 0..<4 {
                guard let next = upcoming.next() else { break }
                group.addTask { (next.track.stableID, await TrackLinkResolver.resolve(track: next.track)) }
            }
            var out: [String: URL] = [:]
            for await (id, url) in group {
                if Task.isCancelled { break }
                if let url { out[id] = url }
                if let next = upcoming.next() {
                    group.addTask { (next.track.stableID, await TrackLinkResolver.resolve(track: next.track)) }
                }
            }
            return out
        }
        let owners: [String] = {
            var seen: [String] = []
            for pool in pools where !seen.contains(pool.artist.name) { seen.append(pool.artist.name) }
            return seen
        }()
        let albumArtist = owners.joined(separator: ", ")
        let cover = pools.compactMap(\.cover).first
        // Pool items (disc assigned after the merge) + per-take
        // surface dates for the disc split: leak_date first (file_date
        // is closer to a tracker-upload date), else the group's tracks
        // carry no date at all.
        var poolItems: [MediaItem] = []
        var leakByID: [String: Date] = [:]
        var fileByID: [String: Date] = [:]
        var originByID: [String: (sheet: String, stableID: String, poolIdx: Int)] = [:]
        for entry in ordered {
            guard resolved[entry.track.stableID] != nil else { continue }
            let item = MediaItem(
                id: "artistgrid.\(entry.artist.sheetId).\(entry.track.stableID)",
                title: ArtistCatalogView.cleanTrackTitle(entry.track.name.title),
                artistName: ArtistCatalogView.trackArtistName(entry.track, trackerArtist: entry.artist.name),
                albumTitle: albumTitle,
                albumArtistName: albumArtist,
                duration: ArtistCatalogView.seconds(entry.track.trackLength),
                artworkURL: cover,
                source: .catalogTrack(provider: "artistgrid", trackID: entry.track.stableID, streamURL: resolved[entry.track.stableID]!),
                year: ArtistCatalogView.trackYear(entry.track))
            poolItems.append(item)
            originByID[item.id] = (entry.artist.sheetId, entry.track.stableID, entry.poolIdx)
            if let leak = ArtistCatalogView.trackerDate(entry.track.leakDate) { leakByID[item.id] = leak }
            if let file = ArtistCatalogView.trackerDate(entry.track.fileDate) { fileByID[item.id] = file }
        }
        // One winner per song across BOTH trackers, each carrying its
        // song's earliest leak date (else earliest file/upload date).
        let winners = OfflineDownloadManager.winnersWithSongDates(poolItems, leakForID: leakByID, fileForID: fileByID)
        guard !winners.isEmpty else { return (0, 0, [], [:]) }
        let cutoff = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2020, month: 1, day: 1))!
        let ranked = winners.map { w -> (item: MediaItem, disc: Int, poolIdx: Int) in
            let disc = (w.songDate.map { $0 < cutoff } ?? true) ? 1 : 2
            let idx = originByID[w.item.id]?.poolIdx ?? 0
            return (w.item, disc, idx)
        }.sorted {
            if $0.disc != $1.disc { return $0.disc < $1.disc }
            return $0.poolIdx < $1.poolIdx
        }
        // Rebuild with disc ids + per-disc track numbers.
        var discTrackNo: [Int: Int] = [:]
        var final: [MediaItem] = []
        var batchResolved: [String: URL] = [:]
        var discCounts: [Int: Int] = [:]
        for r in ranked {
            discTrackNo[r.disc, default: 0] += 1
            let n = discTrackNo[r.disc]!
            let discPrefix = r.disc > 1 ? "d\(r.disc)." : ""
            guard let origin = originByID[r.item.id], let url = resolved[origin.stableID] else { continue }
            let item = MediaItem(
                id: "artistgrid.\(origin.sheet).\(discPrefix)\(origin.stableID)",
                title: r.item.title,
                artistName: r.item.artistName,
                albumTitle: albumTitle,
                albumArtistName: albumArtist,
                duration: r.item.duration,
                artworkURL: r.item.artworkURL,
                source: .catalogTrack(provider: "artistgrid", trackID: "\(discPrefix)\(origin.stableID)", streamURL: url),
                discNumber: r.disc,
                trackNumber: n,
                year: r.item.year)
            final.append(item)
            batchResolved[item.id] = url
            if case .catalogTrack(_, let trackID,_) = item.source { batchResolved[trackID] = url }
            discCounts[r.disc, default: 0] += 1
        }
        // Dupe guard: same shape as downloadEraGroup.
        var fresh: [MediaItem] = []
        var skipped = 0
        for item in final {
            var remoteIDs = [item.id]
            if case .catalogTrack(_, let trackID, _) = item.source { remoteIDs.append(trackID) }
            if remoteIDs.contains(where: { alreadyHave.contains($0) }) { skipped += 1; continue }
            if remoteIDs.contains(where: { OfflineDownloadManager.localURL(forRemoteID: $0) != nil }) { skipped += 1; continue }
            fresh.append(item)
        }
        let ids = final.map(\.id)
        guard !fresh.isEmpty else { return (0, skipped, ids, discCounts) }
        await OfflineDownloadManager.shared.downloadBatch(fresh, resolvedURLs: batchResolved, label: "\(albumArtist) — \(albumTitle)", refreshAfter: false, keepLatestOnly: false)
        return (fresh.count, skipped, ids, discCounts)
    }
}
