import TrackerKit
import SwiftUI
import UniformTypeIdentifiers

// The Settings sheet (opened from each tab's ellipsis). The screens it pushes
// live beside it in Views/Settings/: ArchiveView, TrimManagerView,
// ArtworkManagerView, DirectoryListingView, RoadmapView.

// MARK: - Last.fm settings (credentials set by the user, persisted)

struct BackendSettingsView: View {
    var embedded = false
    var importing: Binding<Bool>?
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var settings = LastFMSettings.shared
    @ObservedObject private var scrobbles = MusicBackend.shared.scrobbleService
    @ObservedObject private var spotify = SpotifySettings.shared
    @ObservedObject private var spotifyClient = SpotifyClient.shared
    @ObservedObject private var mod = ModSettings.shared
    @FileStorage(HandIcons.key) private var handIcons = HandIcons.fallback


    @State private var username = ""
    @State private var password = ""
    @State private var message: String?
    @State private var busy = false
    @State private var spotifyBusy = false
    @State private var spotifyTried = false

    @State private var showFileImporter = false

    var body: some View {
        if embedded {
            settingsForm
        } else {
            NavigationStack { settingsForm }
                .tint(nil)
        }
    }

    private var settingsForm: some View {
            Form {
                Section { SettingsAccountCard() }
                Section {
                    settingsPage("Credentials", icon: "key.fill") { lastFMSection; spotifySection }
                    settingsPage("General", icon: "paintpalette.fill") { modSettingsSection; appearanceSection }
                    NavigationLink { ModulesScreen() } label: { settingsTile("Modules", icon: "puzzlepiece.extension.fill") }
                    #if DEBUG
                    settingsPage("Social", icon: "person.2.fill") { SocialSettingsSections() }
                    #endif
                }
                Section {
                    NavigationLink { RoadmapView() } label: { settingsTile("Changelog", icon: "list.bullet.rectangle.fill") }
                    NavigationLink { LegalListView() } label: { settingsTile("Legal", icon: "doc.text.fill") }
                    if let url = URL(string: "mailto:support@joinbackroom.app?subject=Feedback") {
                        Link(destination: url) { settingsTile("Suggest a feature/change", icon: "envelope.fill") }
                    }
                } footer: {
                    Text(BuildStamp.text)
                }
            }
            .listBoxGap()
            .navigationTitle(embedded ? "" : "Settings")
            .navigationBarTitleDisplayMode(.inline)
            .hidesToolbarBackground()
            .modifier(SettingsImportButton(shown: importing == nil, inTab: embedded) { showFileImporter = true })
            .toolbar {
                if !embedded {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(icon: "xmark")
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
            .modifier(AudioImportPicker(isPresented: $showFileImporter, enabled: importing == nil))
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
                if let error = scrobbles.lastError {
                    Label(error, icon: "exclamationmark.triangle")
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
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
                    .disabled(!settings.isConfigured || busy || username.isEmpty || password.isEmpty)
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
                settingDescription("Waits for Wi-Fi instead of using cellular data or a hotspot to preload. Nothing preloads in Low Data Mode.")
            }
            SettingRow {
                Toggle("Name Sessions by Place", isOn: $mod.sessionPlaces)
                settingDescription("Names each listening session in History after where it started, and where it ended when that was somewhere else. Places are looked up in a list kept in the app (GeoNames, CC BY 4.0), so your location never leaves your iPhone.")
            }
            .onChange(of: mod.sessionPlaces) { _, on in
                if on { SessionPlaceFinder.shared.turnedOn() }
            }
            #if DEBUG
            SettingRow {
                Toggle("Clean Explicit Songs Ahead", isOn: $mod.cleanAhead)
                settingDescription("When the next song in your queue is explicit and saved on this iPhone, a clean version is made while the current song plays, so it is ready. Songs you switched back to explicit stay explicit.")
            }
            #endif
        } header: {
            Text("Mod settings")
        } footer: {
            Text("Lyrics display with no account.")
        }
    }

    @ViewBuilder private var appearanceSection: some View {
        Section {
            SettingRow {
                Picker("Icons", selection: $handIcons) {
                    Text("Apple").tag("apple")
                    Text("Hand-drawn pencil").tag("sketch")
                    Text("Hand-drawn marker").tag("marker")
                }
                settingDescription("Reopen the app to change every icon.")
            }
        } header: {
            Text("Icons")
        }
        Section {
            SettingRow {
                ColorPicker("Accent Color", selection: $mod.accentColor, supportsOpacity: false)
            }
            SettingRow {
                Toggle("Disable colorful context menus", isOn: $mod.plainContextMenus)
                settingDescription("Context menus render monochrome white instead of the red/blue accent color.")
            }
        } header: {
            Text("Accent Color")
        }
    }

    private func settingsPage<Content: View>(_ title: String, icon: String, @ViewBuilder content: @escaping () -> Content) -> some View {
        NavigationLink {
            Form { content() }
                .listBoxGap()
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .hidesToolbarBackground()
        } label: {
            settingsTile(title, icon: icon)
        }
    }

    private func settingsTile(_ title: String, icon: String, detail: String = "") -> some View {
        HStack(spacing: Design.Space.l) {
            Image(icon: icon)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: Design.Settings.settingsIconTile, height: Design.Settings.settingsIconTile)
                .background(ModSettings.accent, in: RoundedRectangle(cornerRadius: Design.Settings.settingsIconCorner, style: .continuous))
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
                Button("Clear") {
                    mod.pinnedArtworkTrack = nil
                    guard let current = MusicBackend.shared.player.currentTrack else { return }
                    Task {
                        await AnimatedArtworkService.shared.prepare(for: current)
                        MusicBackend.shared.player.republishNowPlaying()
                    }
                }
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
                Label("Connected", icon: "checkmark.circle")
                    .foregroundStyle(.green)
            } else if let error = spotifyClient.lastError, spotify.isEnabled || spotifyBusy || spotifyTried {
                Label(error, icon: "exclamationmark.triangle")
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
        spotifyTried = true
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
                await scrobbles.flushCache()
            } catch {
                message = error.localizedDescription
            }
        }
    }
}

