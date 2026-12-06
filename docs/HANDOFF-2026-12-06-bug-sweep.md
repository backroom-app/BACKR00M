# Hand-off 2026-12-06: bug sweep, cleanup and file splits

Branch `claude/weekly-usage-cleanup-5jsojs`, started from `create-backend` at f8bbca8a (the newest branch, Dec 1). Every commit since then is listed by `git log f8bbca8a..`.

## How the work was done

The session runs on Linux, so nothing here was built for iOS. Every changed Swift file was parsed with the Swift 6.3 parser and linted with the project's SwiftLint rules and baseline, and every gate step that runs on Linux was rerun (the ones that fail here need SwiftUI, CoreGraphics, CryptoKit, AVFoundation, PlistBuddy or BSD sed). Fixes came from a sweep in chunks of about 4,000 lines: three fast explorers per chunk (crashes and logic; async and state; half-done patches), then a verifier that traced each report and threw out the weak ones, a fixer limited to the chunk's files, and a separate reviewer that read every hunk against the definitions it uses. One commit per chunk; each message lists every fix in plain words.

## Done

- Gate: three checks that failed at HEAD (Social reaction cover tint, chat page music bar, page-dots test not executable); `.gate-passed` is now written after the last check, not before it.
- Removed 4,330 committed leftovers (DONE_* markers, remote-work.diff, Xcode user state, stale ota copies, 146 MB of generated screenshots) and ignored them.
- About 180 bug fixes across Backend (Library, Playback, Search, Store, Albums, Create, Last.fm, Tracker) and Views (Album, Artist, Library, Lyrics, Now Playing, Search, Settings, Shared, Social, Stats, Trackers, Onboarding, Vitrine, Debug).
- Dead code removed: ImpressionistPalette.swift (790 lines, unused), AlbumPageClosing.swift, the empty bundled artist-logo table, and many unused helpers and always-false flags.
- Not taken: removing the album page's gray Music Videos / Featured On / You Might Also Like placeholder rails (the code says they are a deliberate layout scaffold).

## Next

1. On the Mac: `./gate.sh`, then `scripts/sign-install.sh`. The whole app has not been compiled since this branch started; fix any compile errors first.
2. Still running when this was written: the sweep of PopupTransition, Artwork/AudioFiles, small Library/Lyrics/Models files, TrackerKit, MCUIHost, Modules, App, the Supabase backend, gate scripts, tests and website; and the first file splits (AlbumDetailView, AlbumZoomPush, BackdropEngine, NowPlayingView, QueueListView, DatabaseStore, RadioView). Later splits planned: PopupTransition, PlaybackCoordinator, LyricVideoRenderer, LibraryListsView, LyricsPane. SearchView stays whole (six gate scripts read that one file).
3. The cross-file fixes below were found and verified but need files that were busy at the time. Apply them, newest file layout first (some of these files are being split).
4. `.swiftlint-baseline.json` has 58 entries whose line no longer exists anywhere; prune them and rerun the lint.

## Owner to confirm on the phone

- Stats keep their totals after Clear History in Now Playing (they now count every saved play).
- Search album pages: Share and Download appear once in the menu.
- Pause works while a song is still loading; headphone Play no longer pauses.
- Silence Trim: trimming still keeps the original in Archive and lyric timing moves with the cut.
- Settings feedback mail goes to support@joinbackroom.app (was developer@example.com).

## Open cross-file fixes (verified, not yet applied)

### c00-3: Remove the dead -AMR-stall watchdog, whose SIGUSR1 handler replaces HangStack's

Files: `AppleMusicReplica/App/BackroomApp.swift`, `AppleMusicReplica/Views/NowPlaying/PopupTransition.swift`, `docs/DEBUG-HOOKS.md`, `docs/HIDDEN-FEATURES.md`, `PROJECT.md`

