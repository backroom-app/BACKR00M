# AppleMusicReplica — Master Feature Expansion Specification (`FEATURE-SPEC.md`)

**Branch:** `spike/lnpopup-native-morph`  
**Target SDK:** iOS 26.0+ / Swift 6.0 (`-swift-version 6`, strict concurrency)  
**Purpose:** Turnkey, zero-assumption engineering specification for a worker AI (or parallel sub-agents) to implement all 14 owner-approved features cleanly without breaking traced geometry or Swift 6 concurrency.

---

## 0. Hard Invariants & Ground Rules (READ BEFORE TOUCHING CODE)

1. **`project.pbxproj` IS EXPLICIT (NOT FILESYSTEM-SYNCED):**
   - **Rule:** Whenever you prefer editing an existing file vs. creating a new file, **prefer adding to an existing file** or running `xcodegen generate` only if you verify `git diff AppleMusicReplica.xcodeproj/project.pbxproj` does not drop custom build flags. Even safer: place new types inside existing compiled files (detailed per-feature below) OR register any new `.swift` file in all 4 places in `AppleMusicReplica.xcodeproj/project.pbxproj` (`PBXBuildFile`, `PBXFileReference`, `PBXGroup.children`, `PBXSourcesBuildPhase.files`).
2. **Swift 6 Strict Concurrency:**
   - Every UI/Store class is `@MainActor`.
   - `MediaItem` is `Sendable` and `Codable`. **CRITICAL TRAP:** Swift's synthesized `Codable` decoder *throws* when a non-optional key is missing from existing JSON on disk (`Documents/Library Database.json`, `Playlists.json`, `Play History.json`). Any new property on a persisted `Codable` struct **MUST** either be `Optional` (`var foo: Bar? = nil`) or use a custom `init(from decoder: Decoder)` with `decodeIfPresent(...) ?? defaultValue`.
3. **Never Touch Locked Animation / Shader Paths:**
   - Do **NOT** modify `PopupTransition.swift`, `NativeMorphDriver.swift`, `PanacheDirect.swift`, `BackdropEngine.swift`, `BackdropShaders.metal`, or `LNPopupSkipInstaller.swift`.
4. **No `rm` in Shell Scripts:**
   - `/usr/local/bin/rm` is wrapped by `rmguard` and hangs for 180s in non-interactive shells. Never run `rm` in shell commands; in Swift code, `FileManager.default.removeItem(at:)` is fine for cache/archive operations, or move files into `Documents/Archive`.
5. **Compile Verification Command (Run in `tmux`):**
   ```bash
   xcodebuild -project AppleMusicReplica.xcodeproj -scheme AppleMusicReplica \
     -destination 'generic/platform=iOS Simulator' -configuration Debug build \
     CODE_SIGNING_ALLOWED=NO
   ```

---

## 1. Master Feature Decision Matrix (Owner-Locked)

| # | Code | Feature | Owner Verdict & Exact Scope |
|---|---|---|---|
| 1 | A1 | Smart DJ in Radio | **NO** — Skip |
| 2 | A2 | Mood/Era Station Builder | **NO** — Skip |
| 3 | A3 | Internet Radio | **NO** — Skip |
| 4 | **B1** | **1-Tap Offline Downloader** | **YES** — Download ArtistGrid tracks/eras & Search tracks directly into `Documents/` with tags + cover art saved in `Library Database.json` for 100% offline playback. |
| 5 | **B2** | **In-App Tag & Album Editor** | **YES (in popover)** — Non-destructive tag editor + album merger presented as a popover/sheet from song/album menus. |
| 6 | **B3** | **In-App Folder / ZIP Importer + Archive Manager** | **YES** — Import folders and `.zip` archives directly from Settings/Library, plus view & restore archived songs from `Documents/Archive`. |
| 7 | **B4** | **Folder Tree Browser** | **YES (tucked in a popover from Settings)** — Browse `Documents/` directory hierarchy inside a popover/sheet launched from `BackendSettingsView`. |
| 8 | B5 | Wi-Fi HTTP Server | **NO** — Skip |
| 9 | **C1** | **Interactive "Up Next" Queue** | **YES (drag to reorder + swipe to remove ONLY)** — No "Clear Up Next" and no "Save Queue as Playlist". |
| 10 | **C2** | **Fix Dead Now Playing Header Controls** | **YES** — Wire header Star button, wire "Go to Artist" (Local + Online), wire "Remove Download", and **keep "Suggest Less" as a disabled placeholder**. |
| 11 | **C3** | **Rich Local Artist Screen (100% like ArtistGrid)** | **YES** — Upgrade `LibraryArtistsView` drill-down to mirror `ArtistCatalogView` (`HomeExploreView.swift`): search bar, era/album sections with 320pt centered square cover banner, bold white header, and traced song rows. |
| 12 | C4 | Smart Playlists | **NO** — Not a priority |
| 13 | C5 | Multi-Queue | **NO** — Skip |
| 14 | **D1** | **Auto Loudness Normalization** | **YES** — Normalize volume across quiet leaks and loud masters using `AudioEnvelope` RMS energy + `AVMutableAudioMix` / `MTAudioProcessingTap`. |
| 15 | **D2** | **Playback Speed & Pitch Control** | **YES** — Rate (`0.5x–2.0x`) + Pitch mode (`.varispeed` linked pitch for Slowed/Nightcore vs `.spectral` locked pitch) accessible from Now Playing. |
| 16 | **D3** | **Sleep Timer** | **YES** — 15m / 30m / 45m / 60m / "End of Current Song" / "End of Queue" with smooth volume fade-out. |
| 17 | **D4** | **Waveform Scrubber** | **YES (replaces scrub bar & acts just like it)** — When enabled in Mod Settings, replaces `ProgressBarView` inside `PlaybackBarRow` with an interactive waveform scrubber using the exact same width (`326` collapsed / `342` expanded), height (`7` collapsed / `17` expanded), spring, and relative-delta drag gesture. |
| 18 | **D5 + E2** | **Track Audio Specs Inspector + Auto-Saved Local Lyrics + Attach Lyrics + Timing Offset** | **YES** — Auto-save resolved lyrics (`.lrc`/`.ttml`) to disk for offline use, allow users to attach/import `.lrc`/`.ttml` or paste lyrics onto any song, adjust per-track lyric offset (`±2.0s`), and inspect audio specs. (Skip D6 A-B loop & D7 EQ). |
| 20 | **E1** | **Radio Tab → `stats.fm` Tab** | **YES** — Transform the placeholder `RadioView` tab into a full **stats.fm**-style listening analytics dashboard (Overview cards, 24h listening clock, Top Tracks / Artists / Albums / Genres by 4 Weeks / 6 Months / Lifetime, and per-item stats drill-downs). |

---

## 2. Detailed Feature Specifications

