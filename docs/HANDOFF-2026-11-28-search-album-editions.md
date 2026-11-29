# Handoff 2026-11-28: Search album editions

Side chat: commit only, never sign-install. Ask applemusicreplica-7f to install. Report to ab-17 (owner's relay chat).

## Goal
Owner bug: the regular (non-deluxe) albums are missing from online search and the artist page. Examples: BULLY (Kanye West) shows only BULLY - DELUXE, and eternal sunshine (Ariana Grande) loses an edition. The owner needs the regular version so they can download it.

## Proven cause
- `SearchService.mergeAlbums` (Backend/Search/SearchService.swift, around line 519) de-duplicates with `CatalogMerge.matchKey`. The title key drops "deluxe", so "BULLY" and "BULLY - DELUXE" both become "bully" and only one is kept. The same happens with "eternal sunshine (slightly deluxe)". This was checked by compiling CatalogIdentity.swift by itself.
- Artist page: `ITunesProvider.artistAlbums` (Backend/Search/CatalogProviders.swift:118) looks up only 25 albums. For Ye (artist 2715720), BULLY - DELUXE is at index 44, so it never loads. There's no phone log yet of what the artist page shows.

## Agreed design (with ab-06, the deluxe-merge chat)
Show one row per album with every version attached. Don't drop a version, and don't make two rows.
- Group by leading artist + `AlbumEditionKey.key(title)` (Backend/Local/LibraryAlbumIndex.swift; ab-06 owns it, so read it but don't change it). That key also keeps clean and explicit in the same group.
- The kept row shows the regular version: the shortest title, or the fewest tracks if titles tie.
- Add `var versions: [OnlineAlbum]? = nil` to `OnlineAlbum` (Backend/Search/SearchProvider.swift:70). Make it optional so saved data without the field still loads. Put the regular version first, then the others. Leave it nil when there's only one version.
- First collapse true cross-provider duplicates of the same edition (same full folded title + artist), then group the editions.
- Apply it in `mergeAlbums` (search) and where the artist page stores `content.albums` (SearchService.swift, around line 372). Raise the artist album lookup limit to 200.
- ab-06 reads `album.versions` in `OnlineAlbumView(album:)`. Still to do: tell ab-06 the field name and the screen (that message didn't get through before the handoff).

## Tests first
Put a pure, generic grouping function in Backend/Search/CatalogIdentity.swift, which compiles standalone in scripts/tests/catalog-identity.test.sh. `AlbumEditionKey` depends on `tagFolded` (Backend/Local/TagFold.swift), so either add TagFold.swift and the enum to the test build, or pass the key in as a closure. Write a test that fails first: BULLY + BULLY - DELUXE become one row showing BULLY with 2 versions. Do the same for eternal sunshine.

## Done this chat (all committed, compiled)
- Search: Modules tab removed, short pull-down, glass switcher (custom, white text, swipeable) above the keyboard that hides with it, Library results in one combined list using the shared online row (gate: scripts/search-one-row.sh), "No results" centered.
- Stray keyboard: the Library album probe moved to the whole albums section (LibraryView), so Search opens during reorder. If it can't open, the peek keyboard is cancelled.
- The latest commits (up to 775cce60) went to applemusicreplica-7f to install.

## Open
- gate.sh stops on two accent-color issues in files from other chats (BackendSettingsView, SongVideoSwitch).
