import TrackerKit
import SwiftUI
import UniformTypeIdentifiers

// The Settings sheet (opened from each tab's ellipsis). The screens it pushes
// live beside it in Views/Settings/: ArchiveView, TrimManagerView,
// ArtworkManagerView, DirectoryListingView, RoadmapView.

// MARK: - Last.fm settings (credentials set by the user, persisted)

struct BackendSettingsView: View {
    @ObservedObject private var settings = LastFMSettings.shared
    @ObservedObject private var scrobbles = MusicBackend.shared.scrobbleService
    @ObservedObject private var spotify = SpotifySettings.shared
    @ObservedObject private var spotifyClient = SpotifyClient.shared
    @ObservedObject private var mod = ModSettings.shared
    @ObservedObject private var plan = Lantern.Plan.shared
    @ObservedObject private var equalizer = Equalizer.shared


    @State private var username = ""
    @State private var password = ""
    @State private var message: String?
    @State private var busy = false
    @State private var spotifyBusy = false
    @State private var spotifyTried = false
    @State private var spotifySetup = false
    @State private var query = ""

    @ObservedObject private var shop = LanternShop.shared
    @State private var showFileImporter = false
    @State private var showLibraryImport = false

    #if DEBUG
    private var redrawValues: [String: String] {
        [
            "query": query,
            "lastfm": "\(settings.apiKey.count) \(settings.apiSecret.count)",
            "scrobbles": "\(scrobbles.pendingCount) \(scrobbles.lastError ?? "")",
            "spotify": "\(spotify.clientID.count) \(spotify.clientSecret.count) \(spotify.isEnabled)",
            "spotifyClient": String(describing: spotifyClient.lastError),
            "mod": "\(mod.animatedCovers) \(mod.fetchOfflineLyrics) \(mod.translateLyrics) \(mod.romanizeLyrics) \(mod.romanizedMain) \(mod.cleanAhead) \(mod.playClean) \(mod.sessionPlaces) \(mod.mapTrail) \(mod.mapTilesAllowed) \(mod.mapColorBy) \(mod.shareCrashReports)",
            "plan": String(describing: plan.state),
            "equalizer": "\(equalizer.state) \(String(describing: equalizer.output)) \(equalizer.comparing)",
            "shop": "\(shop.offers.count) \(shop.group) \(shop.failed) \(shop.changes)",
            "form": "\(username.count) \(password.count) \(message ?? "") \(busy) \(spotifyBusy) \(spotifyTried) \(spotifySetup) \(showFileImporter) \(showLibraryImport)",
        ]
    }
    #endif

