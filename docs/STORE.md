# One Store for caches

Every cache in the app goes through `Store<Key, Value>` in `AppleMusicReplica/Backend/Store/`. Gate: `scripts/one-store.sh`.

## Shape
- `Store` is a main-actor class. Screens are main-actor too, so they can ask it synchronously while drawing their first frame. An actor front would make every question `await`, which a view's `init` cannot do.
- Disk work runs on `StoreDisk`, a background actor. Main never reads, decodes, encodes or writes a file.
- Memory is the shared `LRUCache` (bounded by `memoryLimit`).
- Disk is one JSON file per key under `Caches/<name>/`. Writes are queued in order, so the newest snapshot always lands last.
- Each file carries `version` and `savedAt`. A file with another version, older than `discardAfter` (30 days), or unreadable is deleted when read.
- `isFresh(value, age)` says whether a value is still good; `shouldSave(value)` says whether it is worth keeping on disk.

## Calls
- `cached(key)` -> `.fresh(v)`, `.stale(v)` (shown while a refresh runs) or `.notReady`. Memory only, never blocks.
- `value(key, onUpdate:, load:)` async: fresh memory -> disk (off main) -> `load`. One load per key at a time: a second caller joins the running one. A stale copy and every `load.publish(partial)` go to `onUpdate`, so a screen fills in while the load runs.
- `put(value, for:)`, `invalidate(key)` (memory now, disk in order), `flush()` (waits for queued writes).

## A screen using it
```swift
init(artist: OnlineArtist) {
    content = SearchService.shared.cachedArtistContent(for: artist).value
}
.task { content = try? await SearchService.shared.artistContent(for: artist) { content = $0 } }
// nil content = "not ready": draw the empty page, never a disk read.
```

## First user: the artist page
`SearchService.artistPages` (name `ArtistPages`, 30 in memory, fresh for 30 min with Apple's page, saved only when Apple's page landed). The old `ArtistPageStore`, `ArtistLoad`, `artistCache` and `artistLoads` are gone. Old saved pages have no version, so they are deleted on first read and fetched again once.

## Moving the rest, one per commit
1. Pick one site from `scripts/one-store.baseline` (or a hand-made dictionary cache from the cache audit).
2. Make one `Store` for it with the old size and freshness, move its loader into `load:`, and switch its screen to `cached` + `value`.
3. Delete the old cache code and its line from the baseline (`scripts/one-store.sh --write-baseline`), run the gate, commit.
4. When no `LRUCache` user is left outside `Backend/Store/`, move `LRUCache.swift` into `Backend/Store/`.

Suggested order: Album header file info (`AlbumQuality`), lyrics (`LyricsService.cache`, then drop the duplicate `LyricLockScreenService.syncedMemo`), `PlaybackResolver` saved matches.
