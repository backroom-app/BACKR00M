# Cover map: "which picture for this song, and is it there yet" (read-only survey, Dec 12)

All paths under Backroom/. One fact underlies all of it: there is no cover rule. Every screen shows `MediaItem.artworkURL` (Core/Models/MusicModels.swift:29) from whichever copy of the item it holds, and four writers decide that field at different times.

## 1. Who decides the picture, and in what order
Writers (these set `artworkURL`):
- W1 Scan. Backend/Library/LibraryScanner.swift:472-485 takes the embedded tag picture and writes it to an album slot file (`storeSlotArtwork`) or a per-file file (`storeFileArtwork`, ArtworkStore.swift:102). A rescan keeps the old one when the new one is nil (`fresh ?? old`, :247).
- W2 Album reconcile. ArtworkStore.reconcileArtwork, Backend/Artwork/ArtworkStore.swift:208-334. Songs are grouped by `albumKey` (title + primary album artist, :184) and disc. The order is: a user disc choice (`discAssignments`, :262), then `automaticContent` (the most common original cover, then the bigger file, :569), then the biggest candidate in the registry (:281). The winner overwrites every song on that disc. Remote (non-file) covers are kept when nothing local exists (:290).
- W3 Tag override `customArtworkPath`. DatabaseStore.applyingCustomArtwork, Backend/Library/DatabaseStore.swift:412. It is applied when entries are read (:407-409) and in LibraryState.keep/retag (Backend/State/LibraryState.swift:463, 511). It beats W1/W2. Downloads write it too (OfflineDownloadManager.swift:575-603): the catalog cover is fetched into a slot and saved as the override, so a downloaded song is pinned to that cover for good.
- W4 Apple album facts. AlbumFactsStore (Backend/Search/AlbumFactsStore.swift). `resolved()` (:96-109) swaps in the saved Apple cover file, only for catalog items without an override, keyed `title|coverArtist` (:79). `downloadCover` (:140-153) writes the file, then DatabaseStore.replaceArtwork plus LibraryState `.playlistArtwork`.
- W5 Edit panel cover. LibraryState.applyCover, LibraryState.swift:494-504. It sets album and track `artworkURL` in LibraryState only.
- W6 Remote addresses: an Apple template filled by SearchHTTP.filled (Backend/Search/SearchProvider.swift:240; 1080-1400 px, CatalogProviders.swift:37, 267, 288), or a module URL. PlaybackResolver keeps the display row's art first, then the module match's (Backend/Search/PlaybackResolver.swift:128, 151). DatabaseStore.cacheLibraryArtwork/plantCachedArtwork (:541-590) later replaces remote URLs with local files.
- W7 Album tile/header. MediaLibrary.swift:600-607 uses the most common track cover, and `applyingAlbumViewDiscs` (:376-386) uses the chosen view disc's cover.

Readers (what each surface does with the field):
- ArtworkView (Views/Shared/ArtworkView.swift:144-310): file → ImageStore `.file(path)` → decode on background, with a 30×200 ms re-poll for a late file. Remote → ArtworkCache (`PictureAddress.same`) → 4 tries with backoff. Nil → note placeholder.
- Library rows/tiles: LibraryHome.swift:416 (album), :487 (song), LibraryListsView.swift:392, AlbumSongRow.swift:73, AlbumDetailView.swift:1275 (header = album.artworkURL), Search rows SearchView.swift:895/1092.
- Up Next: Views/NowPlaying/UpNextList.swift:233. It reads LibraryState's songs (:291-292), which are the current library copies.
- Now Playing: NativeNowPlaying.swift:189 uses `missingSong ? nil : track.artworkURL`, and MCUI uses `player.displayArtworkURL` (PlaybackCoordinator+MissingTracks.swift:37). Both read `player.currentTrack`, a copy made at play time and passed through AlbumFactsStore.resolved (PlaybackCoordinator.swift:318-319, 1119, 1130).
- Backdrops: AppleBackdropView.swift:205-215 rebases the file URL, then the fallback asset, then ArtworkLoader. NativeBackdrop.swift:94 and PopupTransition.swift:1570 use ArtworkLoader.uiImage (1400 px).
- Music bar: App/ContentView.swift:253-299. ArtworkLoader.barImage first, then ArtworkCache at 90 px baked, then a placeholder; a missing file always gets the placeholder (:527).
- Lock screen: PlaybackCoordinator.swift:1447-1455. Order: lyric still (LyricVideoStore.stillArtwork), then NowPlayingArtworkStore (Backend/Playback/NowPlayingArtwork.swift:85-130, keyed by cover URL, variant .lockScreen 1200), then nothing. Motion: AnimatedArtworkService.prepare (Backend/Artwork/AnimatedArtworkService.swift:113-187) uses the pinned choice, then the same album already shown (`showsAlbum`: motion album key OR address OR store id), then the Apple album id lookup, then the module. Its preview is ArtworkLoader(track.artworkURL).
- Lyric stills/clips: LyricVideoStore.coverFile (:259-282) uses a per-track `<id>-cover.jpg` on disk first, then the file decode or an own ArtworkDownload at 1400.
- Share card: SongShareSheet.swift:37 + CoverPicture (:240-250), with an own size path. Sent card :274, row :69.
- Social notes/inbox/reply: SocialCover (Views/Social/SocialSample.swift:282-292) draws a gradient from `SocialSong.colors`. SocialSong has no cover field, so friends' real songs show no real art.
- Stats/History: these use the item frozen in history. PlayHistoryStore Bucket takes the first play that had art (Backend/Library/PlayHistoryStore.swift:216). StatsGraph.swift:68-72 and RadioView.swift:560-663 read it. HistoryPieces.swift:11 shows `available ? url : nil`. A session shows its first play's art (HistorySessionPlays.swift:114).
- Playlists: PlaylistsView.swift:132 uses the first item WITH art. FavoritesView.swift:30 uses `items.first?.artworkURL` (nil if the first song has none).