(1) BackroomApp.swift: delete the line `amrInstallStallWatchdog()` (right after `amrInstallCrashHandler()`). Delete the `/// WATCHDOG (-AMR-stall): ...` doc comment through the closing brace of `func amrInstallStallWatchdog()`, which sits between TestRunScreen and `// MARK: - TEMP crash capture`. Keep amrInstallCrashHandler and HangStack. (2) PopupTransition.swift: delete the two `/// Watchdog heartbeat (see amrInstallStallWatchdog)...` comment lines and the declarations `nonisolated(unsafe) var amrLastTickTime: CFTimeInterval = 0` and `nonisolated(unsafe) var amrFlightActive = false` (about lines 46-49). Delete every standalone statement `amrLastTickTime = CACurrentMediaTime()` (about lines 491, 844, 959, 1259, 1571), `amrFlightActive = true` (960, 1570) and `amrFlightActive = false` (1576), plus the comment `// Arm the stall watchdog for this flight.`. Match by content, since line numbers shift. Each enclosing block keeps other statements. A grep shows no other readers. (3) Docs: delete the `-AMR-stall` row in docs/DEBUG-HOOKS.md:84, remove the `-AMR-stall` token in docs/HIDDEN-FEATURES.md:434, and remove the `amrInstallStallWatchdog()` and `-AMR-stall` mentions in PROJECT.md:59. Add no comments.

### c01-3: Drop the unused bitDepth parameter from AlbumQualityScanner.losslessLabel

Files: `AppleMusicReplica/Backend/Albums/AlbumQuality.swift`, `AppleMusicReplicaTests/AlbumQualityTests.swift`

Make one atomic change. AlbumQuality.swift line 142: `nonisolated static func losslessLabel(sampleRate: Double) -> String` with the body unchanged. Line 131: `losslessLabel(sampleRate: format.sampleRate)`, keeping `let depth = format.bitDepth` because line 132 still uses it. AlbumQualityTests.swift: remove `, bitDepth: N` from the calls on lines 7-11, then delete line 9, which becomes an exact duplicate of line 7. Commit with No-test: (dead parameter, no behaviour change).

### c01-4: AlbumVersions.extras ignores cancellation and keeps decoding audio pairs after the album page goes away

Files: `AppleMusicReplica/Backend/Albums/AlbumVersions.swift`, `AppleMusicReplica/Views/Album/LocalAlbumView.swift`

Apply both halves in one change. (1) AlbumVersions.swift, extras(of:beside:): make `guard !Task.isCancelled else { return version.tracks }` the first statement inside `for other in candidates(for: track, in: regular) {` (line 64), before `guard let otherURL = ...`. (2) LocalAlbumView.swift, AlbumVersionsPage `.task(id: versions.map(\.id))`: insert `guard !Task.isCancelled else { return }` between `let kept = await AlbumVersions.extras(of: version, beside: regular)` and `extras[version.id] = Set(kept.map(\.id))`. After that, a cancelled result is never stored, and verdicts already finished are reused through SameRecording's Store when the page reappears.

### c02-15: Trim screen bypasses trimInPlace

Files: `AppleMusicReplica/Views/Settings/TrimManagerView.swift`

None. Already applied in commit da66bc7e.

### c02-3: freezeFrame wait loop never checks writer failure (parts B and C)

Files: `AppleMusicReplica/Backend/Artwork/LyricClipRenderer.swift`, `.swiftlint-baseline.json`

1) LyricClipRenderer.swift freezeFrame: replace the loop body with
        for index in 0..<frameCount {
            while !input.isReadyForMoreMediaData, writer.status == .writing {
                try? await Task.sleep(nanoseconds: 5_000_000)
            }
            guard writer.status == .writing,
                  adaptor.append(pixelBuffer,
                                 withPresentationTime: CMTimeMultiply(frameDuration, multiplier: Int32(index))) else {
                writer.cancelWriting()
                try? FileManager.default.removeItem(at: staging)
                return false
            }
        }
