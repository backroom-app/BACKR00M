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
| Sheet | Keep Today | B and C deleted. Question on A: does Import audio need a second press? |
| Section header | Keep the chevron on the title | Pin on B: "Don't we have a arrow to open it"; C deleted |
| Empty state | Today's text plus an Import audio button below it, no icon | Pin on A; B and C deleted |
| Settings home | Keep Today (search + groups) and add an account card on top; no quick switches | Pins on B ("This is how it's rn") and C |
| Setting rows | On/off settings are a switch on the row (no menu); a page only where a setting has several parts | Pin on C |
| Album and playlist tiles | No play button on tiles in album or playlist lists. A pinned item plays on the first tap and opens on the second | Pin on album tile C |
| Song rows | Depends on the place. Playlists get the full-detail row; album art only in playlists | Pins on song rows A, B, C |
| Album page | Keep Today; when scrolled down, the header becomes the side header (small art beside the title), and the regular/deluxe swipe is off while scrolled down | Pin on B; C deleted |
| Artist page | Tabs, but different tabs from round 1's. Idea: a year index on the right edge to jump through eras (like App Library) | Pins on B and C |
| Stats overview | A button in the top bar opens a graph view (not always on screen) | Pin on B; C deleted |
| Library home Today pill | A see-through pill over art "isn't readable": floating pills over busy content need a readable background | Pin on Library home A |

## Found in the code (Dec 7)
173 hand-set font sizes (~25 values) and ~15 corner radii outside the shared pieces. After the picks: a small set of type and radius tokens, and a gate rule against raw sizes.

## UI Lab round 1 (lab.html): waiting on keeps
Owner (Dec 7): "I want u to build experimental ui".
Experiments: record crate, color wall, mood pad, dial player, type to play, listening river, queue deck.

## Notes
Both pages load notes.js: a verdict (lab only: Keep it / Take a part / Not this), pins on the exact spot of a phone, and a free note. Notes save on the device and to each artifact's database, collection `notes`, docs `<page>--<item>`; read them with db_list.
Delete: every concept has a trash button (both pages). Deleted items hide for good on that device and save to the database with deleted: true; drop them from the next round.
