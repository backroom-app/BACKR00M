# Handoff 2026-11-28: Library pages (Settings swipe, in-place row order)

## Goal (owner)
Library edge menu (PullActions) is gone. Settings becomes a page you swipe to from Library, like Stats. Edit Library happens in the view itself: reorder the 5 rows (Playlists/Artists/Albums/Songs/Favorites) without a separate menu.

## Done (committed)
- 7f9da677: LibraryView body = `SwipePager(count: 2)` page 0 `libraryScroll`, page 1 `BackendSettingsView(embedded: true)` (no NavigationStack, no xmark when embedded). Pencil (`editingAlbums`) also makes the 5 rows draggable: `ReorderGrid` (was AlbumReorderGrid, now generic; `onMerge` nil = move only). LibraryRowEditor, row-editor sheet, Add Music importer and settings sheet removed (Settings has "Import audio").
- SwipePager keeps current ±1 pages built, keyed by index (no rebuild on swipe).
- Earlier today: Stats keeps all 4 pages built (lag fix, owner: "nice work"), artist pages all built (e253d6d4), flick speed carried into the slide, spring 0.33/0.9, haptic 0.5. Pushed up to the TODO commit.
- The applemusicreplica-18 Search chat was installing a build with this Library rework (working tree at 7f9da677).

## Next
1. Owner checks on phone: swipe Library -> Settings and back; pencil -> drag the 5 rows; Settings rows push correctly inside Library's stack.
2. Title: still says "Library" on the Settings page. Make it slide like Stats (StatsTitleItem / StatsSwipeState in RadioView.swift; SwipePager has onProgress). Ideally one shared sliding-title piece for Stats and Library.
3. Page dots for Library (StatsPageDots) if owner wants them.
4. AppleMusicReplica/Views/PullActions.swift is now unused but still in project.pbxproj (left because pbxproj has other uncommitted edits): remove both.
5. ab-e8 asked: keep 6ea6eab3 header button rules (no glass on Library/NP header buttons; reload hides with others when Albums is tapped). Untouched by this rework.
6. Push when owner says fixed.
