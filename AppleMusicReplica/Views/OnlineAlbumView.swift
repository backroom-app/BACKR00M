import SwiftUI

/// An online album, opened from a Search result.
///
/// The traced `AlbumDetailView` is reused exactly as the local library uses it:
/// the fetched tracks go through the same `AlbumPresentation.makeAlbum`, so the
/// layout, numbering and metadata line are identical to a local album's. Only
/// the source of the tracks differs — these are catalog rows, so playback goes
/// through the full-length resolver the same way a search hit does.
struct OnlineAlbumView: View {
    @State private var album: OnlineAlbum

    init(album: OnlineAlbum) {
        _album = State(initialValue: album)
    }

    @ObservedObject private var player = MusicBackend.shared.player
    @State private var tracks: [MediaItem] = []
    /// Every track is in the library (as a row or a download). Drives
    /// Apple's flow: + until added, then the download circle.
    @State private var inLibrary = false
    @State private var libraryAlbum: LocalAlbum?
    /// Nil while the tracklist has not been asked for yet; a non-nil value
    /// means "the list is settled" (success or failure).
    @State private var status: LoadStatus = .pending
    @State private var pendingAdd: PendingPlaylistAdd?
    @State private var foundArtistID: String?

    private var artistID: String? { album.artistID ?? foundArtistID }
    @Environment(\.albumVersionsShown) private var shownVersions
    private var versionPartners: [OnlineAlbum] { shownVersions.filter { $0.id != album.id } }

    /// The album's fetch state, kept separate from `tracks` on purpose.
    ///
    /// The view paints from the album row we were handed — title, artist,
    /// artwork, year, explicit badge — and those are all we have on first
    /// paint. Only the SONG NAMES are missing, so the page shows immediately
    /// with its header, its track count, and the rows filling in as the
    /// provider answers. The old `isLoading` bool forced a full-screen
    /// spinner first, which made an album open feel like a network request
    /// even when the cover was already on screen.
    private enum LoadStatus: Equatable {
        case pending
        case loaded
        case failed(String)
    }

    /// Apple's own header line + editorial notes, when the amp-api answers.
    @State private var facts: AppleSearchSuggestions.AlbumFacts?
    private var cachedFacts: AppleSearchSuggestions.AlbumFacts? {
        facts ?? AlbumFactsStore.facts(title: album.title, artist: album.artistName)
    }

    private var displayAlbum: Album {
        var display = AlbumPresentation.makeAlbum(
            title: album.title,
            // Prefer the album row's own artist: the fetched tracks
            // may credit a per-track featured artist, and the album
            // header should name the album's artist.
            artists: album.artistName,
            artworkURL: cachedFacts?.artworkURL.flatMap(URL.init(string:)) ?? album.artworkURL ?? tracks.first?.artworkURL,
            tracks: tracks,
            // While the tracklist loads, keep the row count honest
            // to what the album says it has (search payloads carry
            // it) instead of dropping the rows entirely.
            placeholderCount: album.trackCount,
            fallbackGenreYear: cachedFacts?.headerLine
        )
        display.description = cachedFacts?.notes
        return display
    }

    private func refreshInLibrary() {
        let rows = Set(DatabaseStore.cachedTracks().map(\.id))
        let downloaded = OfflineDownloadManager.loadRemap()
        inLibrary = !tracks.isEmpty && tracks.allSatisfy { rows.contains($0.id) || downloaded[$0.id] != nil }
        guard inLibrary else {
            libraryAlbum = nil
            return
        }
        let ids = Set(tracks.map(\.id) + tracks.compactMap { downloaded[$0.id] })
        libraryAlbum = MediaLibrary.shared.albums.first { $0.tracks.contains { ids.contains($0.id) } }
        TouchLog.log("online album \(album.title) in library, library page found=\(libraryAlbum != nil)")
    }