2) .swiftlint-baseline.json: in the entry for AppleMusicReplica/Backend/Artwork/LyricClipRenderer.swift, rule no_task_sleep, change "text" from "            while !input.isReadyForMoreMediaData { try? await Task.sleep(nanoseconds: 5_000_000) }" to "                try? await Task.sleep(nanoseconds: 5_000_000)" (16 spaces). The baseline entry for withTimeout's old sleep (UInt64(seconds * 1_000_000_000)) is now unused, because c02-4 removed that sleep; it can be deleted, which lowers the baseline count by one (keep TODO.md's shared-pieces count in step if that script counts this baseline).

### c02-8: Remote cover art fetched with synchronous Data(contentsOf:) in coverFile (parts 2-4)

Files: `AppleMusicReplica/Backend/Artwork/LyricVideoRenderer.swift`, `AppleMusicReplicaTests/LyricVideoCoverTests.swift`

1) LyricVideoRenderer.swift coverFile: make it `nonisolated static func coverFile(trackID: String, artURL: URL?, in folder: URL) async -> URL?`. Keep the cache check. Then: `guard let artURL else { return nil }; let data: Data?; if artURL.isFileURL { data = try? Data(contentsOf: artURL) } else { var request = URLRequest(url: SearchHTTP.artworkSized(artURL.absoluteString, to: 1400) ?? artURL); request.timeoutInterval = 15; data = try? await URLSession.shared.data(for: request).0 }; guard let data, UIImage(data: data) != nil else { return nil }`, then write and return as today.
2) stillArtwork: `let jpg = await Self.coverFile(trackID: tid, artURL: artURL, in: folder)` (already inside a Work.later async closure).
3) ensureClip: replace the coverURL ternary with `let coverURL: URL?; if motion == nil { coverURL = await Self.coverFile(trackID: tid, artURL: artURL, in: folder) ?? artURL } else { coverURL = nil }`.
4) LyricVideoCoverTests.swift: make both test methods `async throws` and use `let saved = await LyricVideoStore.coverFile(...)` before XCTAssertNil/XCTAssertNotNil. A synchronous XCTAssert autoclosure cannot contain await, so the await must happen outside the assertion.

### c04-7: resumable(_:autoDownloadOn:) has a dead parameter, and the resume call passes an always-false automatic flag

Files: `AppleMusicReplica/Backend/Library/DatabaseStore.swift`, `AppleMusicReplicaTests/DownloadBatchTests.swift`

DatabaseStore.swift: (1) Change `nonisolated static func resumable(_ batches: [PendingBatch], autoDownloadOn: Bool) -> [PendingBatch]` to `nonisolated static func resumable(_ batches: [PendingBatch]) -> [PendingBatch]` and keep the body `batches.filter { $0.automatic != true }`. (2) In resumePendingBatches, change `let run = Self.resumable(saved, autoDownloadOn: ModSettings.shared.autoDownloadLibrary)` to `let run = Self.resumable(saved)`. (3) Change `await downloadBatch(batch.items, label: batch.label, keepLatestOnly: false, resuming: batch.id, automatic: batch.automatic == true)` to `await downloadBatch(batch.items, label: batch.label, keepLatestOnly: false, resuming: batch.id)`; the default automatic: false is the value it always had. DownloadBatchTests.swift lines 44-46: replace the `for on in [true, false] { ... }` loop with `XCTAssertEqual(OfflineDownloadManager.resumable([automatic, mine]).map { $0.id }, [second])`.

### c05-7: Pins whose album, playlist or artist is gone stay hidden but still fill the 8-pin limit

Files: `AppleMusicReplica/Views/Library/LibraryPins.swift`, `AppleMusicReplica/Backend/Library/MediaLibrary.swift`