## 2. Places that disagree
- Edit panel / Paste Image (W5) vs the player. LibraryState is updated, but `player.queue`/`currentTrack` keep their copies. Up Next shows the new cover; Now Playing, its backdrop, the music bar (barArt keyed by track id, task id = track id, ContentView.swift:253) and the lock screen keep the old one until the next song.
- AlbumFactsStore.resolved runs only on items entering the player and PlaylistStore (PlaylistStore.swift:66). Library rows show the Apple remote URL (or nothing) until downloadCover rewrites the DB, while Now Playing already shows the saved file. These are the same picture in different files, so they get separate ImageStore entries (`.file` vs `.remote`) and two decodes.
- Missing file: Now Playing/MCUI and History show none or a placeholder. Up Next, the lock screen (NowPlayingArtworkStore has no missing check) and Search show the cover. The music bar shows the placeholder.
- Album tile vs song row: the tile uses the majority cover (MediaLibrary.swift:607) or the view-disc cover, while rows use each track's own. A song with a one-off override shows a different cover in rows and the queue than on the tile.
- Favorites tile vs Playlists tile: first item vs first item with art.
- Lock-screen still vs Now Playing: the lyric still uses a per-track jpg that is never refreshed (LyricVideoStore.swift:260-264 keeps any lock-screen-sized file). After a cover change, the lock screen still shows the old cover while Now Playing shows the new one.
- Album identity uses three different keys: ArtworkStore.albumKey `title\0primaryAlbumArtist`, AlbumFactsStore `title|coverArtist`, and the motion key `title|coverArtist|type` (Core/Artwork/ArtworkLimits.swift:43). MediaLibrary.groupingKey (:437-447) prefers the folder. The same song can therefore be "in" different albums for its still, its Apple cover and its motion cover.
- Sizes: each surface asks a different source at a different size. Lock screen 1200, ArtworkLoader 1400, the lyric path 1400 through its own download (not ImageStore), and ArtworkView by points. `PictureAddress.same` unifies mzstatic addresses only; module/Deezer URLs are cached per exact address.

