# Research brief: free, durable search ranking + metadata + audio for an Apple Music client

> Everything below the line is the prompt. Paste it as-is into the research agent.

---

You are a research agent with web access and the ability to make HTTP requests. Your job is to find **verified** ways to obtain music search results, metadata and playable audio for a native iOS client, without user accounts, without paid plans, and without DRM circumvention. Prefer an honest "impossible, here is the measurement" over a plausible-sounding suggestion. Every claim must carry evidence.

## 1. The product

A native iOS Swift app that replicates the Apple Music experience. A user types a query, we show one merged result list, and tapping a row plays audio. Audio comes from whatever source we can legally reach for free; metadata and ordering should be as good as the real Music app's.

Hard constraints:

- Native iOS client, plain `URLSession`. No server of ours, no proxy we host.
- **No user login of any kind**, no OAuth consent screen, no Apple Music / Spotify / Tidal subscription.
- A **free** client key is acceptable (e.g. Last.fm API key, Spotify client-credentials) but no paid tier, no business verification, no per-seat licensing.
- No DRM circumvention, no cracked keys, no credential sharing.
- Durability matters more than perfection: we want graceful degradation, not a single source whose death breaks search.

## 2. Architecture it must fit

- **Rows**: `MediaItem` records built by providers — iTunes Search API (`itunes.apple.com/search`), Deezer (`api.deezer.com`), an Audius search, and a YouTube-backed source module. Each row carries a stream URL, so every result is playable.
- **Ranking**: rows are merged one-per-recording by an identity key (normalized title + leading artist), then ordered by an "ordering authority". Currently Apple's own search page, scraped.
- **Identity**: title normalisation strips release qualifiers (`(Remastered 2009)`, `(Deluxe)`, `(feat. X)`) but keeps recording variants (`(Remix)`, `(Live)`, `(Acoustic)`), so a remix stays its own row.
- **Index ≠ playback**: a row's metadata can come from Apple while its audio comes from a different source; a resolver upgrades a 30-second preview to a full-length stream when a module is installed.

## 3. Already solved — do not re-research

1. **Apple's real search ordering is scrapeable, free, no key.** `GET https://music.apple.com/us/search?term=<q>` with a desktop Safari User-Agent returns a server-rendered page containing `<script type="application/json" id="serialized-server-data">`. Inside: `data[0].data.sections[]`, each with `items[]` carrying `title`, `subtitle` (`"Song · The Weeknd"`, note the narrow no-break space U+202F), `contentDescriptor.identifiers.storeAdamID`, `artwork.dictionary.url`, `itemKind`. Measured: **58,359 bytes compressed, 0.56 s** for `blinding lights`. Section ids: `top-search-section - top` (mixed kinds, the app's primary ordering), `track-section - song` (songs only), plus artist/album/playlist/video sections. ~21 items per section.
   → This is the *only* free source we found whose order matches the real Music app. Verified: `blinding lights` → "Blinding Lights — The Weeknd" first; `take on me` → "Take On Me — a-ha" first. The public `itunes.apple.com/search` API disagrees badly (returns the *Remix*, then Teddy Swims, All Time Low, KIDZ BOP).
2. **That page has no audio and thin metadata.** Measured on the full 493 KB payload: `previewUrl` 0 occurrences, `.m4a`/`.mp3` 0, `playParams` 0, `streamUrl` 0, `hls` 0; and for song items, no album, year, genre or duration (top-level keys are only `artwork`, `artworkTreatment`, `contentDescriptor`, `headline`, `id`, `itemKind`, `pauseAction`, `playAction`, `resumeAction`, `segue`, `showExplicitBadge`, `subheadline`, `subtitle`, `title`). `playAction` is a UI command writing to `RecentlySearchedItems`, not a stream.
3. **The ids bridge to full rows.** `GET https://itunes.apple.com/lookup?id=<a,b,c>` (comma-separated, verified 60 ids in one call → HTTP 200) returns `trackName`, `artistName`, `collectionName`, `trackTimeMillis`, `primaryGenreName`, `releaseDate`, `artworkUrl100`, `previewUrl` for each id. This is how Apple's ranking becomes Apple's rows.
4. **Dead ends, already measured — do not retry these:**
   - `amp-api.music.apple.com/v1/catalog/us/search` → **401** with no token; also 401 with `Origin`/`Referer` set to music.apple.com. `amp-api-edge.music.apple.com` → same 401. No inline JWT found in the HTML of `/us/browse` or `/us/search`.
   - `open.spotify.com/search/<q>` is **client-rendered**: 200, 165,272 B, **0** `spotify:track:`, 0 `__NEXT_DATA__`, `seoExperiments` = `{"search":{}}`. Same for Googlebot UA. Spotify's search page is unscrapable.
   - `open.spotify.com/get_access_token?reason=transport&productType=web_player` → **403 URL Blocked**. `POST clienttoken.spotify.com/v1/clienttoken` → 200, **0 bytes**.
   - Odesli/Songwhip mapping: `401 PUBLIC_API_ACCESS_DEPRECATED` / 404. MusicBrainz → Spotify relations returned **0/10**. iTunes `?isrc=` lookup → 0 results. ListenBrainz lookup → 401.
   - Spotify lyrics and Apple Music lyrics are both gated (subscriber/TOTP) — proven, closed.
   - Apple Music lyrics via `amp-api` are subscriber-gated.