(1) MediaLibrary.swift line 125: change `private var isFullyLoaded = false` to `private(set) var isFullyLoaded = false`. (2) LibraryPins (@MainActor): add a private `shown: [LibraryPin]` computed property. It returns pins unchanged until MediaLibrary.shared.isFullyLoaded. After that it filters with LibraryPinList.keeping(pins) { album: library.albums.contains { $0.id == pin.key }; playlist: LibraryState.shared.playlistNames[pin.key] != nil; artist: Set(LibraryListsMemo.shared.artists(state).map(\.name)).contains(pin.key) }. Then make canPin use LibraryPinList.canPin(shown), make pin(_:at:) use LibraryPinList.pinning(pin, in: shown, at: index), and make drop(_:) compute `let kept = shown; let next = LibraryPinList.dropping(payloads, in: kept); guard next != kept else { return false }; save(next); return true`.

### c05-8: LibraryPinList.accepts is dead code (used only by its own test)

Files: `AppleMusicReplica/Backend/Library/LibraryPinList.swift`, `scripts/tests/library-pins/main.swift`

Delete `static func accepts(_ payloads: [String], in pins: [LibraryPin]) -> Bool { dropping(payloads, in: pins) != pins }` from LibraryPinList.swift. In scripts/tests/library-pins/main.swift, replace lines 37-38 with `expect(ids(LibraryPinList.dropping(["song:s1"], in: pins)), ids(pins), "a song drop changes nothing")` and `expect(ids(LibraryPinList.dropping(["album:b2"], in: pins)), ids(pins) + ["album:b2"], "an album drop is pinned")`.

### c05-9: Deleted Songs artwork fallback matches by title only; ArchiveTitle.isSameSong is never wired in

Files: `AppleMusicReplica/Views/Settings/ArchiveView.swift`

In ArchiveView.libraryArtwork(for:stem:), replace lines 126-129 (the lowercased-title fallback) with `return libraryAlbums.first { album in album.tracks.contains { ArchiveTitle.isSameSong(libraryTitle: $0.title, libraryArtist: $0.artistName, fileStem: stem, savedTitle: item.title, savedArtist: item.artistName) } }?.artworkURL`. The signature is verified: static isSameSong(libraryTitle:libraryArtist:fileStem:savedTitle:savedArtist:) -> Bool.

### c06-2-view: Show modules that failed to load (failedToLoad) on the Modules screen

Files: `AppleMusicReplica/Views/Settings/ModulesView.swift`

In ModulesScreen.body, in the second `Section {`, insert the block below after the line `.onMove { from, to in moveModules(from: from, to: to) }` (about line 70) and before `ForEach(libraryEntries) { entry in`:
                ForEach(registry.failedToLoad) { failed in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(failed.moduleID)
                        descriptionText(failed.reason)
                    }
                    .deleteSwipeAction { registry.uninstall(moduleID: failed.moduleID) }
                }
Definitions to check first:
- ModuleRegistry.FailedModule is Identifiable with id = moduleID and has moduleID, url and reason as Strings.
- `registry` is `@ObservedObject private var registry = ModuleRegistry.shared`.
- `descriptionText(_ text: String) -> some View` is a private method of ModulesScreen (about line 179).
- `deleteSwipeAction(enabled: Bool = true, _ action: @escaping () -> Void)` is in Views/Shared/ToolbarChrome.swift. Other engineers currently have that file modified, so re-check its signature first.
- uninstall(moduleID:) already removes the record, the script and the failedToLoad entry.
Add no comments.

### c09-3: ArtworkCache.storedPixels should call the non-counting largestPixels instead of largest()

Files: `AppleMusicReplica/Backend/Artwork/ArtworkCache.swift`

In ArtworkCache.swift line 26 (private func storedPixels(for url: URL) -> Int), change `ImageStore.shared.largest(.remote(url), .plain)?.pixels ?? 0` to `ImageStore.shared.largestPixels(.remote(url), .plain) ?? 0`. largestPixels(_ source: ImageSource, _ variant: ImageVariant) -> Int? is a synchronous method on the non-isolated Sendable class ImageStore. Leave image(for:) on largest() so real displays still count and touch.

