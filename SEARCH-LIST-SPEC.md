# Search results: one list

**Status: implemented and installed** — since superseded in parts (native
`UIButton`+`UIMenu` context menus, artist/playlist rows open real views; see
Known deviations). `SearchService.rows` / `SearchService.SearchRow`
build one list; `SearchView.rowView` draws it; `AppleSearchRanking.catalogItems`
supplies the ranked spine. Verified against live pages: `blinding lights` → 20 rows
(song, artist, song, music video, song, playlist, song …), `music` → 24 rows
starting playlist then the Carti album, `take on me` → 20 rows.

## Decisions taken while building it

- **Spine = `top-search-section` only**, in Apple's order, every kept kind. It is
the one list Apple orders across kinds, so it *is* the design.
- **Fill** from per-kind sections only for kinds the spine never mentioned
  (artist/playlist/musicVideo), capped at 6 — Apple's per-kind sections hold 21
  each, and pouring those in gave 21 artists for the query "music".
- **Songs and albums are never filled** from those sections: our providers and
  the album search already supply every one of them, deduplicated and playable.
- **A ranked song we cannot match is dropped**, not shown. Apple may rank a
  pressing we hold no row for, and a dead song row among playable ones is worse
  than a gap.
- **Match order**: store id first (exact), then identity key. Unmatched rows of
  ours follow the spine in provider order, so a playable row is never hidden
  just because Apple's page stops at 21.
- **3-dot on every kind except albums** (chevron instead); inert rows get
  "Open in Apple Music" so the menu is not empty. (Later: menus are now native
  `UIButton`+`UIMenu` context menus, and artist/playlist rows have real
  destinations, so the inert-row filler is gone.)

## Known deviations / still open

- **Video thumbnails are square-cropped.** Artwork is *requested* at the source
  aspect (600×310 for a 1776×918 video) but `ArtworkView` is square-only, so the
  trace's 299×168 wide thumb needs a wide variant of that view.
- **Suggestion rows are unsourced.** `suggestion` appears 0 times in the page
  payload; sections are only top/artist/album/track/playlist/radio/video/
  category/curator. Needs an endpoint hunt.
- **Playlist and artist rows are inert.** Fixed — artist rows open
  `OnlineArtistView` (trace-matched page: video banner + ⓘ facts), playlist
  rows open the real playlist view. Kept for the record, the data paths that
  made it possible: artist via
  `lookup?id=<artistID>&entity=song|album` (verified: returns songs and albums
  with year + track count), playlist via the server-rendered
  `music.apple.com/us/playlist/…/pl.…` page (verified: 80 KB compressed, a
  `track-list` section of 119 song items, ids feeding `AppleStoreLookup`).
- **Album rows have no 3-dot menu**, since `OnlineAlbum` carries no track list —
  an "Add to Playlist" would need a fetch first.

---

Decided from `~/Downloads/apple music clone/Apple Search REsults.svg`, which is
traced from the official Apple Music app — so its geometry is a measurement of
the real thing, not a designer's approximation. Where our current UI disagrees
with it, the trace wins.

## Shape

**One flat list.** No "Albums" section, no "Results" section. Songs, albums,
singles, artists, playlists and music videos are interleaved in one list, in
Apple's own order, separated by equal-weight hairline dividers.

Currently there are two, from two code paths:
- `SearchService.albums` (filled by `albumFanOut`) → `Section("Albums")`, `Views/PlaceholderViews.swift:409-421`
- `SearchService.sections` → the results section, `Views/PlaceholderViews.swift:425+`

## Rows

| kind | artwork | subtitle | tap | 3-dot |
|---|---|---|---|---|
| `song` | 49×49 | `Artist, Album` | plays (queues the list) | **yes** |
| `album` | 168×168 | `Album · Artist` (see note) | opens `OnlineAlbumView` | **no** |
| `playlist` | 168×168 | `Playlist · Curator` | opens the playlist view | **yes** |
| `artist` | circular | `Artist` | opens `OnlineArtistView` | **yes** |
| `musicVideo` | 168×168 (source art is 1776×918 — wide) | `Music Video · Artist` | nothing (for now) | **yes** |

The trace's own subtitle strings, read from its layer ids: `MUSIC` /
`Album · Playboi Carti` for the three album rows, and
`California Gurls (feat. Snoop…` / `Music Video · Katy Perry & Snoop…` for the
video row. Note the trace keeps the middle dot as its own layer, explicitly
named `". (not a period)"` — it is a U+00B7-style separator, and the space
around it is a narrow no-break space (U+202F), which is exactly what Apple's
search payload uses in `subtitle`.

No chevron on inert rows (they don't navigate); the trace's chevrons sit on the
album and video rows, and only the album one leads somewhere today. (Later:
artist and playlist rows navigate too — to `OnlineArtistView` and the real
playlist view, still chevron-less; the video row remains inert.)

## Geometry

From the trace's rects, ÷3 for points on a 390 pt-wide screen:

| element | trace (px) | points |
|---|---|---|
| search field | x60 y141 w1050 h144 | x20 y47 w350 h48 |
| suggestion row icon | 49×49 at x66 | 16×16 at x22 |
| suggestion row text | x137 | x46, rows 52 pt apart |
| divider | x60 w1062 h3 | x20 w354 h1 |
| big row art | 168×168 at x60 | 56×56 at x20 |
| big row title | x265-268 h34 | x88, ~16-17 pt |
| big row subtitle | x265 h29 | x88, ~13-14 pt |
| big rows apart | 228 px | 76 pt |
| chevron | 20×35 at x1088 | ~7×12 at trailing 20 |
| song row art | 49×49 at x66 | 16×16 at x22 |

## Where the rows come from

Apple's `top-search-section` already returns all five kinds **in one ranked
order**, each with `storeAdamID`, `title`, `subtitle` and artwork:

- `song` — from our providers, ranked by Apple's order, plus `AppleStoreLookup`
  for ranked ids the search API didn't return.
- `album` — `albumFanOut` (iTunes + Deezer), ranked by Apple's order, plus the
  same lookup for ranked album ids.
- `playlist`, `artist`, `musicVideo` — **materialised directly from the scrape**.
  They are inert, so they need no provider: title, subtitle and artwork are all
  already in the payload we fetch. (Later: artist and playlist rows are no
  longer inert — they open real views; the payload still supplies
  title/subtitle/artwork.)

Verified id shapes: song `1488408568`, album `1488408555`, artist `479756766`,
musicVideo `1495409676`, playlist `pl.88bc653184544ac5a3c88b4e92f8199d`.

`AppleSearchRanking.parse` currently drops everything where
`contentDescriptor.kind != "song"` — lifting that filter, while keeping the kind
and the order, is the first step.

## Open

- **Suggestion rows have no source.** `suggestion` appears **0** times in the
  page payload, and the page's sections are only top/artist/album/track/
  playlist/radio_show/radio_episode/station/music_video/video_extra/category/
  curator. The trace's `music videos`, `musicals`, `musica cristiana` are real
  Apple suggestions and need a separate endpoint hunt before they can be shown.
- **3-dot menu contents are unspecified.** Resolved — every menu'd row uses a
  native `UIButton`+`UIMenu` context menu (not a SwiftUI `.contextMenu`), and
  the dots are fixed-position white. Songs and albums reuse the context menus
  from elsewhere in the app.