---

### FEATURE B1: 1-Tap Offline Downloader (ArtistGrid + Search → Local Library)

#### Goal
Let users download any track or entire era/album from **ArtistGrid** (`HomeExploreView.swift`) or **Search** (`PlaceholderViews.swift`, `OnlineAlbumView.swift`, `OnlinePlaylistView.swift`) into `Documents/Downloads/<SanitizedArtist>/<SanitizedAlbum>/` so it becomes a first-class local track in `Library Database.json` with offline audio and offline artwork.

#### Existing Primitives to Reuse
- `Packages/ArtistGridKit/Sources/ArtistGridKit/TrackDownloader.swift`: `TrackDownloader.download(from:to:session:progress:)`, `TrackDownloader.fileExtension(for:contentType:)`.
- `DatabaseStore.loadEntries()` and `DatabaseStore.persist(entries:)` in `Backend/Local/DatabaseStore.swift`.
- `ArtworkStore.storeSlotArtwork(data:key:disc:)` and `ArtworkStore.storeFileArtwork(data:for:)` in `Backend/Local/ArtworkStore.swift`.
- `PlaybackResolver.shared.resolveFullLength(_:)` and `ModuleRegistry.shared.resolvePlaybackURL(for:)` in `Backend/Playback/PlaybackResolver.swift`.

#### Architecture & Implementation (Add to `Backend/Local/LibraryScanner.swift` or `DatabaseStore.swift`)
Create `@MainActor final class OfflineDownloadManager: ObservableObject` inside `Backend/Local/DatabaseStore.swift`:

1. **State:**
   ```swift
   @MainActor
   final class OfflineDownloadManager: ObservableObject {
       static let shared = OfflineDownloadManager()
       /// Active downloads: MediaItem.id -> progress (0.0 ... 1.0)
       @Published private(set) var activeDownloads: [String: Double] = [:]
       /// Downloaded file paths keyed by original catalog/tracker MediaItem.id (persisted in Documents/Downloaded Map.json)
       @Published private(set) var downloadedFileByTrackID: [String: String] = [:]
   }
   ```