    var body: some View {
        // `.pending` no longer means "spinner": it means "the header is ready,
        // the tracklist is still in flight" (see the row-level placeholder).
        Group {
            if let libraryAlbum {
                LocalAlbumView(album: libraryAlbum)
            } else if case .failed(let message) = status {
                ContentUnavailableView("Album unavailable",
                                       systemImage: "exclamationmark.triangle",
                                       description: Text(message))
            } else {
                AlbumDetailView(
                    album: displayAlbum,
                    artistTarget: { name in
                        AlbumArtistTarget.resolve(tapped: name,
                                                  credits: ArtistCredits.names(album.artistName),
                                                  artistID: artistID) { inLibrary in
                            LibraryListsMemo.shared.artists(LibraryState.shared)
                                .contains { $0.name.caseInsensitiveCompare(inLibrary) == .orderedSame }
                        }
                    },
                    onPlay: { start(shuffled: false) },
                    onShuffle: { start(shuffled: true) },
                    onSelectSong: { index in play(at: index) },
                    menuActions: [
                        // MENU OVERHAUL: an album opened from search that
                        // isn't in the library gets Add to Library (the whole
                        // track list persists as catalog rows) and Share —
                        // then the playlist action.
                        AlbumMenuAction(title: "Add to Library",
                                        systemImage: "plus.square") {
                            DatabaseStore.addToLibrary(tracks)
                        },
                        AlbumMenuAction(title: "Download Offline",
                                        systemImage: DownloadMenuSymbol.name) {
                            let items = tracks
                            let title = album.title
                            Task {
                                await OfflineDownloadManager.shared.downloadBatch(items, label: title)
                            }
                        },
                        AlbumMenuAction(title: "Share",
                                        systemImage: "square.and.arrow.up") {
                            // Instance member, not Self.: sharePayload is a
                            // computed instance property (vendor URL or text
                            // card); Self. names the type and is a hard error.
                            ShareKit.present([sharePayload])
                        },
                        AlbumMenuAction(title: "Add to Playlist…",
                                        systemImage: "text.badge.plus") {
                            pendingAdd = PendingPlaylistAdd(items: tracks)
                        }
                    ],
                    onAddSongToPlaylist: { song in
                        guard let track = tracks.first(where: { $0.id == song.sourceID }) else { return }
                        pendingAdd = PendingPlaylistAdd(items: [track])
                    },
                    onDownloadSong: { song in
                        guard let track = tracks.first(where: { $0.id == song.sourceID }) else { return }
                        Task { await OfflineDownloadManager.shared.download(track) }
                    },
                    activeSourceID: player.currentTrack?.id,
                    activeIsPlaying: player.isPlaying,
                    onDownloadAlbum: inLibrary ? {
                        let items = tracks
                        let title = album.title
                        let partners = versionPartners
                        Task {
                            let all = await items + OnlineAlbumVersionsPage.tracks(of: partners)
                            await OfflineDownloadManager.shared.downloadBatch(all, label: title)
                        }
                    } : nil,
                    onCancelAlbumDownload: {
                        AlbumDownloads.cancel(tracks)
                        let partners = versionPartners
                        Task { AlbumDownloads.cancel(await OnlineAlbumVersionsPage.tracks(of: partners)) }
                    },
                    onAddAlbumToLibrary: inLibrary ? nil : {
                        DatabaseStore.addToLibrary(tracks)
                        let partners = versionPartners
                        Task { DatabaseStore.addToLibrary(await OnlineAlbumVersionsPage.tracks(of: partners)) }
                    },
                    onShareAlbum: {
                        ShareKit.present([sharePayload])
                    },
                )
            }
        }
        // No title in the toolbar: the album name is already the header, and
        // a second copy in the bar is not what Apple Music shows. The
        // inline mode stays, so the back chevron keeps its bar.
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .task { await load() }
        .task {
            guard album.artistID == nil, album.provider == .itunes else { return }
            foundArtistID = await ITunesProvider.artistID(forAlbum: album.albumID)
        }
        .onChange(of: tracks) {
            refreshInLibrary()
            LibraryState.shared.apply(.remember(tracks))
        }
        .onChange(of: LibraryState.shared.contentVersion) { refreshInLibrary() }
        .onReceive(MediaLibrary.shared.$albums.dropFirst()) { _ in refreshInLibrary() }
        .task {
            // amp-api ids are Apple's collection ids, i.e. the iTunes provider's.
            guard album.provider == .itunes, AlbumFactsStore.needsFetch(title: album.title, artist: album.artistName) else { return }
            guard let fetched = await AppleSearchSuggestions.shared.albumFacts(albumID: album.albumID),
                  !Task.isCancelled else { return }
            facts = fetched
            AlbumFactsStore.save(fetched, title: album.title, artist: album.artistName)
        }
        .sheet(item: $pendingAdd) { add in
            AddToPlaylistSheet(items: add.items)
        }
    }

