# Caches

Every cache in `Backroom/`: each `Store` and `Shelf` built (`Backroom/Backend/Store/Cache.swift`), the picture cache (`ImageStore`), and each `CacheMisses` rule (`Backroom/Core/Shared/StoreLookup.swift`) that says when a miss is tried again. Written from the code by `python3 scripts/code-map.py --write`; `python3 scripts/code-map.py --check` fails when it is out of date. Read from the declarations by patterns, not a compiler: sizes and ages are worked out from the numbers and constants they name, a freshness or save rule is shown as written, and what happens on a miss is read from the calls on the cache in its own file.

42 caches, 16 miss rules.

## Caches

| Name | File | Holds (key → value) | Size | How long it lives | On a miss |
|---|---|---|---|---|---|
| AlbumQuality (Store `files`) | `Backend/Albums/AlbumQuality.swift:31` | String → Saved | 4000 in memory | saved in Caches/AlbumQuality, kept until its version changes; never goes stale | worked out again by the caller and put back |
| AlbumTracks (Store `albumTrackLists`) | `Backend/Search/SearchService.swift:358` | String → AlbumTrackList | 50 in memory | saved in Caches/AlbumTracks, deleted after 30 days; fresh while `!list.tracks.isEmpty && age < 1 day`; saved only when `!$0.tracks.isEmpty` | loaded again by its `load:` (one load per key; a stale copy shows meanwhile) |
| AlbumVersionExtras (Store `keptMemo`) | `Backend/Albums/AlbumVersions.swift:35` | String → Kept | 200 in memory | memory only; fresh while `kept.settled` | worked out again by the caller and put back |
| AppleAlbumLinks (Store `appleAlbums`) | `Backend/Artwork/AnimatedArtworkService.swift:38` | AlbumLinkKey → String | 200 in memory | saved in Caches/AppleAlbumLinks, deleted after 30 days; never goes stale | loaded again by its `load:` (one load per key; a stale copy shows meanwhile) |
| ApplePlaylists (Store `pages`) | `Backend/Search/ApplePlaylist.swift:30` | String → ApplePlaylist | 12 in memory | saved in Caches/ApplePlaylists, deleted after 30 days; fresh while `age < 1 hour` | loaded again by its `load:` (one load per key; a stale copy shows meanwhile) |
| AppleStoreRows (Store `items`) | `Backend/Search/AppleStoreLookup.swift:29` | String → MediaItem? | 400 in memory | saved in Caches/AppleStoreRows, deleted after 30 days; fresh while `age < 7 days` | loaded again by its `load:` (one load per key; a stale copy shows meanwhile) |
| AppStorage (Store `store`) | `Backend/Support/StorageBreakdown.swift:105` | String → StorageBreakdown | 1 in memory | memory only; fresh while `age < 30 seconds` | loaded again by its `load:` (one load per key; a stale copy shows meanwhile) |
| ArtistPageIDs (Store `ids`) | `Backend/Search/SearchService.swift:846` | String → String | 200 in memory | saved in Caches/ArtistPageIDs, deleted after 30 days; fresh while `ArtistPhotoRules.idIsFresh(id, age: age)` | loaded again by its `load:` (one load per key; a stale copy shows meanwhile) |
| ArtistPages (Store `artistPages`) | `Backend/Search/SearchService.swift:409` | String → ArtistContent | 30 in memory | saved in Caches/ArtistPages, deleted after 30 days; fresh while `content.page != nil && content.partial != true && age < 30 minutes`; saved only when `content.hasData` | loaded again by its `load:` (one load per key; a stale copy shows meanwhile) |
| ArtistPhotos (Store `saved`) | `Backend/Search/ArtistPhotos.swift:11` | String → ArtistPhotoFind | 400 in memory | saved in Caches/ArtistPhotos, deleted after 180 days; fresh while `ArtistPhotoRules.isFresh(find.template, age: age)`; saved only when `ArtistPhotoRules.shouldSave($0.template)` | loaded again by its `load:` (one load per key; a stale copy shows meanwhile) |
| AudioEnvelopes (Shelf `cache`) | `Backend/Playback/AudioEnvelope.swift:38` | String → AudioEnvelope | 512 in memory, least recent dropped first | memory only, until the app quits or it is dropped | worked out again by the caller and put back |
| AudioSpecs (Store `read`) | `Backend/AudioFiles/AudioSpecs.swift:17` | String → AudioSpecs | 200 in memory | memory only; never goes stale | worked out again by the caller and put back |
| BackdropLuminances (Shelf `luminanceByKey`) | `Views/NowPlaying/BackdropEngine.swift:170` | String → Float | 24 in memory, all dropped when full | memory only, until the app quits or it is dropped | worked out again by the caller and put back |
| BackdropMeans (Shelf `meanByKey`) | `Views/NowPlaying/BackdropEngine.swift:178` | String → SIMD4<Float> | 24 in memory, all dropped when full | memory only, until the app quits or it is dropped | worked out again by the caller and put back |
| BackdropPalettes (Shelf `paletteByKey`) | `Views/NowPlaying/BackdropEngine.swift:121` | String → [SIMD4<Float>] | 24 in memory, all dropped when full | memory only, until the app quits or it is dropped | worked out again by the caller and put back |
| BackdropVerticalDeltas (Shelf `verticalDeltaByKey`) | `Views/NowPlaying/BackdropEngine.swift:130` | String → Float | 24 in memory, all dropped when full | memory only, until the app quits or it is dropped | worked out again by the caller and put back |
| BarArt (Shelf `barArt`) | `App/ContentView.swift:50` | String → UIImage | 3 in memory, least recent dropped first | memory only, until the app quits or it is dropped | worked out again by the caller and put back |
| CappedModules (Store `cappedModules`) | `Backend/Modules/ModuleRegistry.swift:400` | String → Bool | 1000 in memory | memory only; never goes stale | worked out again by the caller and put back |
| CoverColors (Store `store`) | `Backend/Library/CoverColors.swift:15` | String → CoverShade | 8000 in memory | saved in Caches/CoverColors, kept until its version changes; never goes stale | loaded again by its `load:` (one load per key; a stale copy shows meanwhile) |
| CoverLastFrames (Shelf `lastFrames`) | `Views/Shared/AnimatedCover.swift:195` | URL → CGImage | 4 in memory, least recent dropped first | memory only, until the app quits or it is dropped | worked out again by the caller and put back |
| EmbeddedLyricLines (Store `embeddedLines`) | `Backend/Lyrics/LyricsService.swift:14` | String → [String]? | 50000 in memory | memory only; never goes stale | worked out again by the caller and put back |
| GeniusMeanings (Store `store`) | `Backend/Lyrics/LyricsService.swift:528` | String → [Referent] | 60 in memory | saved in Caches/GeniusMeanings, deleted after 30 days; fresh while `!referents.isEmpty \|\| age < 30 minutes`; saved only when `!$0.isEmpty` | loaded again by its `load:` (one load per key; a stale copy shows meanwhile) |
| Images (Shelf `shelf`) | `Backend/Artwork/ImageStore.swift:133` | ImageKey → ImagePayload | `.max` in memory, cost up to `costLimit`, least recent dropped first | memory only, until the app quits or it is dropped | worked out again by the caller and put back |
| ImageStore (ImageStore `shared`) | `Backend/Artwork/ImageStore.swift:90` | ImageKey → ImagePayload | cost up to 160 MB in memory | memory; covers kept on disk also saved in Caches/NowPlayingArtwork, oldest deleted past 64 MB | read from disk, else downloaded again through `ArtworkDownload` |
| ImportAppIcons (Store `store`) | `Backend/Import/ImportAppIcons.swift:11` | String → [String: URL] | 1 in memory | memory only; never goes stale | loaded again by its `load:` (one load per key; a stale copy shows meanwhile) |
| LocalArtistSections (Store `store`) | `Views/Artist/LocalArtistSections.swift:86` | String → LocalArtistSections | 40 in memory | memory only; never goes stale | worked out again by the caller and put back |
| Lyrics (Store `sheets`) | `Backend/Lyrics/LyricsService.swift:12` | String → Lyrics? | 300 in memory | saved in Caches/Lyrics, deleted after 30 days; fresh while `sheet != nil \|\| age < 30 minutes`; saved only when `!(sheet?.lines.isEmpty ?? true)` | worked out again by the caller and put back |
| MotionRefusals (Store `refusals`) | `Backend/Artwork/AnimatedArtworkService.swift:213` | String → Bool | 200 in memory | saved in Caches/MotionRefusals, deleted after 7 days; fresh while `age < 7 days` | worked out again by the caller and put back |
| PlayedSources (Store `played`) | `Backend/Playback/PlayedSources.swift:5` | String → PlayedSource | 200 in memory | memory only; never goes stale | worked out again by the caller and put back |
| ResolvedMatches (Store `saved`) | `Backend/Search/PlaybackResolver.swift:30` | String → MediaItem | 400 in memory | saved in Caches/ResolvedMatches, deleted after 1 year; never goes stale | handed to `SavedMatches`, which decides |
| SearchRanking (Store `snapshots`) | `Backend/Search/AppleSearchRanking.swift:62` | String → Snapshot | 30 in memory | memory only; never goes stale | loaded again by its `load:` (one load per key; a stale copy shows meanwhile) |
| SearchResults (Store `searches`) | `Backend/Search/SearchService.swift:105` | String → SearchSnapshot | 20 in memory | memory only; fresh while `SearchRepeat.reuses(finished: snapshot.finished, age: age)` | worked out again by the caller and put back |
| SearchSuggestions (Store `terms`) | `Backend/Search/AppleSearchSuggestions.swift:9` | String → [String] | 20 in memory | memory only; never goes stale | loaded again by its `load:` (one load per key; a stale copy shows meanwhile) |
| SessionOrigins (Store `origins`) | `Backend/History/SessionRecorder.swift:11` | OriginKey → SessionOrigin? | 1 in memory | memory only; never goes stale | worked out again by the caller and put back |
| ShownAlbumTracks (Store `shownAlbumTracks`) | `Backend/Search/SearchService.swift:370` | String → [MediaItem] | 500 in memory | memory only; fresh while `!tracks.isEmpty && age < 1 day` | worked out again by the caller and put back |
| SilenceScans (Store `scans`) | `Backend/AudioFiles/SilenceScans.swift:23` | String → Saved | 20000 in memory | saved in Caches/SilenceScans, kept until its version changes; never goes stale | worked out again by the caller and put back |
| SocialSongs (Store `found`) | `Backend/Create/SocialSongFinder.swift:7` | String → MediaItem | 200 in memory | saved in Caches/SocialSongs, deleted after 30 days; never goes stale | handed to `SocialSongFind.ready`, which decides |
| SoundMatch (Store `verdicts`) | `Backend/Albums/AlbumVersions.swift:125` | String → Bool | 2000 in memory | saved in Caches/SoundMatch, kept until its version changes; never goes stale | loaded again by its `load:` (one load per key; a stale copy shows meanwhile) |
| SoundMatchTries (Store `tries`) | `Backend/Albums/AlbumVersions.swift:133` | String → Int | 2000 in memory | saved in Caches/SoundMatchTries, deleted after 30 days; never goes stale | worked out again by the caller and put back |
| StreamLengths (Shelf `lengths`) | `Backend/Playback/StreamAssetLoader.swift:107` | String → Head | 64 in memory, oldest added dropped first | memory only, until the app quits or it is dropped | worked out again by the caller and put back |
| TrackerLinks (Store `links`) | `Backend/Tracker/TrackerLinks.swift:13` | String → Saved | 20 in memory | saved in Caches/TrackerLinks, kept until its version changes; never goes stale | worked out again by the caller and put back |
| WikipediaDescriptions (Store `saved`) | `Backend/Search/DescriptionLookup.swift:9` | String → WikipediaFind | 200 in memory | saved in Caches/WikipediaDescriptions, deleted after 90 days; fresh while `DescriptionSource.isFresh(found: find.text != nil, age: age)`; saved only when `true` | loaded again by its `load:` (one load per key; a stale copy shows meanwhile) |