### c11-3: Album page 'Pin Album' writes to the old AlbumPinStore, which nothing reads

Files: `AppleMusicReplica/Views/Album/AlbumDetailView.swift`, `AppleMusicReplica/Views/Album/LocalAlbumView.swift`, `AppleMusicReplica/Views/Library/PlaylistsView.swift`, `AppleMusicReplica/Views/Album/AlbumActionMenu.swift`

Apply all four steps in one pass. (1) AlbumDetailView.swift: add `var libraryPin: LibraryPin? = nil` after `var editCart: AlbumEditCart? = nil`. Add init parameter `libraryPin: LibraryPin? = nil,` right after `editCart: AlbumEditCart? = nil,`, and add `self.libraryPin = libraryPin` after `self.editCart = editCart`. Delete `@ObservedObject private var pins = AlbumPinStore.shared` (line 18) and the `private var albumKey: String { AlbumPinStore.key(...) }` property. In albumMenuContent, replace `let pinned = pins.isPinned(albumKey)` and its Pin/Unpin Button with `if let libraryPin { PinMenuItem(pin: libraryPin, spot: .pin) }`. After the trailing `if let del = deleteAlbumAction { ... }` block, add `if let libraryPin { PinMenuItem(pin: libraryPin, spot: .unpin) }`; PinMenuItem draws its own Divider for .unpin. (2) LocalAlbumView.swift: in the AlbumDetailView call, between the `editCart: AlbumEditCart(...)` argument and `moreByTitle:`, insert `libraryPin: LibraryPin(kind: .album, key: currentAlbum.id),` (currentAlbum is the local `let currentAlbum = snapshot.currentAlbum`). (3) PlaylistsView.swift: after `activeIsPlaying: player.isPlaying`, add `, libraryPin: LibraryPin(kind: .playlist, key: playlistID.uuidString)`. (4) AlbumActionMenu.swift: delete the now-unused `AlbumPinStore` class and its MARK and comment (around lines 307-333). Definitions: `LibraryPin(kind: LibraryPinKind, key: String)` and `LibraryPinKind { album, playlist, artist }` in Backend/Library/LibraryPinList.swift; `PinMenuItem(pin: LibraryPin, spot: .pin/.unpin)` in Views/Library/LibraryPins.swift.

### c12-4: Album-page Pin Album uses its own AlbumPinStore that the Library never reads

Files: `AppleMusicReplica/Views/Album/AlbumDetailView.swift`, `AppleMusicReplica/Views/Album/AlbumActionMenu.swift`, `AppleMusicReplica/Views/Album/LocalAlbumView.swift`

AlbumDetailView.swift:
- Delete line 18 `@ObservedObject private var pins = AlbumPinStore.shared`.
- Add stored `var libraryPin: LibraryPin? = nil` after line 113 (`var onShareAlbum: (() -> Void)? = nil`).
- In the explicit init, add the parameter `libraryPin: LibraryPin? = nil,` after `onShareAlbum: (() -> Void)? = nil,` (line 195), and `self.libraryPin = libraryPin` after `self.onShareAlbum = onShareAlbum` (line 231).
- In albumMenuContent, replace the `let pinned = pins.isPinned(albumKey)` Button block (about lines 501-507) with `if let libraryPin { PinMenuItem(pin: libraryPin, spot: .pin) }`.
- After the `if let del = deleteAlbumAction { ... }` block, add `if let libraryPin { PinMenuItem(pin: libraryPin, spot: .unpin) }`.
- Delete `private var albumKey` (about line 559-561).

LocalAlbumView.swift: in the AlbumDetailView(...) call, after the `onShareAlbum: { ... },` argument (line 374-376) and before `editCart:` (line 377), add `libraryPin: LibraryPin(kind: .album, key: currentAlbum.id),`.

AlbumActionMenu.swift: delete the `// MARK: - Pinned albums` section and `final class AlbumPinStore` (now lines 327-354, ending just before `// MARK: - shared library-album menu + delete` at line 356).