    var body: some View {
        #if DEBUG
        let _ = SettingsRedraw.note(redrawValues)
        #endif
        Form {
            if query.isEmpty {
                Section {
                    SettingsAccountCard()
                }
            }
            Section {
                if shows("Plans") {
                    Button { UnlockSheet.show(.settings) } label: {
                        HStack(spacing: 0) {
                            settingsTile("Plans", icon: "sparkles", detail: Lantern.allows(.extras) ? "Unlocked" : plan.active ? "Active" : "Free")
                            RowChevron()
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                if shows("Credentials") { settingsPage("Credentials", icon: "key.fill") { lastFMSection; spotifySection } }
                if shows("General") { settingsPage("General", icon: "paintpalette.fill") { generalSections } }
                if shows("Equalizer") {
                    PageLink { EqualizerScreen() } label: {
                        settingsTile("Equalizer", icon: "slider.vertical.3", detail: equalizer.state.on ? equalizer.state.presetName : "Off")
                    }
                }
                if shows("Modules") { PageLink { ModulesScreen() } label: { settingsTile("Modules", icon: "puzzlepiece.extension.fill") } }
                #if DEBUG
                if shows("Social") { settingsPage("Social", icon: "person.2.fill") { SocialSettingsSections() } }
                if shows("Debug") {
                    settingsPage("Debug", icon: "timer") {
                        FreezeLogSections()
                        ScreenPictureSections()
                        NoteRingSections()
                        NowPlayingHostSections()
                    }
                }
                if shows("Corners") { PageLink { CornersView() } label: { settingsTile("Corners", icon: "square.on.square") } }
                #endif
            }
            Section {
                if shows("Changelog") { PageLink { RoadmapView() } label: { settingsTile("Changelog", icon: "list.bullet.rectangle.fill") } }
                if shows("Suggest a feature/change"), let url = URL(string: "mailto:support@joinbackroom.app?subject=Feedback") {
                    Link(destination: url) { settingsTile("Suggest a feature/change", icon: "envelope.fill") }
                }
            } footer: {
                VStack(alignment: .leading, spacing: Design.Space.m) {
                    if shows("Legal") || shows("DMCA Requests") { SettingsLegalLinks() }
                    if query.isEmpty { Text(BuildStamp.text) }
                }
            }
        }
        .overlay {
            if !query.isEmpty && !SettingsSearch.pages.contains(where: { SettingsSearch.matches(query, page: $0.key) }) {
                ContentUnavailableView.search(text: query)
            }
        }
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .automatic), prompt: "Search Settings")
        .listBoxGap()
        .screenMark(.settings)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .floatingUniversalButton("Import Audio", and: "Import Library", action: { showFileImporter = true },
                                 secondAction: { showLibraryImport = true })
        .sheet(isPresented: $showLibraryImport) { ImportLibrarySheet() }
        .alert("Last.fm", isPresented: Binding(
            get: { message != nil },
            set: { if !$0 { message = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(message ?? "")
        }
        .modifier(AudioImportPicker(isPresented: $showFileImporter))
        .tint(nil)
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


    @ViewBuilder private var generalSections: some View {
        Section("Appearance") {
            SettingRow {
                ColorPicker("Accent Color", selection: $mod.accentColor, supportsOpacity: false)
            }
            SettingRow {
                Toggle("Use animated album art as wallpaper", isOn: $mod.pinAnimatedArtwork)
                settingDescription("Whenever the app is open it displays the same animated album art regardless of what song is playing")
                if mod.pinAnimatedArtwork {
                    pinnedCoverRow
                }
            }
        }
        Section("Playback") {
            SettingRow {
                Toggle("Speed and Sleep Timer", isOn: $mod.speedAndSleep)
                settingDescription("Show the Speed and Sleep sliders at the top of Now Playing's ••• menu")
            }
            #if DEBUG
            SettingRow {
                Toggle("Play Clean Versions", isOn: Binding(get: { mod.playClean }) { on in
                    mod.playClean = on
                    CleanSongs.playAll(clean: on)
                })
                settingDescription("On: songs with a clean version play clean. Off: every song plays explicit. Clean versions stay saved either way.")
            }
            SettingRow {
                Toggle("Clean Explicit Songs Ahead", isOn: $mod.cleanAhead)
                settingDescription("When the next song in your queue is explicit and saved on this iPhone, a clean version is made while the current song plays, so it is ready. Songs you switched back to explicit stay explicit.")
            }
            #endif
        }
        Section {
            SettingRow {
                Toggle("Lockscreen lyrics", isOn: $mod.lockScreenLyrics)
                settingDescription("Time synced lyrics show on lock screen with fullscreen animated album art")
            }
            SettingRow {
                Toggle("Translate Lyrics", isOn: $mod.translateLyrics)
                settingDescription("Show each lyric line in your iPhone's language under the line. The Lyrics module sends only the lines to Google Translate or MyMemory; languages downloaded for Apple's Translate app are used when they can't answer")
            }
            SettingRow {
                Toggle("Romanize Lyrics", isOn: $mod.romanizeLyrics)
                settingDescription("Show lyrics written in other alphabets, like Japanese, Korean or Russian, in Latin letters under each line")
                if mod.romanizeLyrics {
                    Picker("Romanized Line", selection: $mod.romanizedMain) {
                        Text("Under").tag(false)
                        Text("Main").tag(true)
                    }
                    .tint(.white)
                    settingDescription("Main makes the Latin letters the big lyric line, with the original small under it. Under keeps the original big")
                }
            }
            SettingRow {
                Toggle("Fetch lyrics for offline songs", isOn: $mod.fetchOfflineLyrics)
                settingDescription("Look up lyrics online for downloaded songs. Off keeps only lyrics already saved, attached or in the file")
            }
        } header: {
            Text("Lyrics")
        } footer: {
            Text("Lyrics display with no account.")
        }
        Section("Downloads") {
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
        }
        Section("History and Map") {
            SettingRow {
                Toggle("Name Sessions by Place", isOn: $mod.sessionPlaces)
                settingDescription("Names each listening session in History after where it started, and where it ended when that was somewhere else. Places come from a list kept in the app (GeoNames, CC BY 4.0), or from Apple when Look Up Place Names with Apple is on.")
            }
            .onChange(of: mod.sessionPlaces) { _, on in SessionPlaceFinder.shared.switched(on) }
            SettingRow {
                Toggle("Look Up Place Names with Apple", isOn: $mod.placeLookup)
                settingDescription("Sends the place where a session started to Apple to get a more exact town name. Off, names come only from the list kept in the app and your location never leaves your iPhone.")
            }
            SettingRow {
                Toggle("Keep a Listening Map", isOn: $mod.mapTrail)
                settingDescription("While music plays with Backroom open, keeps a rough path of where you listened (about 100 m) for the map in Stats. It stays on this iPhone and stops when the music stops or you leave the app.")
            }
            .onChange(of: mod.mapTrail) { _, _ in TrailRecorder.shared.settingChanged() }
            SettingRow(title: "Map Colors") {
                Picker("Map Colors", selection: $mod.mapColorBy) {
                    Text("Artist").tag(MapColorBy.artist)
                    Text("Album").tag(MapColorBy.album)
                }
                .pickerStyle(.segmented)
                settingDescription("Each day's path on the map takes the color of its most-listened artist or album.")
            }
        }
        Section("Privacy") {
            SettingRow {
                Toggle("Share Crash Reports", isOn: $mod.shareCrashReports)
                settingDescription("When Backroom crashes or freezes, sends what went wrong in the app, with no account, name, song or file in it, so it can be fixed.")
            }
            PageLink {
                NetworkActivityView()
            } label: {
                LabeledContent("Network Activity",
                               value: "\(NetworkLedger.total(NetworkActivity.shared.visits, now: Date(), calendar: .current)) requests this month")
            }
        }
    }

    private func settingsPage<Content: View>(_ title: String, icon: String, @ViewBuilder content: @escaping () -> Content) -> some View {
        PageLink {
            Form { content() }
                .listBoxGap()
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .hidesToolbarBackground()
        } label: {
            settingsTile(title, icon: icon)
        }
    }

    private func shows(_ page: String) -> Bool {
        SettingsSearch.matches(query, page: page)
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
                        await Covers.motion(for: current)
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
                await Covers.motion(for: current)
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
    private var showsSpotifyFields: Bool {
        spotifySetup || spotify.isConfigured || spotify.isEnabled || !spotify.clientID.isEmpty || !spotify.clientSecret.isEmpty
    }

    @ViewBuilder
    private var spotifySection: some View {
        if showsSpotifyFields {
            spotifyFields
        } else {
            ListActionSection {
                Button("Set Up Spotify Ranking") {
                    withAnimation(.smooth) { spotifySetup = true }
                }
                .buttonStyle(.universal)
            } footer: {
                Text("Optional, and off until you set it up. It only orders search results the way Spotify ranks them; there is no Spotify account to sign in to and nothing plays from Spotify. It needs your own developer client ID and secret.")
            }
        }
    }

    @ViewBuilder
    private var spotifyFields: some View {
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
                Label(error.text, icon: "exclamationmark.triangle")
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
                message = ErrorNotice.text(error)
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
            HStack(spacing: PictureCardLook.account.spacing) {
                avatar
                VStack(alignment: .leading, spacing: PictureCardLook.account.textGap) {
                    Text(title)
                        .font(PictureCardLook.account.title)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    if let subtitle {
                        Text(subtitle)
                            .font(PictureCardLook.account.subtitle)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    if let line = storage?.text {
                        Text(line)
                            .font(PictureCardLook.account.subtitle)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
                RowChevron()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .pictureBoxRow(.account, .only, trailing: PictureCardLook.account.nest.padding)
        .sheet(isPresented: $shown) { CreateView(inSheet: true).preferredColorScheme(.dark).fittedSheetHeights() }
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

    private var initialName: String? {
        guard service.isSignedIn, let name = person?.displayName, !InitialLetter.of(name).isEmpty else { return nil }
        return name
    }

    private var avatar: some View {
        AvatarImage(path: service.isSignedIn ? photo.path : nil, side: PictureCardLook.account.side) {
            InitialPicture(name: initialName, fill: .quaternary, side: PictureCardLook.account.side)
        }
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
    @State private var message: String?

    func body(content: Content) -> some View {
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
                    message = await LibraryState.shared.importFiles(urls).importedText
                }
            }
    }
}

@MainActor
enum CleanSongs {
    static func playAll(clean: Bool) {
        let library = CleanLibrary.shared
        let playing = MusicBackend.shared.player.currentTrack
        for id in library.records.keys where id != playing?.id {
            library.setPlayClean(clean, for: id)
        }
        if let playing, library.hasCleanCopy(playing.id) {
            CleanJobs.shared.setClean(clean, for: playing)
        }
    }
}

struct SettingsLegalLinks: View {
    var body: some View {
        HStack(spacing: Design.Space.xl) {
            PageLink("Legal") { LegalListView() }
            PageLink("DMCA Requests") { TakedownRequestView() }
        }
        .font(.footnote)
        .linkStyle()
        .frame(maxWidth: .infinity)
    }
}

enum SettingsSearch {
    static let pages: [String: [String]] = [
        "Plans": ["Upgrade", "Restore", "Lifetime", "Monthly", "Yearly", "Free Week", "Manage"],
        "Credentials": ["Last.fm", "Scrobble", "Sign In", "Password", "Spotify", "Client ID"],
        "General": ["Preload", "Download", "Wi-Fi", "Cellular", "Animated Covers", "Lyrics", "Lock Screen", "Accent Color",
                    "Color", "Speed", "Sleep Timer", "Sessions", "Place", "Location", "Clean", "Explicit", "Appearance",
                    "Crash Reports", "Privacy", "Network Activity"],
        "Equalizer": ["EQ", "Bass", "Treble", "Preset", "AutoEQ", "Headphones", "AirPods", "Preamp", "Balance", "Parametric", "Graphic"],
        "Modules": ["Sources", "YouTube Music", "Trackers", "Streaming", "Quality"],
        "Social": ["School", "Rankings", "Friend Requests", "Messages", "Favorite Four", "Share What I'm Playing", "Ghost"],
        "Debug": ["Freeze", "Screen Pictures", "Logs"],
        "Corners": ["Pictures", "Cards"],
        "Changelog": ["Roadmap", "What's New"],
        "Legal": ["Privacy", "Terms", "Licenses"],
        "DMCA Requests": ["Copyright", "Takedown", "DMCA"],
        "Suggest a feature/change": ["Feedback", "Support", "Email"],
    ]

    static func matches(_ query: String, page: String) -> Bool {
        let asked = query.trimmingCharacters(in: .whitespaces)
        guard !asked.isEmpty else { return true }
        return ([page] + (pages[page] ?? [])).contains { $0.localizedStandardContains(asked) }
    }
}