## Miss rules (`CacheMisses`)

| Name | File | When a miss is tried again |
|---|---|---|
| `freshMisses()` | `Backend/Artwork/AnimatedArtworkService.swift:313` | waits 15 minutes after a miss |
| `failedClips` | `Backend/Artwork/LyricVideoStore.swift:19` | waits 30 seconds after a miss; forgets every miss when 129 keys are held |
| `artlessClips` | `Backend/Artwork/LyricVideoStore.swift:20` | waits 6 seconds after a miss; forgets every miss when 129 keys are held |
| `motionFails` | `Backend/Artwork/LyricVideoStore.swift:297` | waits 1 minute after a miss; the first miss waits nothing |
| `misses` | `Backend/Artwork/NowPlayingArtwork.swift:84` | waits 30 seconds after a miss, doubling up to 15 minutes |
| `triedAhead` | `Backend/Clean/CleanJobs.swift:11` | never tried again until forgotten (`found`, `forgetAll`) |
| `skipUntilRetry` | `Backend/Downloads/AutoLibraryDownloader.swift:14` | never tried again until forgotten (`found`, `forgetAll`) |
| `unreadable` | `Backend/Library/CoverColors.swift:25` | never tried again until forgotten (`found`, `forgetAll`) |
| `twinMisses` | `Backend/Library/OfflineDownloadManager.swift:249` | never tried again until forgotten (`found`, `forgetAll`) |
| `noSyncedLyricsIDs` | `Backend/Lyrics/LyricLockScreenService.swift:13` | never tried again until forgotten (`found`, `forgetAll`) |
| `cacheTries` | `Backend/Playback/PlaybackCoordinator.swift:89` | never tried again until forgotten (`found`, `forgetAll`); the first 2 misses wait nothing |
| `cacheRefused` | `Backend/Playback/PlaybackCoordinator.swift:90` | never tried again until forgotten (`found`, `forgetAll`) |
| `coverMisses` | `Backend/Search/AlbumFactsStore.swift:67` | waits 30 seconds after a miss, doubling up to 15 minutes |
| `factsMisses` | `Backend/Search/AlbumFactsStore.swift:142` | waits 30 seconds after a miss, doubling up to 15 minutes |
| `bench()` | `Backend/Search/SearchProvider.swift:50` | waits 1 minute after a miss; the first 2 misses wait nothing; the count starts again once a wait is served |
| `misses` | `Backend/Search/SearchProvider.swift:121` | waits 30 seconds after a miss, doubling up to 15 minutes |