### c12-5: Disc 0 (tagger 'unset') sorts ahead of disc 1, scrambling album order

Files: `AppleMusicReplica/Views/Album/AlbumPresentation.swift`, `AppleMusicReplica/Backend/Library/TrackOrder.swift`, `AppleMusicReplica/Views/Album/AlbumEditPanel.swift`

1) AlbumPresentation.swift lines 91-92 (canonicalOrder): `let lDisc = max(lhs.element.discNumber ?? 1, 1)` and `let rDisc = max(rhs.element.discNumber ?? 1, 1)`.
2) Backend/Library/TrackOrder.swift lines 9-10 (inOrder): `let lDisc = max(lhs.discNumber ?? 1, 1)` and `let rDisc = max(rhs.discNumber ?? 1, 1)`.
3) AlbumEditPanel.swift line 135 (AlbumEditDraft.save, inside `if reordered`): `let disc = max(track.discNumber ?? 1, 1)`.
No comments. All values are Int.

### c14-1: Reordering pins in edit mode deletes every pin not resolved at that moment (data loss)

Files: `AppleMusicReplica/Backend/Library/LibraryPinList.swift`, `scripts/tests/library-pins/main.swift`, `AppleMusicReplica/Views/Library/LibraryPins.swift`

1) In LibraryPinList.swift, inside enum LibraryPinList after unpinning, add: static func reordering(_ ids: [String], in pins: [LibraryPin]) -> [LibraryPin] { let shown = decode(ids).filter { pins.contains($0) }; return shown + pins.filter { !shown.contains($0) } }. 2) In scripts/tests/library-pins/main.swift before `if failures > 0`, add: expect(ids(LibraryPinList.reordering(["artist:Lizzo: Live", "album:a1"], in: pins)), ["artist:Lizzo: Live", "album:a1", "playlist:p1"], "reordering the shown pins keeps the hidden ones"). Run scripts/tdd-red.sh to show it red. 3) In LibraryPins.swift, change the body of func reorder(_ ids: [String]) to save(LibraryPinList.reordering(ids, in: pins)).

### c14-11 (remainder): Remove the unused onBack parameter of LyricsPane and its two caller arguments

Files: `AppleMusicReplica/Views/Lyrics/LyricsPane.swift`, `AppleMusicReplica/Views/NowPlaying/QueueListView.swift`, `AppleMusicReplica/Views/MCUIHost/BackroomAccessories.swift`