2. **Download Pipeline (`download(_ item: MediaItem, trackNumber: Int? = nil, discNumber: Int? = nil, genre: String? = nil, year: Int? = nil)`):**
   - **Step 1 (Resolve Stream URL):**
     - If `item.source` is `.localFile`, return immediately (already local).
     - If `item.source` is `.catalogTrack(let provider, _, let streamURL)` where `provider == "artistgrid"` or `provider == SearchProviderID.audius.rawValue`, use `streamURL` directly.
     - Otherwise, resolve the full-length stream URL via `MusicBackend.shared.player.streamResolver?(item)`.
   - **Step 2 (Destination Path):**
     - Folder: `DatabaseStore.folder.appendingPathComponent("Downloads", isDirectory: true).appendingPathComponent(sanitize(item.artistName.isEmpty ? "Unknown Artist" : item.artistName), isDirectory: true).appendingPathComponent(sanitize(item.albumTitle ?? "Singles"), isDirectory: true)`
     - Filename: `"\(trackNumber.map { String(format: "%02d - ", $0) } ?? "")\(sanitize(item.title)).\(ext)"` (where `ext` comes from `TrackDownloader.fileExtension(for: resolvedURL)`).
   - **Step 3 (Fetch Audio Bytes):**
     - Use `TrackDownloader.download(from: resolvedURL, to: destURL) { progress in Task { @MainActor in self.activeDownloads[item.id] = progress } }`.
     - Note: If the resolved URL is a YouTube `googlevideo` URL requiring `Range` headers, fetch via `URLSession` with `Range: bytes=0-` (same header `StreamAssetLoader` uses) and write atomically to `destURL`.
   - **Step 4 (Fetch & Persist Cover Art Locally):**
     - Because downloaded streams (from YouTube/pillows/R2) often lack embedded ID3 cover art, fetch `item.artworkURL` bytes via `URLSession.shared.data(from:)` and store them in `ArtworkStore`:
       - If `let album = item.albumTitle`, call `ArtworkStore.storeSlotArtwork(data: artData, key: album.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(), disc: discNumber ?? item.discNumber ?? 1)`.
       - Else call `ArtworkStore.storeFileArtwork(data: artData, for: destURL.path)`.
   - **Step 5 (Register in `DatabaseStore` without losing metadata):**
     - Construct the local `MediaItem`:
       ```swift
       let localItem = MediaItem(
           id: "local.\(destURL.path)",
           title: item.title,
           artistName: item.artistName,
           albumTitle: item.albumTitle,
           albumArtistName: item.albumArtistName ?? item.artistName,
           duration: item.duration,
           artworkURL: localArtURL ?? item.artworkURL,
           source: .localFile(fileURL: destURL),
           discNumber: discNumber ?? item.discNumber,
           trackNumber: trackNumber ?? item.trackNumber,
           genre: genre ?? item.genre,
           year: year ?? item.year,
           dateAdded: Date(),
           isExplicit: item.isExplicit
       )
       ```
     - Insert `DatabaseStore.StoredEntry(modified: modificationDate(of: destURL), item: localItem, version: DatabaseStore.databaseVersion)` into `DatabaseStore` and call `DatabaseStore.persist(entries:)`.
     - **CRITICAL:** In `LibraryScanner.planScan`, files inside `Documents/Downloads/` that already have a `StoredEntry` with matching `modified` timestamp and `version == DatabaseStore.databaseVersion` are **skipped** by the scanner, which means the rich catalog metadata (`title`, `artistName`, `albumTitle`, `artworkURL`, `trackNumber`, `year`) is preserved forever even if the raw audio stream had no ID3 tags!
     - Also save a custom tag override entry (from Feature B2's `TagOverrideStore`) keyed by `localItem.id` so even a forced "Regenerate Database" restores the downloaded metadata.
     - Refresh `MediaLibrary.shared.refresh()`.
3. **Remove Download (`removeDownload(for item: MediaItem)`):**
   - Moves the file at `destURL` to `LibraryScanner.archiveFile(at: destURL)`, removes the entry from `DatabaseStore`, and refreshes `MediaLibrary.shared`.
4. **UI Entry Points:**
   - **`HomeExploreView.swift` (`ArtistCatalogView`):**
     - On each `trackRow(_ row: CatalogRow)`, add a contextMenu and a trailing download indicator/button: `"Download Track"` (`arrow.down.circle`) and on each `eraSection` header a `"Download Era"` button next to the era title that queues all playable rows in that era into `OfflineDownloadManager.shared`.
   - **`SearchView` (`PlaceholderViews.swift`), `OnlineAlbumView.swift`, `OnlinePlaylistView.swift`:**
     - In `NativeDotsMenu` and `OnlineAlbumView` / `OnlinePlaylistView` `menuActions`, add `"Download"` (`arrow.down.circle`) alongside `"Add to Library"`.

---

### FEATURE B2: In-App Non-Destructive Tag & Album Editor (Popover)

#### Goal
Allow users to edit a song's or album's metadata (`title`, `artistName`, `albumTitle`, `albumArtistName`, `genre`, `year`, `trackNumber`, `discNumber`, plus custom cover art from Photos/Files) inside a **popover/sheet**, and merge split albums in one tap.

#### Architecture & Implementation
1. **Persistence (`TagOverrideStore` in `Backend/Local/DatabaseStore.swift`):**
   - File: `Documents/Tag Overrides.json`
   - Model:
     ```swift
     struct TagOverride: Codable, Equatable, Sendable {
         var title: String?
         var artistName: String?
         var albumTitle: String?
         var albumArtistName: String?
         var genre: String?
         var year: Int?
         var trackNumber: Int?
         var discNumber: Int?
         var customArtworkURL: URL?
     }
     ```
   - Keyed by `MediaItem.id` (e.g., `"local./var/mobile/.../track.mp3"`).
   - Provide `TagOverrideStore.apply(to item: MediaItem) -> MediaItem`.
   - Call `TagOverrideStore.apply(to:)` inside `DatabaseStore.loadEntries()` AND at the end of `LibraryScanner.track(for:fallbackTitle:)` so overrides survive both incremental scans and full "Regenerate Database" rebuilds.
   - When an override is saved (`TagOverrideStore.setOverride(_:for:)`), immediately update the in-memory & persisted `DatabaseStore` entry and call `await MediaLibrary.shared.refresh()`.
2. **Batch Album Edit & Album Merger (`TagOverrideStore.overrideAlbum(album:newTitle:newAlbumArtist:newGenre:newYear:)`):**
   - Applies album-level fields (`albumTitle`, `albumArtistName`, `genre`, `year`) across all `album.tracks`.
   - **"Merge into Another Album…":** Picker listing all existing `MediaLibrary.shared.albums`; selecting target album `B` sets `albumTitle = B.title` and `albumArtistName = B.artistName` on all tracks of album `A` (and optionally increments `discNumber` or preserves `trackNumber`), collapsing split leaks/compilations into one album tile immediately.
3. **UI Presentation (`.popover` on iPad / compact sheet/popover on iPhone):**
   - Create `TagEditorPopoverView: View` in `Views/MusicViews.swift`.
   - Use `.popover(item: $editingTarget, attachmentAnchor: .rect(.bounds), arrowEdge: .top)` with `.presentationCompactAdaptation(.popover)` (or `.sheet` with `.presentationDetents([.medium, .large])` if full keyboard form is needed — note: on iOS 26, `.presentationDetents([.medium, .large])` inside `.popover` with `.presentationCompactAdaptation(.sheet)` or `.popover` gives a compact card that doesn't get crushed by the software keyboard).
   - **Where it opens from:**
     - `AlbumDetailView` (`rowActions(for:)`): `"Edit Tags…"` (`tag` icon) → opens `TagEditorPopoverView(mode: .track(mediaItem))`.
     - `LocalAlbumView` (`menuActions` in header 3-dot menu): `"Edit Album Tags / Merge…"` (`square.and.pencil` icon) → opens `TagEditorPopoverView(mode: .album(album))`.
     - `LibraryView` (`albumMenu(_:)` context menu): `"Edit Album Tags…"`.

---

### FEATURE B3 & B4: In-App Folder / ZIP Importer, Archive Manager, and Folder Tree Browser (Tucked in Settings Popover)

#### Goal
- **B3:** Import whole folders or `.zip` album archives directly into `Documents/`, and inspect/restore/permanently delete files in `Documents/Archive`.
- **B4:** Browse the local library by raw folder hierarchy (`Documents/...`), **tucked inside a popover that opens from Settings (`BackendSettingsView`)**.

#### Architecture & Implementation
1. **Pure-Swift ZIP Extractor (`ZipExtractor` in `Backend/Local/LibraryScanner.swift`):**
   - Uses `import Compression` (`compression_decode_buffer` with `COMPRESSION_ZLIB` — **verified compiling and passing Swift 6 typecheck** in our probe).
   - Supports Store (method `0`) and Deflate (method `8`), skips `__MACOSX` and hidden `.` files, sanitizes path components against `..`, preserves subfolder hierarchy inside `Documents/<ZipStem>/`, and extracts all files matching `LibraryScanner.supportedExtensions` plus `.lrc` / `.ttml` sidecars and `cover.jpg` / `folder.jpg` / `cover.png`.
   - If a folder inside the ZIP contains a single `cover.jpg`/`png` and tracks lack embedded art, `ArtworkStore.storeSlotArtwork` seeds that image as the album cover.
2. **Recursive Folder Importer (`LibraryScanner.importFolderOrZip(from url: URL)`):**
   - Starts security-scoped access (`url.startAccessingSecurityScopedResource()`).
   - If `url.pathExtension.lowercased() == "zip"`, runs `ZipExtractor.extract(from: url, to: DatabaseStore.folder.appendingPathComponent(url.deletingPathExtension().lastPathComponent))`.
   - If `url.hasDirectoryPath`, copies the directory tree (filtering to audio + `.lrc`/`.ttml` + cover images) into `DatabaseStore.folder.appendingPathComponent(url.lastPathComponent)`.
   - If single audio file, calls existing `LibraryScanner.importFile(from: url)`.
   - Triggers `await MediaLibrary.shared.refresh(forceScan: true)`.
3. **Folder Tree Browser (`FolderBrowserPopoverView` in `Views/MusicViews.swift`):**
   - **Requirement #7:** *"yes but tucked in a popover that opens from settings"*.
   - In `BackendSettingsView` (`Views/MusicViews.swift`), inside `databaseSection` (or a new `"Files & Folders"` block right above `databaseSection`), add:
     - **Button `"Browse Music Folders"` (`folder`)** → sets `@State private var showFolderBrowser = false` and attaches `.popover(isPresented: $showFolderBrowser) { FolderBrowserPopoverView() }` (with `.frame(minWidth: 340, minHeight: 480)` and `.presentationCompactAdaptation(.popover)` so iPhone renders it as a native popover, with a `NavigationStack` inside so users can drill down into subdirectories!).
     - Inside `FolderBrowserPopoverView`:
       - Lists subdirectories and audio files starting at `DatabaseStore.folder` (excluding `Archive` and `Artwork` cache folders, or showing `Archive` as a separate section).
       - Tapping a folder pushes that subfolder; tapping `"Play Folder"` plays all audio files in that folder in filename/track order; tapping an individual audio file plays it with its folder as the queue.
     - **Button `"Import Folder or .zip Archive…"` (`square.and.arrow.down.on.square`)** → opens `.fileImporter(isPresented: $showFileImporter, allowedContentTypes: [.folder, .zip, .audio], allowsMultipleSelection: true)`.
     - **Button `"Archived Songs (\(archivedFiles.count))"` (`archivebox`)** → opens a popover/sheet listing files in `LibraryScanner.archiveFolder` (`Documents/Archive`) with **"Restore to Library"** (moves file back to `Documents/` and rescans) and **"Delete Permanently"**.

---

### FEATURE C1: Interactive "Up Next" Queue (Drag-to-Reorder + Swipe-to-Remove Only)

#### Goal
Make `Continue Playing` in `QueueListView.swift` support **drag-to-reorder** and **swipe-to-remove**, with **NO** "Clear Up Next" button and **NO** "Save Queue as Playlist" button (per owner item #9).

#### Exact Code Changes
1. **`PlaybackCoordinator.swift` (`Backend/Playback/PlaybackCoordinator.swift`):**
   Add two queue mutation methods:
   ```swift
   /// Reorder the upcoming portion of the queue (indices > queuePosition).
   /// `fromOffsets` and `toOffset` are relative to `upNext` (0 == queuePosition + 1).
   func moveUpNext(fromOffsets: IndexSet, toOffset: Int) {
       let nextStart = queuePosition + 1
       guard queue.indices.contains(nextStart) else { return }
       var upcoming = Array(queue[nextStart...])
       upcoming.move(fromOffsets: fromOffsets, toOffset: toOffset)
       queue.replaceSubrange(nextStart..<queue.count, with: upcoming)
       cancelOverlap() // Next track may have changed
       shuffleNext = nil
       ensureShuffleNext()
       persistSession()
   }

   /// Remove a single item from `upNext` (relative index 0 == queuePosition + 1).
   func removeFromUpNext(at upNextOffset: Int) {
       let idx = queuePosition + 1 + upNextOffset
       guard queue.indices.contains(idx) else { return }
       queue.remove(at: idx)
       cancelOverlap()
       shuffleNext = nil
       ensureShuffleNext()
       persistSession()
   }
   ```
2. **`QueueListView.swift` (`Views/QueueListView.swift`):**
   - Currently `continuePlayingList` (line 367) uses `ScrollView { LazyVStack { ForEach(...) } }`.
   - Replace the `ScrollView` inside `continuePlayingList` with a plain `List` styled identically to `AlbumDetailView` (`.listStyle(.plain)`, `.scrollContentBackground(.hidden)`, `.environment(\.editMode, .constant(.active))` OR custom drag/swipe so the drag handle works without tapping an Edit button):
   - **Important UI detail:** When `.environment(\.editMode, .constant(.active))` is set on a SwiftUI `List` with `.onMove`, iOS draws its own system reorder control on the trailing edge and indents the row! To keep the **exact traced geometry** (`art 48x48 at x32, text at x93, drag handle 22x11.33 at trailing 35pt, row pitch 56pt`), you have two clean options:
     - **Option A (Zero-layout-shift SwiftUI `List`):** Use `List` with `.onDelete` (for native swipe-to-remove) and `.onMove`, hiding `UpNextRow`'s manual `line.3.horizontal` image when the system move handle is active, OR
     - **Option B (Exact Traced Pixel Preservation — Recommended):** Keep `UpNextRow`'s exact layout (`x32` art, `35pt` trailing `line.3.horizontal`) and attach:
       1. A horizontal swipe-to-delete gesture modifier (reuse `AlbumDetailView`'s `.swipeToDelete(systemImage: "trash")` pattern!) calling `player.removeFromUpNext(at: index)`, and
       2. `.onDrag` / `.onDrop(of: [.text], delegate: UpNextDropDelegate(...))` (or a vertical `DragGesture` on the `line.3.horizontal` handle that swaps rows every `56pt` of vertical travel with `.sensoryFeedback(.selection, trigger:)` and calls `player.moveUpNext(fromOffsets:toOffset:)`).
       - **Why Option B (vertical drag gesture on the handle + swipe-to-delete on the row) is superior:** It preserves 100% of the traced `QueueListView` pixel geometry (`x32` art, `56pt` row height, `ListFadeMask`, `scrollCollapseDetector`) without `UITableView` edit-mode indentation!

---

### FEATURE C2: Fix Dead Now Playing Header Controls (`QueueHeaderOverlay`)

#### Goal
In `QueueListView.swift` (`QueueHeaderOverlay`, lines 141–198):
1. **Header Star Button (line 141):**
   - Currently: `Button(action: {}) { Image(systemName: "star") ... }`
   - Fix:
     ```swift
     let isFav = currentTrack.map { favorites.isFavorite(songID: $0.id) } ?? false
     Button {
         if let track = currentTrack {
             favorites.toggle(songID: track.id)
         }
     } label: {
         Image(systemName: isFav ? "star.fill" : "star")
             .font(.system(size: 19))
             .foregroundStyle(isFav ? Palette.pillIcon : .white)
             .offset(y: -0.75)
             .frame(width: 32, height: 32)
             .background(Circle().fill(.white.opacity(0.15)))
     }
     .buttonStyle(.plain)
     .disabled(currentTrack == nil)
     ```
2. **"Go to Artist" (line 175):**
   - Currently `.disabled(true)`.
   - Fix: Enable when `currentTrack?.artistName.isEmpty == false`.
   - Resolution logic:
     - First check if the local library (`MediaLibrary.shared.albums`) has tracks by `currentTrack.artistName`. If so, present the new **Local Artist View** (Feature C3, `LocalArtistDetailView(artistName: track.artistName)`) in a `.sheet(item: $artistSheet)`.
     - Otherwise, resolve/construct an `OnlineArtist(provider: .itunes, artistID: resolvedArtistID, name: track.artistName, artworkURL: track.artworkURL, subtitle: "Artist")` and present `OnlineArtistView` in a sheet.
3. **"Suggest Less" (line 181):**
   - **Owner instruction (#10):** *"idk about suggest less keep that a placeholder"*.
   - Keep `Button { } label: { Label("Suggest Less", systemImage: "hand.thumbsdown") }.disabled(true)` untouched!
4. **"Remove Download" (line 186):**
   - Enable when `currentTrack` is a local/downloaded file (`canDeleteCurrent == true` or `OfflineDownloadManager.shared.isDownloaded(track)`).
   - Tapping it archives/removes the downloaded file via `OfflineDownloadManager.shared.removeDownload(for: track)` (or `deleteCurrentFromLibrary()`).

---

### FEATURE C3: Rich Local Artist Screen (100% Like ArtistGrid)

#### Goal
**Owner instruction (#11):** *"yes 100% like artistgrid basically"*.  
Right now, `LibraryArtistsView` (`Views/LibraryListsView.swift:166`) pushes `LibrarySongsView(artistFilter: row.name)`. Replace that destination with `LocalArtistCatalogView(artistName: row.name)` modeled **1:1 on `ArtistCatalogView` in `Views/HomeExploreView.swift` (lines 177–570)**.

#### Exact Layout & Behavior (`LocalArtistCatalogView` in `Views/LibraryListsView.swift`)
1. **Navigation & Search Bar:**
   - `.navigationTitle(artistName)`
   - `.navigationBarTitleDisplayMode(.large)`
   - `.searchable(text: $filter, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search \(artistName)")`
   - `.background(Color.black)`
2. **Sections (Albums / Eras as Sections, just like ArtistGrid):**
   - Group all local tracks where `track.artistName == artistName || track.albumArtistName == artistName` by their album (`LocalAlbum` order, sorted by `year` ascending or album title, with `"Singles / Unsorted"` last).
   - Filter tracks by `filter` (case/diacritic-insensitive substring match on `track.title` or `album.title`).
   - Inside `ScrollView(showsIndicators: false) { LazyVStack(alignment: .leading, spacing: 0) { ... } }`:
     - For each album/era section:
       - **320×320 Centered Square Artwork Banner** (exact `ArtistCatalogView.eraSection` geometry from `HomeExploreView.swift:387-397`):
         ```swift
         if let cover = section.artworkURL {
             ArtworkView(url: cover, size: 320)
                 .frame(width: 320, height: 320)
                 .clipShape(RoundedRectangle(cornerRadius: 10))
                 .artworkOutline(size: 320, cornerRadius: 10)
                 .shadow(color: .black.opacity(0.5), radius: 20, y: 8)
                 .frame(maxWidth: .infinity)
                 .padding(.top, 26)
         }
         ```
       - **Section Header (22pt bold white, horizontal 20, top 26):**
         - `Text(section.title).font(.system(size: 22, weight: .bold)).foregroundStyle(.white).padding(.horizontal, 20).padding(.top, 26)`
       - **Subtitle / Metadata Description (11pt semibold `Palette.secondaryText`, centered, top 4):**
         - Shows `[section.genre, section.year.map(String.init), "\(section.tracks.count) \(section.tracks.count == 1 ? "song" : "songs")"].compactMap { $0 }.joined(separator: " · ")`.
       - **Track Rows (Exact `ArtistCatalogView.trackRow` / `AlbumDetailView` geometry from `HomeExploreView.swift:432-463`):**
         - `HStack(spacing: 13)`:
           - Track number: `Text("\(index + 1)").font(.system(size: 16)).foregroundStyle(Palette.trackNumber).frame(minWidth: 14, alignment: .center)`
           - Title: `Text(track.title).font(.system(size: 17)).foregroundStyle(.white).lineLimit(1).frame(maxWidth: .infinity, alignment: .leading)`
           - Trailing metadata: `Text(durationString(track.duration)).font(.system(size: 12)).foregroundStyle(.secondary).lineLimit(1)` + 3-dot `Menu` (Favorite, Add to Playlist, Edit Tags, Share).
         - Padding: `.padding(.top, 15.21).padding(.bottom, 15.43667).padding(.leading, 24).padding(.trailing, 26.67)`
         - Divider: `Rectangle().fill(Palette.separator).frame(height: 1).padding(.leading, 51).padding(.trailing, 20)`
         - Tap action: plays the tapped track and queues all tracks in that album/era section (or all artist tracks).

---

### FEATURE D1: Auto Loudness Normalization (Sound Check / ReplayGain via `AudioEnvelope`)

#### Goal
Prevent ear-blasting volume jumps when shuffling between quiet unmastered leaks/demos and heavily compressed commercial masters.

#### Verified Technical Mechanism
- `AVMutableAudioMixInputParameters.setVolume(_:at:)` only supports `0.0 ... 1.0` (attenuation).
- For tracks needing a slight boost (`> 1.0`) or attenuation (`< 1.0`), `MTAudioProcessingTap` attached to `AVMutableAudioMixInputParameters.audioTapProcessor` processes float32 PCM samples directly on `AVPlayerItem` with a soft-clipping `tanh` limiter above `0.95` (**verified compiling in Swift 6**).
- Even simpler and safer for both local and non-HLS streams:
  1. **Add Toggle in `ModSettings.swift`:**
     - `@Published var loudnessNormalization: Bool` (key `"AMRModLoudnessNormalization"`, default `false`).
     - Add toggle in `BackendSettingsView` → `Mod settings`: `"Loudness normalization"` with description `"Balances volume between quiet demos and loud masters"`.
  2. **Compute Per-Track Gain from `AudioEnvelope` (`Backend/Playback/AudioEnvelope.swift`):**
     - `decode(url:)` currently normalizes `lArr, mArr, hArr` by their peak (`norm`).
     - Store `let rawRMS: Float` (the 75th-percentile active-frame broadband RMS before `norm()`) on `AudioEnvelope`.
     - Target reference RMS: `targetRMS: Float = 0.16` (approx -16 dBFS).
     - Linear gain scalar: `let gain = min(max(targetRMS / max(rawRMS, 0.02), 0.35), 2.0)`.
  3. **Apply to `AVPlayerItem` in `PlaybackCoordinator.swift`:**
     - When `ModSettings.shared.loudnessNormalization` is `true` and `url.isFileURL`:
       - Compute/fetch cached `AudioEnvelope.load(url: url)`.
       - Build `AVAudioMix` via `makeGainAudioMix(for: item.asset, gain: env.recommendedGain)` (using `setVolume` when `gain <= 1.0` and `MTAudioProcessingTap` with `tanh` soft-clipping when `gain > 1.0`, as verified in Section 0's probe) and assign `item.audioMix = mix`.

---

### FEATURE D2: Playback Speed & Pitch Control (`0.5x – 2.0x` + Linked vs Locked Pitch)

#### Goal
Let listeners play tracks at custom speeds (`0.5x` to `2.0x` in `0.05x` steps, plus one-tap presets: `0.85x Slowed`, `1.0x Normal`, `1.20x Sped Up / Nightcore`) and toggle whether **Pitch follows speed** (`.varispeed` — authentic analog tape slowed/nightcore) or **Pitch stays locked** (`.spectral`).

#### Exact Code Changes (`PlaybackCoordinator.swift` + `NowPlayingView.swift` / `QueueListView.swift`)
1. **`PlaybackCoordinator.swift`:**
   - Add published properties:
     ```swift
     /// Playback rate (0.5 ... 2.0). Default 1.0.
     @Published private(set) var playbackRate: Float = 1.0
     /// True = .varispeed (pitch shifts naturally with speed: slowed/nightcore).
     /// False = .spectral (speed changes while original pitch is preserved).
     @Published private(set) var pitchFollowsSpeed: Bool = true
     ```
   - Add methods:
     ```swift
     func setPlaybackRate(_ rate: Float) {
         let clamped = min(max(rate, 0.5), 2.0)
         playbackRate = clamped
         applyRateAndPitch(to: currentPlayerItem, player: avPlayer)
     }

     func setPitchFollowsSpeed(_ follows: Bool) {
         pitchFollowsSpeed = follows
         applyRateAndPitch(to: currentPlayerItem, player: avPlayer)
     }

     private func applyRateAndPitch(to item: AVPlayerItem?, player: AVPlayer?) {
         let algo: AVAudioTimePitchAlgorithm = pitchFollowsSpeed ? .varispeed : .spectral
         item?.audioTimePitchAlgorithm = algo
         if isPlaying {
             player?.rate = playbackRate
         }
         updateNowPlayingInfo(rate: isPlaying ? playbackRate : 0)
     }
     ```
   - **CRITICAL:** In `PlaybackCoordinator.startEngine`, `togglePlayPause`, and `completeOverlap`, replace `player.play()` (which always resets rate to `1.0`!) with:
     ```swift
     item.audioTimePitchAlgorithm = pitchFollowsSpeed ? .varispeed : .spectral
     player.playImmediately(atRate: playbackRate)
     ```
     And in `updateNowPlayingInfo(rate:)`, pass `isPlaying ? playbackRate : 0` so the iOS Lock Screen scrubber advances at the exact scaled speed!
2. **UI Surface:**
   - In `NowPlayingView`'s 3-dot `Menu` (line 454) AND `QueueHeaderOverlay`'s 3-dot `Menu` (line 154), add `"Playback Speed & Pitch…"` (`gauge.with.dots.needle.67percent` or `speedometer`), which opens a compact popover/sheet (`SpeedPitchPopoverView`) with:
     - Preset pills: `0.75×`, `0.85× Slowed`, `1.0×`, `1.15×`, `1.25× Nightcore`, `1.5×`
     - Fine slider: `0.50× ... 2.00×` (step `0.05`) + `"Reset to 1.0×"`
     - Toggle: `"Shift Pitch with Speed (Tape / Slowed Mode)"` (`pitchFollowsSpeed`).

---

### FEATURE D3: Sleep Timer (Duration + End of Song + Smooth Fade-Out)

#### Goal
Allow users to set a sleep timer (`15 min`, `30 min`, `45 min`, `1 hour`, `"End of Current Song"`, `"Off"`) that smoothly fades out audio over the final 5 seconds before pausing and restoring the user's volume setting.

#### Exact Code Changes (`PlaybackCoordinator.swift` + Now Playing 3-Dot Menus)
1. **`PlaybackCoordinator.swift`:**
   - Add state:
     ```swift
     enum SleepTimerMode: Equatable {
         case off
         case untilDate(Date)
         case endOfCurrentTrack
     }
     @Published private(set) var sleepTimerMode: SleepTimerMode = .off
     @Published private(set) var sleepTimerRemainingSeconds: TimeInterval? = nil
     ```
   - Add `func setSleepTimer(minutes: Int?)` and `func setSleepTimerEndOfTrack()`:
     - In `tick()` (which already runs every `0.2s`):
       - If `.untilDate(let target)`:
         - `let rem = target.timeIntervalSinceNow`
         - `sleepTimerRemainingSeconds = max(0, rem)`
         - When `rem <= 5.0 && rem > 0`: attenuate `avPlayer?.volume = Float(rem / 5.0) * (SystemVolume.isAvailable ? 1.0 : volume)` (smooth 5s fade-out without altering the system hardware volume slider!).
         - When `rem <= 0`: call `pause()`, restore `avPlayer?.volume = SystemVolume.isAvailable ? 1.0 : volume`, and reset `sleepTimerMode = .off; sleepTimerRemainingSeconds = nil`.
       - If `.endOfCurrentTrack`:
         - In `trackDidFinish(item:)`, before calling `advance()`, check `if sleepTimerMode == .endOfCurrentTrack`: reset `sleepTimerMode = .off`, call `pause()`, and `return` without advancing!
         - Also cancel crossfade overlap when `sleepTimerMode == .endOfCurrentTrack` so the next track doesn't start 5s early.
2. **UI Surface:**
   - In `NowPlayingView` 3-dot `Menu` and `QueueHeaderOverlay` 3-dot `Menu`, add a `Menu("Sleep Timer" + (sleepTimerActive ? " • Active" : ""), systemImage: "moon.zzz")` submenu with options:
     - `15 Minutes`, `30 Minutes`, `45 Minutes`, `1 Hour`, `End of Current Song`, and (when active) `Turn Off Timer`.

---

### FEATURE D4: Waveform Scrubber (Replaces Scrub Bar & Acts Identically)

#### Goal
**Owner instruction (#17):** *"it should replace the scrub bar and act just like it"*.  
When enabled in `ModSettings` (`@Published var waveformScrubber: Bool`, key `"AMRModWaveformScrubber"`), `PlaybackBarRow` in `Views/NowPlayingView.swift` swaps out `ProgressBarView` for `WaveformScrubBarView`, keeping **100% identical external geometry, hit target, finger-relative delta scrubbing, and expand/collapse spring**.

#### Exact Geometry & Behavior (`WaveformScrubBarView` in `Views/NowPlayingView.swift`)
1. **Identical Slot & Springs:**
   - Collapsed width: `326pt`, collapsed visual height: `12pt` (or bars scaled inside `7pt..17pt` slot).
   - Expanded width: `342pt`, expanded height: `22pt` (slot frame height stays fixed so **nothing above or below ever shifts by a single pixel** — preserving `FIX(bar-push)`!).
   - Spring: `Animation.spring(response: 0.45, dampingFraction: 0.8)` on `expanded`.
2. **Data Source (`AudioEnvelope`):**
   - Pass `audioFileURL: URL?` into `PlaybackBarRow`.
   - Use `.task(id: audioFileURL)` inside `PlaybackBarRow` to load `await AudioEnvelope.load(url: url)` and downsample `low + mid + high` into `barCount = 68` normalized amplitude bars (`[Float]` in `0.18 ... 1.0`).
   - Fallback when playing an online stream with no local file URL: generate a deterministic 68-bar pseudo-waveform seeded from `songID.hashValue` so the waveform scrubber still looks great on streams and never leaves a blank slot.
3. **Rendering & Split Fill (Played vs Unplayed):**
   - Draw 68 vertical `Capsule()` bars (`width: 3.0pt`, spacing `(w - 68 * 3.0) / 67.0`, height `max(3.5, h * CGFloat(amp))`).
   - **Base layer (unplayed):** `.white.opacity(0.25)`
   - **Foreground layer (played):** Exact same 68 bars in `expanded ? .white : .white.opacity(0.65)`, masked by a leading `Rectangle().frame(width: min(max(w * progress, 0), w))` so partial bar fills slice cleanly along the playhead!
4. **Identical Gesture (Copy verbatim from `ProgressBarView` lines 1072–1118):**
   - Invisible `44pt` tall catcher overlay (`width: expandedWidth + 16, height: 44`).
   - Captures `dragStartProgress` and `dragStartX` on touch-down; moves `progress` by `(value.location.x - dragStartX) / (expandedWidth + 16)` (finger-relative delta, never teleporting on tap); calls `commit(progress)` on `.onEnded`.

---

### FEATURE D5 + E2: Auto-Saved Local Lyrics, Attach Lyrics to Any Song, Timing Offset, and Audio Specs Inspector

#### Goal
**Owner instruction (#18 & #21):** *"YES i want local lyrics auto saved too and for people to attach lyrics to a song"* + *"YES [21: Offline Lyrics Caching + Sidecar .lrc/.ttml Export]"*.

#### Exact Architecture & Implementation
1. **Auto-Save Resolved Lyrics to Disk (`LyricsService.swift`):**
   - Directory: `Documents/Lyrics/` (`DatabaseStore.folder.appendingPathComponent("Lyrics", isDirectory: true)`), plus for `.localFile(let audioURL)` tracks, optionally write a sidecar `<AudioFileName>.lrc` (or `.ttml` if word-synced) right next to the audio file (or inside `Documents/Lyrics/<safeTrackID>.lyrics.json` + `.lrc`).
   - **Rule:** Every time `LyricsService.resolve(_ track: MediaItem)` succeeds from an online provider (`Unison`, `QQ Music`, `LRCLIB`), **automatically persist** the `Lyrics` struct to `Documents/Lyrics/<sha256(track.id)>.json` AND (if `track.source` is `.localFile(let url)` and no `.lrc` sidecar exists yet) write a standard `.lrc` sidecar next to the audio file!
   - In `LyricsService.resolve(_:)`:
     1. Check per-track user-attached/pinned override (`lyricOverride(for: track)`).
     2. Check local `.ttml` or `.lrc` sidecar next to the audio file (`url.deletingPathExtension().appendingPathExtension("ttml")` then `.lrc`).
     3. Check auto-saved disk cache in `Documents/Lyrics/<sha256(track.id)>.json`.
     4. Query online chain (`Unison` → `QQ` → `LRCLIB`), and on hit, auto-save to disk!
   - Result: Once a song's lyrics are fetched *once* (or prefetched), they work **100% offline forever**, including for Lock Screen Lyrics (`LyricLockScreenService`).
2. **Attach Lyrics to a Song (`AttachLyricsSheet` in `Views/QueueListView.swift`):**
   - In `LyricsPane` (`Views/QueueListView.swift:835`), add a button in the `Lyrics` subhead row (`paperclip` or `plus.bubble` icon next to `refreshButton` and `starButton`), AND in the empty `"No lyrics for this song."` placeholder add a prominent pill button `"Attach Lyrics…"`.
   - Tapping `"Attach Lyrics…"` opens `AttachLyricsSheet(track: track)` offering three ways to attach lyrics:
     1. **Import `.lrc` or `.ttml` or `.txt` file** from the Files app (`.fileImporter(allowedContentTypes: [.plainText, .xml, UTType(filenameExtension: "lrc") ?? .plainText, UTType(filenameExtension: "ttml") ?? .xml])`). Parses via `TTMLParser.parse` (if `<tt`) or `LyricsService.parseLRC`, saves via `LyricsService.setLyricOverride(parsed, for: track)` AND writes the sidecar file next to the local audio file.
     2. **Paste LRC / TTML / Plain Lyrics text** from clipboard or a multi-line `TextEditor`, parses immediately, and pins to the song.
     3. **Search Lyrics Manually** (custom Title + Artist query fields against `LRCLIB` / `QQ Music`, useful when a leak's filename/title is an alias or working title like `"Cancun (SEGA)"` and the user wants to search `"Playboi Carti Cancun"` and attach the chosen sheet).
3. **Per-Track Lyrics Timing Offset (`±5.0s` in `0.1s` steps):**
   - Stored in `UserDefaults` (or `Documents/Lyrics/Offsets.json`) keyed by `track.id`: `LyricsService.timingOffset(for: track) -> TimeInterval`.
   - In `LyricsPane` (`activeIndex` and `lineBody`) and `LyricLockScreenService.activeLineIndex`, evaluate against `clock.time - offset`.
   - Controls right inside `LyricsPane` header or `TrackInfoSheet`: `-0.25s`, `0.0s`, `+0.25s` stepper.
4. **Track Audio Specs Inspector (`TrackInfoPopoverView` in `Views/MusicViews.swift`):**
   - Accessible from the 3-dot menu (`"Track Info & Specs"`, `info.circle`).
   - Uses `AVURLAsset` + `CMAudioFormatDescriptionGetStreamBasicDescription` (exact Swift 6 code verified in our research) to display:
     - Format (`FLAC`, `ALAC`, `AAC`, `MP3`, `WAV`), Sample Rate (`44.1 kHz` / `48 kHz` / `96 kHz`), Bitrate (`kbps`), Channels (`Stereo`/`Mono`), File Size (`MB`), Source (`Local File` / `ArtistGrid` / `YouTube Module`), File Path, Date Added, and Play Count.

---

### FEATURE E1: Transform Radio Tab into a `stats.fm` Tab

#### Goal
**Owner instruction (#20):** *"radio tab will become a stats.fm tab"*.  
Replace the empty black `RadioView` in `Views/PlaceholderViews.swift` (and update the tab label/icon in `ContentView.swift` or keep the tab position as the 2nd tab) with a comprehensive, native dark-mode **stats.fm** analytics experience powered by local + streaming listening history.

#### Step 1: Upgrade `PlayHistoryStore.swift` (`Backend/Local/PlayHistoryStore.swift`)
1. **Expand `PlayHistoryEntry` (Backward-Compatible `Codable`!):**
   ```swift
   struct PlayHistoryEntry: Identifiable, Equatable, Sendable, Codable {
       let id: UUID
       let item: MediaItem
       let playedAt: Date
       /// Seconds actually listened before skip/completion (nil on legacy entries -> defaults to item.duration ?? 180).
       var secondsListened: TimeInterval? = nil
       /// True when the track reached scrobble threshold or natural end.
       var completed: Bool? = nil
   }
   ```
2. **Raise the History Cap:**
   - Change `private static let maxEntries = 100` → **`50_000`** (50,000 entries of `PlayHistoryEntry` is only ~4 MB of JSON, or store full history in `Documents/Listening Stats History.json` with zero cap so lifetime stats never truncate!).
   - Also add a `"Import Spotify / Last.fm History JSON"` button in Settings or the Stats tab header so users can import existing streaming history if they want instant multi-year data.
3. **Accurate Listening Time Recording (`PlaybackCoordinator.swift`):**
   - Currently `playHistory.record(previous)` is called in `startEngine` and `trackDidFinish`.
   - Pass the actual accumulated `secondsPlayed` for that session (tracked alongside `ScrobbleService`) into `playHistory.record(track, secondsListened: elapsedSeconds, completed: completed)` whenever a track finishes or is skipped after `>= 10` seconds of real listening.

#### Step 2: `StatsFMView` UI Architecture (`Views/PlaceholderViews.swift` or `Views/StatsFMView.swift`)
Keep the app's signature dark aesthetic (`Color.black` background, `#1C1C1E` cards with `12pt` corner radius, `#FF0040` / `Palette.pillIcon` accents, leading 34pt bold toolbar title `"Stats"` + trailing circular ellipsis Settings button).

1. **Top Pinned Timeframe Filter Bar (Segmented Pill Picker):**
   - `4 Weeks` · `6 Months` · `This Year` · `Lifetime`
   - Plus a secondary metric toggle on ranked lists: **Sort by `Streams` (Play Count) vs. `Minutes` (Time Listened)**.
2. **Section 1 — Overview Summary Grid (2×3 `LazyVGrid` of `#1C1C1E` Cards):**
   - Card 1: **Streams** (total plays in range, bold 24pt white number + `"streams"` caption)
   - Card 2: **Minutes** (total minutes listened in range)
   - Card 3: **Hours** (total hours listened, formatted `14.2h`)
   - Card 4: **Different Tracks** (unique recordings played)
   - Card 5: **Different Artists** (unique artists played)
   - Card 6: **Different Albums** (unique albums played)
3. **Section 2 — Listening Clock & Activity Chart (stats.fm Signature Card):**
   - **24-Hour Distribution Bar/Radial Chart:** 24 vertical capsule bars (`00:00` to `23:00`) showing when the user listens most, highlighting peak hour (e.g., `"Peak: 11 PM"`).
   - **Day-of-Week Strip:** `Mon – Sun` activity bars + current listening streak (days in a row).
4. **Section 3 — Top Categories Switcher (`Top Tracks` · `Top Artists` · `Top Albums` · `Top Genres`):**
   - Horizontal pill selector or segmented tabs, plus a **List / 3×3 Grid toggle** on the trailing header edge (stats.fm's signature 3×3 collage grid vs numbered list!).
   - **Top Tracks:** Rank `#1, #2, ...`, 48pt cover art, Title, Artist, and trailing `"42 streams · 138 min"`. Tapping opens the **Track Stats Drill-Down Sheet** (or plays the song).
   - **Top Artists:** Circular artist artwork (reusing `ArtworkView(..., circular: true)`), Artist name, `"128 streams · 412 min"`. Tapping opens the **Artist Stats Drill-Down Sheet**.
   - **Top Albums:** 169pt 2-column grid or ranked rows with `"84 streams · 265 min"`.
   - **Top Genres:** Horizontal progress bars colored with `Palette.pillIcon` showing percentage share of total listening time per genre.
5. **Section 4 — Recent Streams Feed:**
   - Chronological list of recent plays with relative timestamp (`"12m ago"`, `"Yesterday 11:42 PM"`), duration listened, and tap-to-play.
6. **Entity Drill-Down Sheet (Tap any Track / Artist / Album in Stats):**
   - Shows stats.fm's entity breakdown:
     - **Total Streams**, **Total Minutes**, **First Streamed (Date)**, **Last Streamed (Date)**, **% of Total Listening**, **Top Tracks (for Artist/Album)**, and a **"Play Now"** button + full timestamped history log for that item.

---

## 3. Parallel Sub-Agent Execution Plan (10-Minute Capped Lanes)

If you dispatch sub-agents to implement this spec in parallel, split them into **4 non-overlapping file lanes** with a **hard 10-minute self-timer** per agent so no two agents edit the same file:

| Sub-Agent Lane | Owned Files | Assigned Features |
|---|---|---|
| **Lane 1: Local Library, Downloader, ZIP/Folder Import & Tag Overrides** | `Backend/Local/DatabaseStore.swift`, `Backend/Local/LibraryScanner.swift`, `Backend/Local/MediaLibrary.swift`, `Views/HomeExploreView.swift`, `Views/OnlineAlbumView.swift` | **B1** (Offline Downloader), **B2** (TagOverrideStore backend), **B3** (ZIP/Folder extractor + Archive restore helpers) |
| **Lane 2: Playback Engine, Normalization, Speed/Pitch, Sleep Timer & Waveform Scrubber** | `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Playback/AudioEnvelope.swift`, `Backend/ModSettings.swift`, `Views/NowPlayingView.swift` | **D1** (Loudness Normalization), **D2** (Speed & Pitch), **D3** (Sleep Timer), **D4** (Waveform Scrubber replacing scrub bar) |
| **Lane 3: Queue Interactivity, Lyrics Auto-Save/Attach & Local Artist View** | `Views/QueueListView.swift`, `Backend/Lyrics/LyricsService.swift`, `Views/LibraryListsView.swift` | **C1** (Up Next drag-reorder & swipe-delete), **C2** (Fix dead QueueHeaderOverlay buttons), **C3** (ArtistGrid-style Local Artist screen), **D5/E2** (Auto-save local lyrics + Attach Lyrics UI + offset) |
| **Lane 4: `stats.fm` Tab + Settings Popovers (Tag Editor, Folder Browser, Audio Specs)** | `Backend/Local/PlayHistoryStore.swift`, `Views/PlaceholderViews.swift`, `Views/MusicViews.swift`, `Views/AlbumDetailView.swift` | **E1** (`RadioView` → `StatsFMView` + `PlayHistoryStore` upgrade), **B2 UI** (`TagEditorPopoverView`), **B4 UI** (`FolderBrowserPopoverView` in Settings), **D5 UI** (`TrackInfoPopoverView`) |

### Sub-Agent Prompt Template (Enforces 10-Minute Cap)
```text
You are implementing Lane [N] of Projects/AppleMusicReplica/FEATURE-SPEC.md.
HARD RULES:
1. Read Projects/AppleMusicReplica/CHECKLIST.md and Projects/AppleMusicReplica/FEATURE-SPEC.md first.
2. Only edit the files assigned to Lane [N]. Do NOT create new .swift files unless you register them in project.pbxproj; prefer putting new types inside your assigned existing files.
3. TIME CAP: You have a strict 10-minute wall-clock budget. Implement your assigned features cleanly, run a syntax/typecheck pass (`xcrun --sdk iphonesimulator swiftc -parse` on your edited files), and return your completion status before 10 minutes elapse.
```