private struct SettingsAccountCard: View {
    @ObservedObject private var service = CreateService.shared
    @ObservedObject private var photo = OwnAvatar.shared
    @State private var person: SocialFriends.Person?
    @State private var storage: AccountStorage?
    @State private var shown = false

    var body: some View {
        Button { shown = true } label: {
            HStack(spacing: Design.Settings.accountGap) {
                avatar
                VStack(alignment: .leading, spacing: Design.Space.xxs) {
                    Text(title)
                        .font(.title3)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    if let subtitle {
                        Text(subtitle)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    if let line = storage?.text {
                        Text(line)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
                RowChevron()
            }
            .padding(.vertical, Design.Space.s)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $shown) { CreateView().preferredColorScheme(.dark) }
        .task(id: service.socialUserID) {
            guard let id = service.socialUserID else {
                person = nil
                storage = nil
                return
            }
            async let profile = try? await service.socialProfile(id)
            async let used = try? await service.myStorage()
            person = await profile
            storage = await used
            await photo.refresh()
        }
    }

    private var initial: String? {
        guard service.isSignedIn, let name = person?.displayName?.trimmingCharacters(in: .whitespaces),
              let first = name.first else { return nil }
        return String(first).uppercased()
    }

    private var avatar: some View {
        AvatarImage(path: service.isSignedIn ? photo.path : nil, side: 60) { initialCircle }
    }

    private var initialCircle: some View {
        Circle()
            .fill(.quaternary)
            .frame(width: Design.Settings.accountAvatarSize, height: Design.Settings.accountAvatarSize)
            .overlay {
                if let initial {
                    Text(initial)
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.white)
                } else {
                    Image(icon: "person.fill")
                        .font(.system(size: Design.Settings.accountPersonIcon))
                        .foregroundStyle(.secondary)
                }
            }
            .circleArtworkOutline()
    }

    private var title: String {
        guard service.isSignedIn else { return "Sign In" }
        return person?.displayName ?? person?.handle.map { "@\($0)" } ?? "Your Account"
    }

    private var subtitle: String? {
        guard service.isSignedIn else { return "Sign in to your Backroom account" }
        guard person?.displayName != nil, let handle = person?.handle else { return nil }
        return "@\(handle)"
    }
}

struct AudioImportPicker: ViewModifier {
    @Binding var isPresented: Bool
    var enabled = true
    @State private var message: String?

    @ViewBuilder func body(content: Content) -> some View {
        if enabled {
            content
                .alert("Database", isPresented: Binding(
                    get: { message != nil },
                    set: { if !$0 { message = nil } }
                )) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text(message ?? "")
                }
                .fileImporter(
                    isPresented: $isPresented,
                    allowedContentTypes: [.audio, .zip, .folder],
                    allowsMultipleSelection: true
                ) { result in
                    guard case .success(let urls) = result, !urls.isEmpty else { return }
                    Task {
                        var totalImported = 0
                        for url in urls {
                            totalImported += (try? await LibraryScanner.importAnyItem(from: url)) ?? 0
                        }
                        await MediaLibrary.shared.refresh(forceScan: true)
                        message = "Imported \(totalImported) audio file\(totalImported == 1 ? "" : "s")."
                    }
                }
        } else {
            content
        }
    }
}

private struct SettingsImportButton: ViewModifier {
    let shown: Bool
    let inTab: Bool
    let action: () -> Void

    func body(content: Content) -> some View {
        if shown {
            content.floatingUniversalButton("Import Audio", inTab: inTab, action: action)
        } else {
            content
        }
    }
}
