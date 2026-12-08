# UI library picks

Goal: one UI library that covers every screen and can't break. That means:
- Looks (effects) are locked once picked. Rounds after that change structure: what an element holds and where things sit.
- Each winner becomes one shared component, and a gate rule stops hand-made copies (same pattern as the rules in CLAUDE.md).

Live pages:
- Library (screens + elements): https://claude.ai/artifact/KNLJuhGbr1vi52wLFwGVFV (library.html)
- UI Lab (experimental, working prototypes): https://claude.ai/artifact/H65eKTLHYjybfDkwutfPcw (lab.html)

## Rules for every round (owner, Dec 7: "You gave me a lot of obviously bad options")
Round 1 drew "Today" from Apple Music instead of this app, so it offered things the app already does (Settings search + groups, grouped menus, the album button carousel) and things it already removed (the Library section list). From now on:
1. "Today" is drawn from the app's code and handoffs, with file references, never from memory of Apple Music.
2. Never offer what the app already does or already removed (check TODO.md and docs/HANDOFF-*.md first).
3. Every option names the exact place it is used (album page, playlists, Library Songs, ...). No floating "song row".
4. Only options I would defend. At most two new options next to Today, unless the owner asks for more.
5. An element whose options were all deleted keeps Today and leaves the round.
6. Single-line text fades only when it is actually cut (the app's TrailingFade), never when it fits.

## Decisions (current, after round 5)
Round 5's page lists these same 20, each with a note box, so the owner can flag anything wrong or missing. The round sections below hold the history.

| Element | Decision | From |
|---|---|---|
| Library home | Shelves: Pinned (4 across, 2 rows, no heading), then Playlists, Recently Added, Artists, Songs, each with See All. Names fade only when cut (rule 6) | Rounds 1, 3, 4 |
| Pins | First tap plays (the album view's EqualizerBars before the name), second tap opens. Long press: today's item menu plus Unpin, Edit Pins, Pin History. Max 8. No pencil on the page | Rounds 1, 3, 4 |
| Empty Library | Icon, "No music yet", one line of help, and two red universal-button pills side by side, Import Audio and New Playlist (owner, Dec 8: "make the 2 buttons red"). No New Playlist tile; New Playlist asks for a name and adds no square | Rounds 1, 4, 5 |
| Section headers | Today: title on the left, gray "See All ›" on the right (LibraryHome.swift:3); the title opens nothing | Round 1 |
| Floating buttons | Stay solid accent: the star circle and the Import audio pill (UniversalButton.swift:7) | Round 1 |
| Album page button wheel | Today's carousel: Shuffle, Play, Download on the front; Artwork, Edit, Merge on the back | Round 1 |
| Album page scrolled down | No side header. Shuffle, Edit and Download fly from the wheel into the right top-bar pill (with Share and ···) as the wheel slides under the bar, and back on the way up. Regular/deluxe swipe only at the top | Rounds 2, 3, 4, 5 |
| Album and playlist tiles | No play button on tiles | Round 1 |
| Song rows | Depend on the place. Playlists: cover, title, artist · album, then the length next to the download ring. Covers only in playlists | Rounds 1, 3 |
| Download state | Today's arrow, ring and check | Round 1 |
| Artist page | Opens on All (every release by year), then Albums, Singles & EPs, Compilations, Features. Year index on the right edge. + (new group) in the top bar | Rounds 1, 3, 4 |
| Stats graph | A chart button in the top bar turns every page into its graph. Holding the bars shows a card pointing at that day (Overview: top artist, album, song; other pages: their top 3) | Rounds 1, 3 |
| Stats pages | Swipe only, no switcher; the sliding title and dots stay | Round 3 |
| Search before typing | Genre cards 3 across. Scrolling hides the keyboard; a pull at the top or a tap on the field brings it back | Rounds 1, 3 |
| Settings home | Today's rows (no search field) plus an account card on top: picture, name, @username, then "0.4 GB of 1 GB used". No quick switches | Rounds 1, 3 |
| Setting rows | On/off is a switch on the row; a page only for a setting with several parts | Round 1 |
| Action buttons | Solid accent capsule with the glass sheen (`.universal`). The empty Library's two pills use it too (owner, Dec 8) | Rounds 1, 5 |
| Menus | Today's grouped menus; no row of 4 icons | Rounds 1, 3 |
| Page switching | Library, Social, Settings and Stats keep the sliding title and dots; Search keeps its scope switcher | Rounds 1, 3 |
| Sheets | Today's. Import audio opens the Files picker straight away (no sheet; LibraryView.swift:291) | Round 1 |

## Round 2 (round-2.html, published as the UI Library link, Dec 7)
Owner (Dec 7): "Only artifacts for me to review nothing in the actual code". No app code changes from this work.
Every Today comes from the code (two read-only code reads, Dec 7). Picks shown built next to Today: Library shelves, playlist full-detail rows, Settings account card, empty Library Import audio button.
Open questions: album page scrolled down (side header, version swipe only at the top), pinned first tap plays (how the playing pin shows), Stats graph button, Stats page switcher (top or bottom, the Search switcher look), Library artist page (tabs or one timeline, both with a year index), Search cards before typing (keyboard up or down), menus (row of 4 icons or row of 3 with names, one album menu everywhere).
Notes are in the artifact database under page `round2`.

## Round 3 (round-3.html, published as the UI Library link, Dec 7)
Built from the owner's round 2 notes, still artifacts only.
Settled: Stats pages swipe only (no switcher); menus keep today's rows (no row of 4 icons); album page has no side header (the music bar already shows the song).
Built: pinned first tap only plays, the pin and the album row show the album view's EqualizerBars (AlbumSongRow.swift:274); Stats chart button turns every page into its graph, and holding the bars shows a card pointing at that day (Overview: top artist, album, song; other pages: top 3 of that page); Search genre cards 3 across, scrolling hides the keyboard, a pull at the top or a tap on the field brings it back; playlist rows put the length next to the download ring; Settings account card with Apple's proportions ("@username", then "0.4 GB of 1 GB used", no parentheses); empty Library with no pencil (Edit Pins moves to the album long-press menu) and New Playlist in place of See All.
Open: album page scrolled down (wheel buttons Shuffle, Edit, Download in the right pill, or their own pill after Back); pins See All (link alone or a Pinned heading); artist page + for a new group (after the tabs or in the top bar). The artist page opens on All (every release by year), then Albums, Singles & EPs, Compilations, Features, Side Projects (Side Projects dropped Dec 8: "it's a weird label u invented").
For the app change later: a gate test that pins show EqualizerBars (owner: "make a test too").
Notes are in the artifact database under page `round3`.

## Round 4 (round-4.html, published as the UI Library link, Dec 7)
From the owner's round 3 notes, still artifacts only.
Settled: artist page + stays in the top bar; Pinned keeps no heading and has no link on the page; round 3 builds with no notes stay as built.
Built: Pin History in a pin's long-press menu. The menu is today's LocalAlbumMenu (or PlaylistMenu / ArtistMenu) with Edit Pins and Pin History added next to Unpin. Pin History lists the current pins and older ones (pin one again, max 8). Edit Pins wiggles the pins for dragging; the check ends it.
Open: album page buttons now fly from the wheel into the top bar as the wheel slides under it, and back on the way up (Edit comes out of the wheel's middle, since it sits on the wheel's back side); A into the right pill, B into their own pill (owner noted B, A not deleted). Empty Library: A just the message (icon, "No music yet", one line, Import audio), B the same plus a gray New Playlist tile under Playlists.
Notes are in the artifact database under page `round4`.

## Round 5 (round-5.html, published as the UI Library link, Dec 7)
From the owner's round 4 notes, still artifacts only.
Settled: album page buttons fly into the right pill (B, their own pill, deleted). Empty Library: the owner meant A, just the message, not the New Playlist tile (Dec 7: "I don't want a new playlist square I selected the wrong one for the library no songs state").
Built: the message with two pills in the Shuffle/Play look (owner's note), Import Audio and New Playlist. In the app these are `ActionPill(transparent: true)` side by side, as `AlbumActionRow` draws them for an album with no download button and the Queue tab's Files pages (DirectoryListingView.swift:16). ActionPill's label is an HStack, so it already passes the text-button gate. New Playlist asks for a name (PlaylistsView's alert: Name, Cancel, Create) and adds no square.
Dec 8: owner OK'd round 5 ("we good") and asked for the two buttons red (universal style) and the changes implemented in the app. Open: the labels are in title case (Import Audio); the floating pill says "Import audio" today (LibraryView.swift:291), so the two should match once the owner picks.
Also on the page: the whole library so far (the 20 decisions above), each with a note box.
Notes are in the artifact database under page `round5`.

## Built in the app (Dec 8)
Owner (Dec 8): "we good", make the empty Library's two buttons red, then build the changes. Sonnet helpers wrote every decision into the app on this branch (Linux, not compiled; TODO.md "UI library" lists what to check on the phone). Side Projects was dropped from the artist tabs (owner: a label I made up). The Settings storage line waits on migration 20261208100000 (my_storage), not live yet.

## Found in the code (Dec 7)
173 hand-set font sizes (~25 values) and ~15 corner radii outside the shared pieces. After the picks: a small set of type and radius tokens, and a gate rule against raw sizes.

## UI Lab round 1 (lab.html): waiting on keeps
Owner (Dec 7): "I want u to build experimental ui".
Experiments: record crate, color wall, mood pad, dial player, type to play, listening river, queue deck.

## Notes
Both pages load notes.js: a verdict (lab only: Keep it / Take a part / Not this), pins on the exact spot of a phone, and a free note. Notes save on the device and to each artifact's database, collection `notes`, docs `<page>--<item>`; read them with db_list.
Delete: every concept has a trash button (both pages). Deleted items hide for good on that device and save to the database with deleted: true; drop them from the next round.