## 4. Open questions — answer in this priority order

For each, give: the exact endpoint/technique, a **reproducible command** (`curl`), a real response sample (trimmed), measured latency and byte size, a rate-limit estimate, an honest fragility assessment (what breaks and how we'd detect it), and a recommendation for whether we should adopt it.

### A. Apple, deeper — highest value, since Apple is both our ranking and metadata authority

A1. Does Apple's web app talk to a **JSON** endpoint we can reach? The page embeds its own request URL: `https://amp-api-edge.music.apple.com/v1/catalog/us/search?art[url]=f&format[resources]=map&l=en-US&limit=21&platform=web&term=blinding%20lights`. We get 401 with no token. **Does `music.apple.com`'s JS bundle contain a public developer token** (a JWT, `eyJ…`, typically in `/assets/index-*.js`)? If so: what is the exact asset URL, is the token storefront-independent, how long does it live, and how does it rotate? Is embedding a token from a public web bundle acceptable/stable, and is there a *legitimate* self-signing route (MusicKit identifier + private key) — does that require a paid Apple Developer membership?
A2. Is there a **lighter or cleaner SSR variant** of the search page — e.g. `?_data=`, `?format=json`, an `Accept: application/json` mode, the `/us/search/suggestions` endpoint, or the `pageUrl` with a `media-user-token` cookie — that returns just the ranked JSON instead of an 844 KB HTML shell?
A3. Is any **other Apple surface server-rendered and richer** per song? Check `https://music.apple.com/us/song/<slug>/<id>`, `/us/album/<slug>/<id>`, and `/us/artist/…`. Specifically: does the song page carry duration, genre, album, release date, a preview URL, or lyrics? Is its payload stable?
A4. **Pagination**: can we get past ~21 results from the web search (a `limit`/`offset`/`page` param the SSR honours)? Does a storefront parameter (`/gb/`, `/jp/`) change the result set, and can we pin one?
A5. Is there **any parameter combination** that makes `itunes.apple.com/search`'s ordering match the app — e.g. `attribute=songTerm`, a different `entity`/`media`/`country`, an undocumented `sort`? Or is its relevance model simply different and unfixable?

### B. Ranking authorities we can reach for free

The problem ranking must solve, concretely: for the query `blinding lights` (no artist), Apple's *ranked* list has the canonical original first, but the **public search API puts a remix first and covers next, with the original only at position 8**. A good authority must identify **the canonical recording** and rank it first. Apple's own page does; everything else must be tested against that.

B1. **Last.fm**: do `track.getInfo` / `track.search` work with an API key and **no signature**? What are the free rate limits? Is `listeners` / `playcount` a reliable canonicity signal? Test it against these queries and report the top 5 with scores: `blinding lights`, `bohemian rhapsody`, `yesterday`, `take on me`, `1 2 3 4 5 6`.
B2. **Deezer**: what exactly is the `rank` field — its scale, whether it is global or per-market, and how often it updates? Measured: `api.deezer.com/search?q=blinding lights` gives the Weeknd's original `rank = 984833` versus covers at 556,031–627,527, and Deezer's own result order already puts the original first. Is `rank` usable as a cross-provider popularity prior?
B3. **Spotify client-credentials in 2025/2026**: can an individual still obtain a free Client ID/Secret without a paid plan or a registered business? Has the ToS changed for this use? We have the integration code written — tell us whether to ship it.
B4. What other free popularity/authority signals exist that we can blend: MusicBrainz release-group `first-release-date`, ListenBrainz popularity, Wikidata, official chart feeds, Apple's own RSS (`itunes.apple.com/…/rss/topsongs/…`), YouTube view counts? Which is the cheapest, most reliable "this is the canonical/original version" prior?
B5. Is there a free API that directly answers **"is this the original release or a cover/remix?"** (e.g. MusicBrainz release-group with earliest date, AcoustID fingerprint match against a canonical recording)?

### C. Playable audio — our standing blocker

C1. Enumerate free, **no-account, full-length** audio sources reachable from iOS `URLSession`: we already use Audius. Evaluate Internet Archive audio, Jamendo, Free Music Archive, ccMixter, Bandcamp embeds/previews, SoundCloud's API/free tier, Mixcloud, radio stream directories, any open HLS/DASH catalog. For each: key required? full-length or preview? catalogue relevance to mainstream music? legal/longevity risk? direct URL obtainable without a web session?
C2. Is there **any** free no-account source of full-length mainstream music, or is the honest answer "no — only 30-second previews and independent-artist catalogues"? Give the measurement that supports your conclusion.
C3. Are there preview endpoints we have missed that give **more than 30 seconds** — e.g. Apple's `previewUrl` variants, Deezer's `preview` at other bitrates, or per-storefront differences?

### D. Word-level (karaoke) lyrics

D1. The **AMLL TTML database** (`https://raw.githubusercontent.com/amll-dev/amll-ttml-db/main/am-lyrics/<appleSongId>.ttml`, CC0, word-timed via `itunes:timing="Word"`) works but measured only **6/15** on Western pop. Is there a **bulk archive** (tarball/clone size) so we can index it locally instead of one request per song? What is the full coverage count, and does an index API exist besides `POST https://amlldb.bikonoo.com/api/search-lyrics` (title-only `{"query": …}` → `amIds`/`spotifyIds`/`ncmIds`/`qqIds`/`file`/`platform`)?
D2. Which other sources give **word/syllable-level** timing for free — Unison (`https://unison.boidu.dev/lyrics?v=<youtubeVideoId>`, no key, returns `format:"ttml"`, `syncType:"richsync"`), QQ Music (`c.y.qq.com/lyric/fcgi-bin/fcg_query_lyric_new.fcg?songmid=…`, requires only `Referer: https://y.qq.com/`), LRCLIB (line-level only)? Any others with documented, stable access?

### E. Durability engineering

E1. Given that our Apple dependency is **one `<script id="serialized-server-data">` blob in an SSR page**, how should we detect breakage and auto-fall-back? Is there a second independent free source of Apple-quality ordering to fail over to?
E2. What are realistic per-host rate limits and etiquette for `itunes.apple.com` (search + lookup), `music.apple.com`, `api.deezer.com`, `api.audius.co`, `ws.audioscrobbler.com`? We currently debounce searches 300 ms, cache per query, and batch lookups; we would like a defensible budget per user action.
E3. Is there a documented, supported Apple endpoint we have overlooked that gives ranked catalog search **without** a developer token — Apple's RSS feeds, `itunes.apple.com/search` with `lang`, the MusicKit JS "public" mode, or something in `music.apple.com`'s network surface?

## 5. Evidence standard — this is what we will check first

- **Measured vs assumed must be labelled.** "I ran this curl on <date> and got <result>" beats "this should work".
- Include the **exact command** and the **exact response** (trimmed to the relevant fields). Report HTTP status, response size, and latency where relevant.
- **Byte counts and counts of matches**, not impressions. If you claim a page contains data, give the count: `grep -c 'previewUrl'`.
- **Distinguish** "endpoint exists" from "endpoint returns what we need" from "endpoint is stable enough to ship". Rank your recommendations by that.
- If you could not verify something, say so explicitly and say what would verify it.
- Test against a **real corpus**. Use these queries, whose correct Apple order we have already measured:
  | query | Apple's #1 (the real Music app) |
  |---|---|
  | `blinding lights` | Blinding Lights — The Weeknd |
  | `take on me` | Take On Me — a-ha |
  | `bohemian rhapsody` | Bohemian Rhapsody — Queen |
  | `yesterday` | Yesterday — The Beatles |
  | `get lucky daft punk` | Get Lucky — Daft Punk |
  | `1 2 3 4 5 6` | 1-2-3-4-5-6 — Rocket Juice & The Moon |
  Any ranking proposal must be scored against this table, and any audio proposal must be played end to end.

## 6. Output format

1. **Verdict first** — for each of the five groups (A–E), one line: adopt / already have / dead / unknown, with the single strongest piece of evidence.
2. **Findings table**, one row per finding: what it gives us · endpoint or technique · evidence (command + measured result) · cost (requests, bytes, latency) · rate limit · fragility (what breaks it, how we'd notice) · confidence (measured / strong inference / guess).
3. **Recommended integration** — for each adopted finding, where it belongs in our code: `AppleSearchRanking.swift` (ordering scrape), `AppleStoreLookup.swift` (id → row), `SearchService.swift` (fan-out, merge, rank), `CatalogMerge.swift` (identity/merge), `CatalogProviders.swift` (providers), `PlaybackResolver.swift` (preview → full-length), `LyricsService.swift` (lyrics chain).
4. **Dead ends you confirmed**, so we don't retry them.
5. **Highest-leverage unanswered question** — if you could only continue on one thread, which and why.
