What this repo does: `AppleMusicReplica` is a native macOS SwiftUI app that recreates Apple Music. It searches several catalogs (Apple's iTunes API, Deezer, Audius, and JavaScript modules), merges the same recording from different sources into one row, and plays previews, full streams, music videos and synced lyrics. The files in this slice are the search layer: catalog providers, Apple's web-page scraping (ranking, playlists, artist pages, suggestions) and the identity rules that decide when two rows are the same song.

Load assumed: one person on one Mac, typing into search and opening artist and playlist pages. One search returns tens of rows; one page fetch is tens to hundreds of kilobytes. There is no server, no shared state and no many-user concurrency to design for, so "scale" here means repeated network calls and work on the main thread, not database races.

## Must fix

1. **Apple's ranked list disappears when the page ranks no songs** (`AppleMusicReplica/Backend/Search/AppleSearchRanking.swift:L90-99`)
   - **What this is:** `snapshot()` fetches Apple's server-rendered search page and returns two things: the song ordering and the mixed list of songs, albums, playlists and artists.
   - **Problem:** It throws both away when `scraped.order.isEmpty`, and the ordering only ever contains songs. A query whose results are an album, a playlist or an artist returns an empty `Snapshot`, even though `catalogItems` parsed rows. The empty result is also not cached, so the next keystroke scrapes Apple again.
   - **Fix:** Return the scraped snapshot when either field has content, and cache the truly empty result too: `if scraped.order.isEmpty && scraped.items.isEmpty { return empty }`, then `cache.set(scraped, for: key)`.
   - **If we skip it:** Whole classes of search show none of Apple's own rows, and repeated searches keep paying for the same page.

2. **Songs that differ only after a spaced dash collapse into one** (`AppleMusicReplica/Backend/Search/CatalogMerge.swift:L145-148`)
   - **What this is:** `normalizedTitle` removes the part after `" - "` so a remaster or radio edit merges with the album cut.
   - **Problem:** It cuts every suffix, not just release noise. "Shine On You Crazy Diamond - Part 1" and "… - Part 2" become the same key, and so do "Song - Live" and "Song". They then share one row, and the alternate audio source can point at the other recording.
   - **Fix:** Only cut the dash suffix when its words are release qualifiers (the existing `namesAnotherRecording` / `qualifiers` logic already knows them); otherwise keep the suffix in the key.
   - **If we skip it:** Search can show one version while playing another, and one recording becomes unreachable.

3. **Multi-word suggestion queries are double-encoded** (`AppleMusicReplica/Backend/Search/AppleSearchSuggestions.swift:L133-160`)
   - **What this is:** Builds the `amp-api` request that supplies the suggestion terms shown under search.
   - **Problem:** The term is percent-encoded by hand (`taylor swift` → `taylor%20swift`), then put into a `URLQueryItem`, which encodes the `%` again. Apple receives `term=taylor%2520swift`, searches for the literal text, and returns nothing.
   - **Fix:** Put the raw query in `URLQueryItem(name: "term", value: query)` and let `URLComponents` encode it once.
   - **If we skip it:** Suggestions work for one-word queries and silently stop for phrases, which is most real searches.

4. **Artist bios show escape junk instead of line breaks** (`AppleMusicReplica/Backend/Search/CatalogProviders.swift:L571-601`, branch at L586)
   - **What this is:** `parseBio` pulls the artist's editorial biography out of the page HTML for the ⓘ panel.
   - **Problem:** Its own comment says paragraph separators arrive as `\u003Cbr>`, but the parser only handles a backslash before `<`/`>`. In a JSON string, `\u003C` is the escape, so the parser appends `u003Cbr>` literally and the paragraphs run together.
   - **Fix:** Decode `\uXXXX` escapes (at least `<`, `>` and `&`) before appending, or decode the JSON string with `JSONSerialization` instead of scanning it by hand.
   - **If we skip it:** Artist bios show `u003Cbr>` where the page has paragraph breaks.

## Should fix

5. **A slow Apple page can stall every search for ten seconds** (`AppleMusicReplica/Backend/Search/AppleSearchRanking.swift:L242-267`)
   - **What this is:** The ranking scrape runs as part of a search, and the search waits for it.
   - **Problem:** `timeoutInterval` is 10 seconds. The catalog providers can answer in half a second, but the results are held until Apple either answers or times out, so one slow response freezes the whole tab.
   - **Fix:** Use a ~3 second timeout and race the ranking against a deadline so rows render without it. The race itself belongs in `SearchService` (another worker's slice).
   - **If we skip it:** Search feels broken whenever Apple is slow, which is the one thing this app cannot control.

6. **A missing artist gets a stranger's Genius bio** (`AppleMusicReplica/Backend/Search/CatalogProviders.swift:L834-870`, fallback at L857)
   - **What this is:** Genius is the fallback bio source when Apple has none.
   - **Problem:** If no search hit's artist name equals the requested name, the code returns the first artist hit of any kind. An artist Genius has never indexed gets whoever ranked first.
   - **Fix:** Return nil when no primary-artist name matches (case- and diacritic-normalized); the page already handles a missing bio.
   - **If we skip it:** The app states another artist's life story as fact.

7. **Artist pages wait for secondary data before showing anything** (`AppleMusicReplica/Backend/Search/CatalogProviders.swift:L429-475`)
   - **What this is:** One fetch builds the page: HTML, bio, shelves, then the ⓘ panel's Born/From facts.
   - **Problem:** `async let geniusBio` starts even when Apple already supplied a bio, wasting two requests per artist page. Then `await AppleSearchSuggestions.shared.artistFacts` runs before returning, so the whole page waits for a token scrape (search page, 3.3 MB bundle, probe) that only fills two footer rows.
   - **Fix:** Start Genius only in the else branch, and return the page before fetching facts; fill Born/From from a second task (that part touches `OnlineArtistView`, worker 5's file).
   - **If we skip it:** The first artist page of a session can sit on a spinner for data nobody asked for.

8. **Top Songs order picks up any track link on the page** (`AppleMusicReplica/Backend/Search/CatalogProviders.swift:L657-679`)
   - **What this is:** The Top Songs rail is ordered by scanning the page for `?i=` track links.
   - **Problem:** The scan covers the whole page, not the Top Songs shelf. A track link in an earlier shelf (Latest Release, a featured song) is read as the first top song, so the rail shows an extra song or the wrong order.
   - **Fix:** Find the "Top Songs" `<h2>` and stop at the next heading, the way `parseShelves` already slices sections.
   - **If we skip it:** Top Songs can be wrong or contain a song that is not in that list.

9. **Albums are deduplicated with the song identity rule** (`AppleMusicReplica/Backend/Search/AppleSearchRanking.swift:L168-170`)
   - **What this is:** `catalogItems` drops duplicate rows by store id and by `kind:key`, where the key is `CatalogMerge.matchKey`.
   - **Problem:** The recording key removes release qualifiers. "Abbey Road" and "Abbey Road (Deluxe)" by the same artist become one key, so Apple's two album rows collapse into one even though the store ids differ.
   - **Fix:** Apply the key-based dedupe only to `kind == "song"`; every kind is already deduplicated by id.
   - **If we skip it:** Search silently hides releases that Apple's own page shows.

10. **The token probe treats a network failure as a good token** (`AppleMusicReplica/Backend/Search/AppleSearchSuggestions.swift:L114-128, L215-219`)
    - **What this is:** Reads Apple's bearer token from the web bundle and "verifies" it by calling the suggestions API once.
    - **Problem:** `fetch` returns `[]` for transport errors and non-2xx responses, and `isAccepted` only checks that the result is not nil. A token read while the network is down, or while Apple returns 500, is therefore accepted and cached. A later 401 does clear it, but the verification is not the check it claims to be.
    - **Fix:** Give `fetch` a distinct failure value for transport/HTTP errors so only a 200 counts as accepted.
    - **If we skip it:** The first queries after a network blip can return no suggestions, and the code lies about having verified the token.

11. **Each scrape parses the same 493 KB payload twice** (`AppleMusicReplica/Backend/Search/AppleSearchRanking.swift:L269-271`)
    - **What this is:** `snapshot(in:)` reads both the song order and the mixed list out of one SSR payload.
    - **Problem:** `parse` and `catalogItems` each call `payload(in:)` and `JSONSerialization.jsonObject`, so the same half-megabyte JSON is parsed twice per scrape, on the main actor.
    - **Fix:** Parse the root object once in `snapshot(in:)` and pass it to both readers.
    - **If we skip it:** Every cache miss costs roughly double the CPU it needs, on the thread drawing the UI.

12. **Card titles keep raw HTML entities** (`AppleMusicReplica/Backend/Search/CatalogProviders.swift:L680-762`, `stripTags` at L805-811)
    - **What this is:** Artist-page shelf cards (albums, playlists, artists) are built by stripping tags from HTML.
    - **Problem:** `stripTags` does not decode entities. A card for "Simon &amp; Garfunkel" renders with the literal `&amp;`; headings decode only `&amp;`, and only in one place.
    - **Fix:** One small helper for `&amp; &quot; &#39; &lt; &gt;`, used by headings and cards.
    - **If we skip it:** Some artist-page rows show raw entity text.

13. **The matching rules and page parsers have no tests** (`AppleMusicReplicaTests/` has no reference to `CatalogMerge`, `AppleSearchRanking`, `ApplePlaylist` or `AppleSearchSuggestions`)
    - **What this is:** Music identity (`CatalogMerge`) and four HTML/JSON parsers are pure static functions.
    - **Problem:** No test fails if a remaster starts merging with a remix, if " - Part 2" starts collapsing, or if Apple changes the payload shape. These rules decide which song is shown and played.
    - **Fix:** A few fixture-based tests: remix vs remaster, a ` - Part 2` title, a saved playlist payload, and a ranking page with album-only results.
    - **If we skip it:** The next "small" normalization change can silently break search.

## Nice to have

14. **Dead `AppleArtistArtwork`** (`AppleMusicReplica/Backend/Search/CatalogProviders.swift:L315-325`) — nothing in the tree calls it, and it repeats the `og:image` scan already inline in `AppleArtistPageFetch.fetch`. Delete it, or use it from `fetch`.
15. **Dead `ApplePlaylist.row`** (`AppleMusicReplica/Backend/Search/ApplePlaylist.swift:L59-70`) — no caller; the three views build `OnlinePlaylist` inline. Delete it.
16. **`AppleStoreLookup.store` only passes through** (`AppleMusicReplica/Backend/Search/AppleStoreLookup.swift:L49-51`) — it just calls `cache.set`; call that at the one site instead.
17. **Stale comment on `CatalogItem`** (`AppleMusicReplica/Backend/Search/AppleSearchRanking.swift:L106`) — it says "Nothing reads this yet", but `SearchService` reads it at L290 and L656. The next reader may delete a used type.
18. **Explicit badge can be inherited from a neighbour** (`AppleMusicReplica/Backend/Search/CatalogProviders.swift:L748`) — it searches the wide window; check the card slice first, and fall back to the window only if the card has no badge.
19. **Two quick opens of one playlist fetch it twice** (`AppleMusicReplica/Backend/Search/ApplePlaylist.swift:L86-95`) — there is no in-flight task cache, so a second tap before the first fetch returns misses the cache. Low impact; a `Task` map fixes it.

Verdict: The core ideas are sound, but fix 1, 2, 3 and 4 first: three are user-visible today, and 2 can play the wrong recording.

Lean: -25 lines, -0 dependencies possible.

Not checked: `SearchService`, `SearchProvider` and the UI views (other workers' slices), `LRUCache` internals, the rest of the app, and no build or runtime check was possible in this read-only worker.