1) LyricsPane.swift: delete the two lines `/// Switch the overlay back to the queue pane.` and `let onBack: () -> Void` (around lines 47-48). 2) QueueListView.swift (the LyricsPane( call near line 257): drop the trailing onBack: argument so the call ends after the onEdges closure, `onEdges: { top, bottom in listAtTop = top; listAtBottom = bottom })`, keeping the line layout. 3) MCUIHost/BackroomAccessories.swift (the LyricsPane( call near line 252): change `onEdges: { _, _ in },` plus the `onBack: {...})` line to `onEdges: { _, _ in })`. Leave Backd00rHostedView.hostedContent alone. grep 'LyricsPane(' confirms these are the only two constructors.

### c16-4: GlassPane renders nothing in either flag setting but is still mounted and subscribed in Now Playing

Files: `AppleMusicReplica/Views/NowPlaying/PopupTransition.swift`, `AppleMusicReplica/Views/NowPlaying/NowPlayingView.swift`

Line numbers have moved since the plan was written. (1) In NowPlayingView.swift, inside `.background { ... ZStack {`, at about lines 1276-1277 now, delete the two lines `// Native path: the sheet's own glass (companion view) replaces the pane.` and `if !nativeMorphActive { GlassPane() }`. The inner `ZStack(alignment: .topLeading) { ChoreographedBackdrop ... }` and its modifiers stay unchanged. (2) In PopupTransition.swift, delete the GlassPane doc comment, which starts with `/// The liquid-glass pane of the Now Playing surface` at about line 3323, then `struct GlassPane: View { ... }` from about line 3330, and the blank line after its closing brace. `/// Hides its content while the popup is mid-transition` (HiddenDuringTransition, about line 3384) should then directly follow the line that preceded the doc comment. Keep lerp, GlassMorph.shaped/radius and shapeDismissing, which other code still uses. Optionally also remove the stale 'The GlassPane is the liquid-glass surface...' sentence in the NowPlayingView comment block at about lines 1266-1268, but only by deleting existing comment text, never by adding new comments.

### c18-10: Swipe preview card drops the explicit badge that the title gets once the track lands

Files: `AppleMusicReplica/Views/NowPlaying/LNPopupSkipInstaller.swift`, `AppleMusicReplica/Views/NowPlaying/NativeNowPlaying.swift`, `AppleMusicReplica/Views/NowPlaying/NowPlayingView.swift`

(1) LNPopupSkipInstaller.swift: in `struct SwipePreview`, add `var isExplicit = false` after `let artists: String`. (2) NativeNowPlaying.swift, both SwipePreview constructions (around lines 196 and 199): change to `SwipePreview(title: $0.title, artists: ContentView.subtitle(for: $0), isExplicit: $0.isExplicit)`. (3) NowPlayingView.swift `incomingTitleColumn(next:)`: replace the title MarqueeText and its `.frame(height: 23.555, alignment: .top)` with `let titleWidth = Self.textWidth(next.title, size: 20, weight: .semibold).rounded(.up)` and `let badgedWindow = Self.textWindowWidth - 21.67`, followed by `HStack(spacing: 6.67) { MarqueeText(text: next.title, size: 20, weight: .semibold, color: .white, restInset: 32.67, visibleWidth: next.isExplicit ? min(titleWidth, badgedWindow) : Self.textWindowWidth, edgeFade: next.isExplicit && titleWidth <= badgedWindow ? 0 : 18, resetTrigger: isOpen); if next.isExplicit { ExplicitBadge(width: 15, height: 14.67, cornerRadius: 3, fontSize: 11.1, fill: .white.opacity(0.85), blend: .normal) } }.frame(height: 23.555, alignment: .top)`. This mirrors baseTitleColumn.

### c18-11: NowPlayingView.upNext is never read, but NativeNowPlaying builds a queue array copy for it on every render

Files: `AppleMusicReplica/Views/NowPlaying/NowPlayingView.swift`, `AppleMusicReplica/Views/NowPlaying/NativeNowPlaying.swift`

(1) NowPlayingView.swift: delete the two-line doc comment and `var upNext: [MediaItem] = []` (currently lines 68-70). (2) NativeNowPlaying.swift: delete `let upNext = player.queue.indices.contains(nextStart) ? Array(player.queue[nextStart...]) : []` (around lines 186-188) and the `upNext: upNext,` argument (around line 236). Keep `let nextStart = player.queuePosition + 1`, because onPlayUpNext still uses it. NowPlayingView is constructed only at NativeNowPlaying.swift:201.

### c19-1: Swipe-to-skip tip is never invalidated by a swipe; the onNext/onPrevious closures on the recognizer are never called

Files: `AppleMusicReplica/Views/NowPlaying/NowPlayingView.swift`, `AppleMusicReplica/Views/NowPlaying/LNPopupSkipInstaller.swift`

Line numbers are from the current working tree. (1) NowPlayingView.swift, in `.onReceive(skipGate.$commitToken) { token in` (about line 1448): directly after `guard token > 0, !commitInFlight else { return }`, insert `NowPlayingSwipeTip().invalidate(reason: .actionPerformed)`. (2) NowPlayingView.swift, about lines 1116-1118 and 1317-1319: replace `canSkipPrevious: currentTrack != nil,` plus the `onNext: { NowPlayingSwipeTip()...; onNext() },` and `onPrevious: { NowPlayingSwipeTip()...; onPrevious() })` lines with the single line `canSkipPrevious: currentTrack != nil)`, keeping the indentation. (3) LNPopupSkipInstaller.swift: delete `var onNext: (() -> Void)?` and `var onPrevious: (() -> Void)?` in SkipDragRecognizer, `let onNext: () -> Void` and `let onPrevious: () -> Void` in SkipSwipeAnchor, and `recognizer.onNext = onNext` and `recognizer.onPrevious = onPrevious` in update(_:). c19-2 has already been applied to this file, so match lines by content.

### c19-12: FlightVideoPrewarm builds and prerolls a muted AVPlayer on every track change for a consumer that never runs

Files: `AppleMusicReplica/App/ContentView.swift`

ContentView.swift (about lines 391-399 in the current tree): delete the whole `.onChange(of: player.currentTrack?.id, initial: true) { _, _ in ... FlightVideoPrewarm.shared.prepare(...) ... } else { FlightVideoPrewarm.shared.prepare(nil) } }` modifier, including its inner `// Have the animated cover's player ready...` line. Keep the 4-line comment above it and the following `.onChange(of: player.isPlaying, initial: true)` modifier. Leave FlightVideoPrewarm and FlightVideoView in NativeMorphDriver.swift as they are; player(for:) still prepares lazily.

### c22-4: Pinned animated cover cannot be set to the playing song, changed, or cleared (pinnedArtwork is filled once and never reset)

Files: `AppleMusicReplica/Backend/Artwork/AnimatedArtworkService.swift`, `AppleMusicReplica/Views/Settings/BackendSettingsView.swift`

I re-read AnimatedArtworkService.swift and the plan still holds. (1) Delete the 4-line `/// Synchronous provider hook...` doc comment and `private var pinnedArtwork: (key: String, artwork: MPMediaItemAnimatedArtwork)?`. (2) Make the body of cachedArtwork(for:) `artworkKey == (effectiveTrackOverride ?? track).id ? artwork : nil` and drop its `// Pin gate first` comment. (3) In prepare(for:), delete the two `// Pin mode with a choice` comment lines and `if pinEnabled, effectiveTrackOverride != nil, pinnedArtwork != nil { return }`, keeping `if target.id == artworkKey, artwork != nil { return }`. (4) At the end of prepare, delete the two `// Pin fill-in` comment lines and the `if pinEnabled, effectiveTrackOverride != nil, pinnedArtwork == nil, let resolved = artwork { pinnedArtwork = ... }` block. (5) In BackendSettingsView.swift pinnedCoverRow, replace `Button("Clear") { mod.pinnedArtworkTrack = nil }` with `Button("Clear") { mod.pinnedArtworkTrack = nil; guard let current = MusicBackend.shared.player.currentTrack else { return }; Task { await AnimatedArtworkService.shared.prepare(for: current); MusicBackend.shared.player.republishNowPlaying() } }` (one statement per line), keeping `.buttonStyle(.universalCompact)`. This mirrors the 'Use current song' button right below it. Afterwards, git grep for pinnedArtwork to confirm nothing references it.

### c26-11: Remove the host's now-unused duration property and its only caller argument

Files: `AppleMusicReplica/Vitrine/VitrineNowPlayingAdapter.swift`, `AppleMusicReplica/Views/NowPlaying/NowPlayingView.swift`

In the same change: (1) AppleMusicReplica/Vitrine/VitrineNowPlayingAdapter.swift: delete `let duration: TimeInterval` from struct VitrineNowPlayingHost. Nothing in the file reads it any more. (2) AppleMusicReplica/Views/NowPlaying/NowPlayingView.swift, at about line 1517 in the #if DEBUG .fullScreenCover, delete the argument line `duration: duration,` from the VitrineNowPlayingHost(...) call (track:, clock:, duration:, onSeek:, onClose:, prefetchNext:). That is the only caller. NowPlayingView's own `duration` stays because other code uses it.
