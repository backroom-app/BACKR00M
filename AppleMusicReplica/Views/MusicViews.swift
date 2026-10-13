import SwiftUI

// Backend-bound presentation glue: the traced AlbumDetailView and the cover
// artwork helpers, plus the Last.fm settings screen. The Now Playing /
// album screens are the traced designs (AlbumDetailView, NowPlayingView)
// fed with real MediaItems via AlbumPresentation.

// MARK: - Local album → traced album detail

struct LocalAlbumView: View {
    let album: LocalAlbum
    @ObservedObject private var player = MusicBackend.shared.player
    @State private var pendingAdd: PendingPlaylistAdd?

    @ObservedObject private var library = MediaLibrary.shared

    var body: some View {
        // SORT FIX: canonical album order (disc → track# → title). Without
        // this, rows followed the SCANNER's file enumeration — a fully-tagged
        // album like I AM MUSIC showed its tagged numbers scrambled. The
        // sorted array feeds BOTH the display album AND playback, so row
        // taps / Play Next / shuffle all follow the displayed order.
        let tracks = AlbumPresentation.canonicalOrder(album.tracks)
        // Duplicate copies are computed per render from the LIVE library —
        // not `album` — so the menu reflects the library as it is now (e.g.
        // the other copy still exists after an earlier archive lands).
        let duplicateMap = library.duplicateCopies(in: library.albums)
        let display = AlbumPresentation
            .makeAlbum(title: album.title,
                       artists: album.artistName,
                       artworkURL: album.artworkURL,
                       tracks: tracks)
            // The yellow row badge comes from the same live map.
            .markingDuplicates(Set(duplicateMap.keys))
        AlbumDetailView(
            album: display,
            onPlay: { start(tracks, shuffled: false) },
            onShuffle: { start(tracks, shuffled: true) },
            onSelectSong: { index in playAt(tracks, index) },
            menuActions: [
                // MENU OVERHAUL: Apple's album 3-dot menu shape — Play Next
                // queue insertion (after the playing track, falling back to
                // starting the album when nothing plays), then the playlist/
                // share strip. Play and Shuffle stay on the header buttons
                // (onPlay/onShuffle). No Play Last — the owner removed it.
                AlbumMenuAction(title: "Play Next",
                                systemImage: "text.line.first.and.arrowtriangle.forward") {
                    player.playNext(tracks)
                },
                AlbumMenuAction(title: "Add to Playlist…",
                                systemImage: "text.badge.plus") {
                    pendingAdd = PendingPlaylistAdd(items: tracks)
                },
                AlbumMenuAction(title: "Share Album",
                                systemImage: "square.and.arrow.up") {
                    // No vendor link exists for a local album — share a text
                    // card: title/artist plus the FULL tracklist in the
                    // album's canonical play order (owner request).
                    ShareKit.present([shareText(for: display)])
                }
            ],
            onAddSongToPlaylist: { song in
                guard let track = tracks.first(where: { $0.id == song.sourceID }) else { return }
                pendingAdd = PendingPlaylistAdd(items: [track])
            },
            onArchiveSong: { song in archive(song, in: tracks) },
            duplicateCopies: { song in
                (duplicateMap[song.sourceID ?? ""] ?? []).map {
                    AlbumDetailView.SongDuplicate(sourceID: $0.sourceID,
                                                  albumTitle: $0.albumTitle)
                }
            },
            onArchiveDuplicate: { sourceID in
                archiveCopy(withID: sourceID)
            }
        )
        .sheet(item: $pendingAdd) { add in
            AddToPlaylistSheet(items: add.items)
        }
    }

    /// Swipe-delete target: moves the song's file into Documents/Archive and
    /// rescans the library (the row hides at once; the rescan lands after).
    /// Non-file tracks (streams) can't move — returns false to keep the row.
    private func archive(_ song: Song, in tracks: [MediaItem]) -> Bool {
        archiveCopy(withID: song.sourceID, fallbackTracks: tracks)
    }

