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

## Decisions

| Element | Decision | From |
|---|---|---|
| Action button look | A (Today): solid accent capsule, glass sheen (`.universal`) | Round 1 button picker |
| Library home | Shelves | Structure pick. Pin: titles faded "so soon" while they had room (the mock faded every title; fixed by rule 6) |
| Search | Browse first: cards show before you start typing | Structure pick + pin |
| Item menu | Grouped, as the app already is | Structure pick ("Already grouped"). Open: the 4-action row from option B "could be useful" |
| Page switching | Segmented, but sliding titles also work: depends on the place | Structure pick + note. Page header: "Chips > dots but it depends" |
| Album actions | Keep the app's button carousel | Pin on A: "We have carousel for these buttons though"; B and C deleted |
| Download state | Keep Today | All three deleted |
| Sheet | Keep Today | B and C deleted. Answered: there is no Import audio sheet; one tap opens the Files picker (LibraryView.swift:291) |
| Section header | Keep Today: title on the left, gray "See All ›" on the right (LibraryHome.swift:3); the title opens nothing | Pin on B: "Don't we have a arrow to open it"; C deleted |
| Empty state | Today's text plus an Import audio button below it, no icon | Pin on A; B and C deleted |
| Settings home | Keep Today's rows (no search field in the app) and add an account card on top; no quick switches | Pins on B ("This is how it's rn") and C |
| Setting rows | On/off settings are a switch on the row (no menu); a page only where a setting has several parts | Pin on C |
| Album and playlist tiles | No play button on tiles in album or playlist lists. A pinned item plays on the first tap and opens on the second | Pin on album tile C |
| Song rows | Depends on the place. Playlists get the full-detail row; album art only in playlists | Pins on song rows A, B, C |
| Album page | Keep Today; when scrolled down, the header becomes the side header (small art beside the title), and the regular/deluxe swipe is off while scrolled down | Pin on B; C deleted |
| Artist page | Tabs, but different tabs from round 1's. Idea: a year index on the right edge to jump through eras (like App Library) | Pins on B and C |
| Stats overview | A button in the top bar opens a graph view (not always on screen) | Pin on B; C deleted |
| Library home Today pill | Floating buttons stay solid: the star circle and Import audio pill already are (UniversalButton.swift:7); round 1 drew the pill see-through by mistake | Pin on Library home A |

## Round 2 (round-2.html, published as the UI Library link, Dec 7)
Owner (Dec 7): "Only artifacts for me to review nothing in the actual code". No app code changes from this work.
Every Today comes from the code (two read-only code reads, Dec 7). Picks shown built next to Today: Library shelves, playlist full-detail rows, Settings account card, empty Library Import audio button.
Open questions: album page scrolled down (side header, version swipe only at the top), pinned first tap plays (how the playing pin shows), Stats graph button, Stats page switcher (top or bottom, the Search switcher look), Library artist page (tabs or one timeline, both with a year index), Search cards before typing (keyboard up or down), menus (row of 4 icons or row of 3 with names, one album menu everywhere).
Notes are in the artifact database under page `round2`.

## Round 3 (round-3.html, published as the UI Library link, Dec 7)
Built from the owner's round 2 notes, still artifacts only.
Settled: Stats pages swipe only (no switcher); menus keep today's rows (no row of 4 icons); album page has no side header (the music bar already shows the song).
Built: pinned first tap only plays, the pin and the album row show the album view's EqualizerBars (AlbumSongRow.swift:274); Stats chart button turns every page into its graph, and holding the bars shows a card pointing at that day (Overview: top artist, album, song; other pages: top 3 of that page); Search genre cards 3 across, scrolling hides the keyboard, a pull at the top or a tap on the field brings it back; playlist rows put the length next to the download ring; Settings account card with Apple's proportions ("@username", then "0.4 GB of 1 GB used", no parentheses); empty Library with no pencil (Edit Pins moves to the album long-press menu) and New Playlist in place of See All.
Open: album page scrolled down (wheel buttons Shuffle, Edit, Download in the right pill, or their own pill after Back); pins See All (link alone or a Pinned heading); artist page + for a new group (after the tabs or in the top bar). The artist page opens on All (every release by year), then Albums, Singles & EPs, Compilations, Features, Side Projects.
For the app change later: a gate test that pins show EqualizerBars (owner: "make a test too").
Notes are in the artifact database under page `round3`.

## Round 4 (round-4.html, published as the UI Library link, Dec 7)
From the owner's round 3 notes, still artifacts only.
Settled: artist page + stays in the top bar; Pinned keeps no heading and has no link on the page; round 3 builds with no notes stay as built.
Built: Pin History in a pin's long-press menu. The menu is today's LocalAlbumMenu (or PlaylistMenu / ArtistMenu) with Edit Pins and Pin History added next to Unpin. Pin History lists the current pins and older ones (pin one again, max 8). Edit Pins wiggles the pins for dragging; the check ends it.
Open: album page buttons now fly from the wheel into the top bar as the wheel slides under it, and back on the way up (Edit comes out of the wheel's middle, since it sits on the wheel's back side); A into the right pill, B into their own pill (owner noted B, A not deleted). Empty Library: A just the message (icon, "No music yet", one line, Import audio), B the same plus a gray New Playlist tile under Playlists.
Notes are in the artifact database under page `round4`.

## Found in the code (Dec 7)
173 hand-set font sizes (~25 values) and ~15 corner radii outside the shared pieces. After the picks: a small set of type and radius tokens, and a gate rule against raw sizes.

## UI Lab round 1 (lab.html): waiting on keeps
Owner (Dec 7): "I want u to build experimental ui".
Experiments: record crate, color wall, mood pad, dial player, type to play, listening river, queue deck.

## Notes
Both pages load notes.js: a verdict (lab only: Keep it / Take a part / Not this), pins on the exact spot of a phone, and a free note. Notes save on the device and to each artifact's database, collection `notes`, docs `<page>--<item>`; read them with db_list.
Delete: every concept has a trash button (both pages). Deleted items hide for good on that device and save to the database with deleted: true; drop them from the next round.