    private func load() async {
        // Don't refetch a list we already hold: `task` re-runs on identity
        // changes (and NavigationLink can re-evaluate it) and one request
        // per open is the point.
        guard tracks.isEmpty, status != .loaded else { return }
        status = .pending
        do {
            let fetched = try await SearchService.shared.tracks(for: album)
            TouchLog.log("online album tracks landed \(album.title) id=\(album.albumID) art=\(album.artworkURL?.lastPathComponent ?? "nil") first=\(fetched.first?.albumTitle ?? "nil")")
            // ONE canonical order everywhere (disc → track# → title,
            // unnumbered last): this array feeds both makeAlbum's display AND
            // play(at:)'s index, so the two can never disagree. The old
            // inline sort differed on unnumbered rows (it put them FIRST),
            // which would have desynced row taps from the displayed order.
            let ordered = AlbumPresentation.canonicalOrder(fetched)
            await MainActor.run {
                tracks = ordered
                status = ordered.isEmpty
                    ? .failed("This album has no playable tracks.")
                    : .loaded
            }
        } catch {
            await MainActor.run {
                status = .failed(error.localizedDescription)
            }
        }
    }

    private func start(shuffled: Bool) {
        StartPlayback.album(tracks, shuffled: shuffled)
    }

    private func play(at index: Int) {
        let plan = SongVideoChoice.shared.queue(tracks, tapped: index)
        guard let start = plan.tapped, plan.items.indices.contains(start) else { return }
        Task { try? await player.play(plan.items[start], queue: plan.items) }
    }

    /// Share payload: the vendor's own album URL when the provider maps to
    /// one, else a "Title — Artist" text card. `any Sendable` (not `Any`) so
    /// handing it to ShareKit's activity sheet survives Swift 6's data-race
    /// check — both shapes are URL/String underneath.
    private var sharePayload: any Sendable {
        switch album.provider {
        case .itunes:
            if let url = URL(string: "https://music.apple.com/us/album/\(album.albumID)") {
                return url
            }
        default:
            break
        }
        return ShareText.card(album.title, album.artistName)
    }
}

struct OnlineAlbumVersionsPage: View {
    let album: OnlineAlbum
    @State private var page: Int

    init(album: OnlineAlbum) {
        self.album = album
        _page = State(initialValue: album.versions?.firstIndex { $0.id == album.id } ?? 0)
    }

    var body: some View {
        if let versions = album.versions, versions.count > 1 {
            SwipePager(count: versions.count, page: $page, cards: true,
                       background: { AnyView(AlbumBackdrop(url: versions[$0].artworkURL)) }) { index in
                OnlineAlbumView(album: versions[index])
            }
            .environment(\.albumVersionsShown, versions)
        } else {
            OnlineAlbumView(album: album)
        }
    }

    static func tracks(of versions: [OnlineAlbum]) async -> [MediaItem] {
        var all: [MediaItem] = []
        for version in versions {
            if let fetched = try? await SearchService.shared.tracks(for: version) { all += fetched }
        }
        return all
    }
}

extension EnvironmentValues {
    @Entry var albumVersionsShown: [OnlineAlbum] = []
}