## 3. Edge cases today
- Late cover, view reused or song changed. ArtworkView keys its task on `url|bucket` and `.id(url)`, so a stale result is dropped. The music bar re-reads the URL each try but stops after the first success. AppleBackdrop guards with `key == currentKey`. AnimatedArtworkService queues `pendingTrack`. NowPlayingArtworkStore checks only `currentTrack`'s cover on republish.
- Failure stays for the whole session. NowPlayingArtworkStore.failed is never cleared (NowPlayingArtwork.swift:81, 109): one miss (offline, or the file not written yet) means no lock-screen cover for that address until relaunch. AlbumFactsStore `coverTried`/`factsTried` (:67, 132) work the same way, so an offline first try leaves the album tile without a cover until relaunch.
- A cover for a song no longer shown: AlbumFactsStore.downloadCover writes to every matching DB row and playlist even after the screen has gone (that is fine). LyricVideoStore keeps per-track jpgs with no owner check.
- Saved by one screen, not seen by another: W5 versus the player copies (above). A download's cover arrives through LibraryState `.downloadTagged`, but a queue that already holds the streamed item keeps its remote URL. A module cover is planted later by cacheLibraryArtwork and has the same player-copy gap.
- No cover anywhere: ArtworkView shows a note on `controlBackground`. The bar has its own baked placeholder (ArtworkView.swift:393); the lock screen sets no key; Social shows a gradient; ArtistPhotoView falls back to album art.
- Album id unknown: AnimatedArtworkService has no motion cover and clears. AlbumFactsStore needs a catalog track id (`catalogTrackID`, :115), so local files with an empty album tag (albumKey nil, ArtworkStore.swift:186) skip W2 completely.
- Two self-titled albums by one artist: W2 groups by `title + artist`, so Blue and Green (both "Weezer"/Weezer) share one registry record. `automaticContent` then gives every disc-1 song of both albums the majority cover. Motion: TODO already notes that local files map to one album id; AlbumFactsStore's key collides the same way.

## 4. Covers kept outside the shared Store/ImageStore, and work on the main thread
Kept apart:
- ContentView `@State barArt [String: UIImage]` (App/ContentView.swift:50).
- AnimatedCover `FrameVideoSource.latestFrames [URL: CGImage]` static (Views/Shared/AnimatedCover.swift:196).
- NowPlayingArtworkStore.failed (NowPlayingArtwork.swift:81).
- AlbumFactsStore `coverTried`, `factsTried` statics.
- LyricVideoStore `stillCache`, `stillsInFlight`, plus per-track `-cover.jpg` files on disk (LyricVideoStore.swift:260, 302-303).
- AnimatedArtworkService `artwork`, `artworkShown`, `pinnedArtwork`, `noMotion` (:60, 196).
- PopupTransition `fullArt`/`fullArtURL` (:1563).
- ArtworkView `@State loadedImage/remoteImage` (per-view copies) and the static `loggedArtFailures`.
- ArtworkCache `claimed` set.
- AppleBackdrop Coordinator `currentKey`, MCUIFeed `backdropKey`.

On the main thread:
- AlbumFactsStore.resolved inside @MainActor play/playNext/playAfter: a fileExists per item (savedCover :93).
- AlbumFactsStore.facts → fetchCoverIfMissing fileExists (:71).
- LibraryState.keep/retag → applyingCustomArtwork → rebasedArtworkURL (up to 2 fileExists) per item (LibraryState.swift:463, 511; ArtworkStore.swift:118-128).
- AppleBackdropView.Coordinator.loadImage (@MainActor, :206) calls rebasedArtworkURL.
- ArtworkLoader.bakedBar renders synchronously on main (ArtworkView.swift:356).
- `isTrackMissing` fileExists per call (MissingTracks.swift:11) runs inside view bodies through displayArtworkURL.

## Proposal: one Core rule, `SongCover.pick`
Inputs (all plain values, Foundation only):
- the song's own embedded/slot file
- the user override path (edit panel, Paste Image, download)
- the album slot winner (disc choice or majority) and the view-disc choice
- the saved Apple facts file and the Apple/module remote address
- whether the audio file is missing
- one album identity: the folder group key, plus year or store id so self-titled albums split
- what each file-exists check found
- whether a fetch has failed recently, and when

Output: `.file(URL)`, `.remote(URL, picture: PictureAddress.same)`, `.none(reason)`, plus `pending` (a better source is being fetched), `retryAfter` and a version that changes when any input changes. The order is user override, then disc choice, then the song's own cover (when it differs from the album majority and the user kept it), then the album slot, then the saved Apple file, then the remote address. A missing file shows the cover dimmed everywhere, or nowhere; one rule, owner's pick.

Callers that would switch to the rule:
- ArtworkView callers through one `CoverView(song)`
- UpNextList, Now Playing (Native + MCUI displayArtworkURL), ContentView barArt, NowPlayingArtworkStore, LyricVideoStore.coverFile/stillArtwork, AnimatedArtworkService preview, AppleBackdrop/NativeBackdrop/PopupTransition
- SongShareSheet CoverPicture, History/Stats rows, the Playlists/Favorites tiles, MediaLibrary album tile
- AlbumFactsStore.resolved (becomes an input, no longer a rewrite)

The player should also hold song ids and read the shown cover from LibraryState, so W5 reaches Now Playing and the lock screen at once. Failure memory would move into the Store with a TTL instead of session-long sets. A single album identity would replace the three keys.