    /// Moves the file of the track with backend id `sourceID` into
    /// Documents/Archive and rescans. Looks the id up in the LIVE library —
    /// for the duplicate actions that is the OTHER album's copy, not a row
    /// of this screen — falling back to this album's tracks (the swipe path).
    /// Non-file tracks (streams) can't move; false keeps the row.
    private func archiveCopy(withID sourceID: String?,
                             fallbackTracks tracks: [MediaItem]? = nil) -> Bool {
        guard let sourceID else { return false }
        let track = MediaLibrary.shared.albums
            .flatMap(\.tracks)
            .first { $0.id == sourceID }
            ?? tracks?.first { $0.id == sourceID }
        guard let track,
              case .localFile(let fileURL) = track.source,
              (try? LibraryScanner.archiveFile(at: fileURL)) != nil else { return false }
        Task { await MediaLibrary.shared.refresh() }
        return true
    }

    private func start(_ tracks: [MediaItem], shuffled: Bool) {
        guard !tracks.isEmpty else { return }
        if shuffled && !player.isShuffled { player.toggleShuffle() }
        let first = shuffled ? Int.random(in: 0..<tracks.count) : 0
        Task { try? await player.play(tracks[first], queue: tracks) }
    }

    /// Share card: "Title — Artist" plus the FULL numbered tracklist in the
    /// album's canonical play order — the owner wants the whole album text,
    /// not just the title line.
    private func shareText(for album: Album) -> String {
        let list = album.songs.enumerated()
            .map { "\($0.offset + 1). \($0.element.title)" }
            .joined(separator: "\n")
        return "\(album.title) — \(album.artists)\n\n\(list)"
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
    /// Corner-radius override. Defaults to the proportional `size * 0.04`
    /// (Apple's continuous-corner ratio); library grid tiles pass an explicit
    /// value because the trace measures ~1pt rounder than the ratio at 169pt.
    var cornerRadius: CGFloat? = nil
    /// Circle crop (artist rows) instead of the rounded rect.
    var circular: Bool = false

    private var radius: CGFloat { cornerRadius ?? size * 0.04 }

    /// Cached UIImage per file path so a rendered cover isn't re-read from
    /// disk on every SwiftUI recompute (a fresh scan writes the file right
    /// after the row first renders — the cache keeps the first successful
    /// decode; `.task` below re-checks the file so the art pops in the moment
    /// it lands on disk).
    private static var fileCache: [String: UIImage] = [:]
    @State private var loadedImage: UIImage?

    private var image: UIImage? {
        guard let url, url.isFileURL else { return nil }
        if let cached = Self.fileCache[url.path] { return cached }
        guard let image = UIImage(contentsOfFile: url.path) else { return nil }
        Self.fileCache[url.path] = image
        return image
    }

    var body: some View {
        Group {
            if let url, url.isFileURL {
                // LOCAL FILE FAST PATH: artwork on disk loads synchronously, so
                // the album art is present the instant the screen appears
                // instead of flashing AsyncImage's placeholder while it
                // resolves. This is the album-header/queue art path — local
                // covers should never lag.
                if let image = loadedImage ?? image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    placeholder
                }
            } else if let url {
                // Remote catalog art. Cache-first: a screen that prefetched the
                // pictures it is about to draw (the artist page does — see
                // `ArtworkCache`) gets them on the first frame, with no
                // placeholder and no fade. `AsyncImage` below is the fallback
                // for what the prefetch didn't cover, and it stores what it
                // loads so scrolling back is instant too.
                if let cached = ArtworkCache.shared.image(for: url) {
                    Image(uiImage: cached)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .task {
                                    await ArtworkCache.shared.remember(
                                        url, pixels: ArtworkCache.pixels(for: size))
                                }
                        case .failure:
                            placeholder
                        default:
                            ZStack { placeholder; ProgressView() }
                        }
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
        .clipShape(circular ? AnyShape(Circle()) : AnyShape(RoundedRectangle(cornerRadius: radius)))
        .overlay(artworkHairline)
        // First-scan case: the cover file may be written a moment after this
        // row first renders (a growing scan). Re-check so the art appears as
        // soon as it exists rather than leaving the placeholder.
        .task(id: url) {
            guard let url, url.isFileURL else { return }
            for _ in 0..<10 {
                if let img = image {
                    loadedImage = img
                    return
                }
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }
        // Remount per URL: `loadedImage` otherwise survives song switches and
        // takes precedence over the new cover (the "stale art on skip" bug).
        .id(url)
    }

    /// Inside 1 px hairline matching the Search genre grid: rounded-rect or
    /// circular to follow the clip.
    @ViewBuilder
    private var artworkHairline: some View {
        if circular {
            Circle()
                .stroke(.white.opacity(0.1), lineWidth: 1.0 / 3.0)
                .padding(1.0 / 6.0)
        } else {
            RoundedRectangle(cornerRadius: max(0, radius - 1.0 / 6.0))
                .stroke(.white.opacity(0.1), lineWidth: 1.0 / 3.0)
                .padding(1.0 / 6.0)
        }
    }

    private var placeholder: some View {
        Group {
            if circular {
                Circle().fill(Palette.controlBackground)
            } else {
                RoundedRectangle(cornerRadius: radius)
                    .fill(Palette.controlBackground)
            }
        }
            .overlay(Image(systemName: "music.note")
                .font(.system(size: size * 0.3))
                .foregroundStyle(.white.opacity(0.4)))
    }
}

/// Loads a track's cover art into a UIImage (for places that need one — the
/// popup bar item, the Now Playing palette background). File URLs load
/// synchronously; remote catalog URLs fetch over the network. Cached per URL.
@MainActor
enum ArtworkLoader {
    private static var cache: [String: UIImage] = [:]

    static func uiImage(from url: URL?) async -> UIImage? {
        guard let url else { return nil }
        let key = url.absoluteString
        if let cached = cache[key] { return cached }
        var image: UIImage?
        if url.isFileURL {
            image = UIImage(contentsOfFile: url.path)
        } else if let (data, _) = try? await URLSession.shared.data(from: url) {
            image = UIImage(data: data)
        }
        if let image { cache[key] = image }
        return image
    }

    /// Popup-bar art: the raw cover baked to a 90px square with the traced
    /// music-bar treatment, because the bar's image view is
    /// framework-rendered and can't take a SwiftUI overlay. Reference is the
    /// trace's 88-unit art (rx16, 1-unit centered white-5% stroke), scaled to
    /// px. If LNPopup's own clip radius eats the baked corners, shrink the
    /// baked radius — device check, one number.
    static func barImage(from url: URL?) async -> UIImage? {
        guard let src = await uiImage(from: url) else { return nil }
        let key = (url?.absoluteString ?? "") + ".bar90"
        if let cached = cache[key] { return cached }
        let px: CGFloat = 90
        let radius = 16.0 / 88.0 * px
        let line = 1.0 / 88.0 * px
        var format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let baked = UIGraphicsImageRenderer(
            size: CGSize(width: px, height: px), format: format
        ).image { _ in
            let full = CGRect(x: 0, y: 0, width: px, height: px)
            let path = UIBezierPath(
                roundedRect: full.insetBy(dx: line / 2, dy: line / 2),
                cornerRadius: radius
            )
            path.addClip()
            let s = src.size
            guard s.width > 0, s.height > 0 else { return }
            let m = max(px / s.width, px / s.height)
            let w = s.width * m, h = s.height * m
            src.draw(in: CGRect(x: (px - w) / 2, y: (px - h) / 2, width: w, height: h))
            path.lineWidth = line
            UIColor.white.withAlphaComponent(0.05).setStroke()
            path.stroke()
        }
        cache[key] = baked
        return baked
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
    @ObservedObject private var spotify = SpotifySettings.shared
    @ObservedObject private var spotifyClient = SpotifyClient.shared
    @ObservedObject private var mod = ModSettings.shared


    @State private var username = ""
    @State private var password = ""
    @State private var message: String?
    @State private var busy = false

    @ObservedObject private var library = MediaLibrary.shared
    @State private var missingTracks: [MediaItem] = []
    @State private var expandedArtworkAlbum: String?
    @State private var confirmRegenerate = false
    @State private var databaseMessage: String?
    @State private var artworkAlbums: [ArtworkStore.AlbumArtworkOptions] = []

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    // Last.fm: ONE section, not two. Credentials and the
                    // account sign-in used to be separate sections, with
                    // Spotify / Mod / artwork wedged between them, so the
                    // whole Last.fm flow was scattered across the screen.
                    TextField("API key", text: $settings.apiKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Shared secret", text: $settings.apiSecret)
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
                } header: {
                    Text("Last.fm")
                } footer: {
                    Text("Saved automatically and kept across launches. Get the key and secret at last.fm/api/account.")
                }

                spotifySection

                modSettingsSection

                partyComponentsSection

                artworkSection

                databaseSection
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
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
            .alert("Database", isPresented: Binding(
                get: { databaseMessage != nil },
                set: { if !$0 { databaseMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(databaseMessage ?? "")
            }
            .task {
                // Don't snapshot the missing list mid-scan: every file reads
                // as missing until the scan lands. It recomputes below.
                if !library.isScanning {
                    missingTracks = DatabaseStore.missingTracks()
                }
                reloadArtworkOptions()
            }
            .onChange(of: library.isScanning) { _, scanning in
                if !scanning {
                    missingTracks = DatabaseStore.missingTracks()
                    reloadArtworkOptions()
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Party components

    /// The PartyKit gallery: every reimplemented PartyUI component, live, one
    /// row each. Deliberately a push, not a sheet — it can be long.
    private var partyComponentsSection: some View {
        Section {
            NavigationLink {
                PartyComponentsView()
            } label: {
                // showChevron off: the NavigationLink draws its own.
                NavigationLabel(text: "Party components",
                                icon: "square.grid.2x2",
                                footer: "Every PartyUI component, live",
                                showChevron: false)
            }
        } footer: {
            Text("A dependency-free reimplementation of PartyUI's components — no package added.")
        }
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
                Toggle("Lock-screen lyrics", isOn: $mod.lockScreenLyrics)
                settingDescription("Time synced lyrics show on lock screen with animated album art")
            }
            VStack(alignment: .leading, spacing: 3) {
                // OWNER DECISION 2026-10-13: artist logos are always on, so
                // there is no toggle here any more. The removal is not a
                // silent regression — OnlineArtistView now draws the page's
                // own lettering whenever the asset exists.
                settingDescription("Artist pages always show the artist's official logo lettering instead of their plain name, when one exists.")
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Hide the tool-bar background", isOn: $mod.hideToolbarBackground)
                settingDescription("Hide iOS 27 background from toolbar.")
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Separate search tab (iOS 26)", isOn: $mod.connectedSearchTab)
                settingDescription("Enables the iOS 26 separate search tab. Off shows the iOS 27 search tab.")
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Keep one animated cover", isOn: $mod.pinAnimatedArtwork)
                settingDescription("Use the same animated album cover on lock screen")
                if mod.pinAnimatedArtwork {
                    pinnedCoverRow
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Tick-free art morph (spike)", isOn: $mod.nativeMorph)
                settingDescription("Artwork rides the bar's own animation instead of the per-tick follower. Experimental — off unless testing.")
            }
        } header: {
            Text("Mod settings")
        } footer: {
            Text("Lyrics display with no account.")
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
            Toggle("Use Spotify search ranking", isOn: $spotify.isEnabled)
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
            Text("Free Client ID and Secret from developer.spotify.com/dashboard "
                 + "(no redirect URI needed). Used only to decide which version "
                 + "of a song you meant and in what order results appear — no "
                 + "login, and nothing ever plays from Spotify. Only tracks your "
                 + "other sources can play are listed.")
        }
    }

    // MARK: - Album artwork pickers

    /// Albums with several covers (multiple discs, or one disc with several
    /// observed covers) expand inline: tap the row, pick covers under it.
    /// Only shown when there's a choice. Everything applies instantly.
    private var artworkSection: some View {
        Group {
            if !artworkAlbums.isEmpty {
                Section {
                    ForEach(artworkAlbums) { album in
                        VStack(alignment: .leading, spacing: 0) {
                            Button {
                                withAnimation {
                                    expandedArtworkAlbum =
                                        (expandedArtworkAlbum == album.key) ? nil : album.key
                                }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(album.title)
                                            .foregroundStyle(.white)
                                            .lineLimit(1)
                                        Text(artworkSubtitle(album))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer(minLength: 4)
                                    Image(systemName: "chevron.down")
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                        .rotationEffect(.degrees(expandedArtworkAlbum == album.key ? 180 : 0))
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            if expandedArtworkAlbum == album.key {
                                AlbumArtworkEditor(
                                    albumKey: album.key,
                                    album: album,
                                    onChanged: { reloadArtworkOptions() }
                                )
                                .padding(.top, 10)
                            }
                        }
                    }
                } header: {
                    Text("Album artwork")
                } footer: {
                    Text("Choose which disc's cover each album shows, and assign the covers discs use. Unchanged discs keep the cover most of their songs carry.")
                }
            }
        }
    }

    private func artworkSubtitle(_ album: ArtworkStore.AlbumArtworkOptions) -> String {
        let covers = album.discs.reduce(0) { $0 + $1.options.count }
        let discLabel = album.discs.count == 1 ? "disc" : "discs"
        return "\(covers) cover\(covers == 1 ? "" : "s") across \(album.discs.count) \(discLabel)"
    }

    private func reloadArtworkOptions() {
        artworkAlbums = ArtworkStore.artworkChoicesModel().filter { $0.hasChoices }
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
                // While the first scan is still running, every file looks
                // "missing" — say so instead of flashing the whole library
                // orange. The real missing list lands when the scan ends.
                HStack(spacing: 8) {
                    ProgressView().controlSize(.small)
                    Text("Reloading songs…")
                        .foregroundStyle(.secondary)
                }
            } else if missingTracks.isEmpty {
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
        DatabaseStore.deleteFromDatabase(itemIDs: ids)
        missingTracks = DatabaseStore.missingTracks()
        Task { await library.refresh() }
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

// MARK: - Per-album artwork picker (Settings)

/// Pick which disc's cover an album shows and assign the covers its discs
/// use. Unassigned discs keep the cover most of their songs carry (set at
/// scan time). Every change re-points the affected disc's rows and refreshes
/// the library, so the grid/header/Now Playing update immediately.
/// The inline per-album cover editor (expanded inside the artwork
/// section — no pushed view). Same pickers the old sheet had: display
/// disc + per-disc cover grids. Everything applies instantly.
private struct AlbumArtworkEditor: View {
    private let albumKey: String
    @State private var album: ArtworkStore.AlbumArtworkOptions
    @ObservedObject private var library = MediaLibrary.shared
    var onChanged: () -> Void = {}

    init(albumKey: String, album: ArtworkStore.AlbumArtworkOptions,
         onChanged: @escaping () -> Void = {}) {
        self.albumKey = albumKey
        _album = State(initialValue: album)
        self.onChanged = onChanged
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if album.discs.count > 1 {
                Picker("Show in album view", selection: Binding(
                    get: { album.albumViewDisc },
                    set: { disc in
                        ArtworkStore.setAlbumViewDisc(albumKey: albumKey, disc: disc)
                        refresh()
                    }
                )) {
                    ForEach(album.discs, id: \.disc) { disc in
                        Text("Disc \(disc.disc)").tag(disc.disc)
                    }
                }
                .pickerStyle(.segmented)
            }

            ForEach(album.discs.filter { $0.options.count > 1 }, id: \.disc) { disc in
                VStack(alignment: .leading, spacing: 6) {
                    Text("Disc \(disc.disc)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    coverChoices(for: disc)
                    if disc.assignedContentID != nil {
                        Button {
                            apply(contentID: nil, disc: disc.disc)
                        } label: {
                            Label("Use automatic (most common)", systemImage: "wand.and.stars")
                        }
                        .font(.footnote)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func coverChoices(for disc: ArtworkStore.DiscArtworkOptions) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 12)], spacing: 12) {
            ForEach(disc.options) { option in
                let selected = option.contentID == disc.currentContentID
                Button {
                    apply(contentID: option.contentID, disc: disc.disc)
                } label: {
                    VStack(spacing: 6) {
                        ZStack(alignment: .topTrailing) {
                            ArtworkView(url: option.fileURL, size: 100)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            RoundedRectangle(cornerRadius: 8)
                                .strokeBorder(selected ? Color.accentColor : Color.clear, lineWidth: 3)
                                .frame(width: 100, height: 100)
                            if selected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundStyle(Color.accentColor)
                                    .background(Circle().fill(.black.opacity(0.65)))
                                    .padding(4)
                            }
                        }
                        Text("\(option.rows) \(option.rows == 1 ? "song" : "songs")")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .listRowBackground(Color.clear)
    }

    private func apply(contentID: String?, disc: Int) {
        Task { @MainActor in
            ArtworkStore.chooseDiscArtwork(albumKey: albumKey, disc: disc, contentID: contentID)
            await library.refresh()
            reload()
        }
    }

    private func refresh() {
        Task { @MainActor in
            await library.refresh()
            reload()
            onChanged()
        }
    }

    private func reload() {
        if let fresh = ArtworkStore.artworkChoicesModel().first(where: { $0.key == albumKey }) {
            album = fresh
        }
    }
}
