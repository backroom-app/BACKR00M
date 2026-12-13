# One Store for caches

Every cache in the app goes through `Store<Key, Value>` in `Backroom/Backend/Store/`. Gate: `scripts/one-store.sh`.

## Shape
- `Store` is a main-actor class. Screens are main-actor too, so they can ask it synchronously while drawing their first frame. An actor front would make every question `await`, which a view's `init` cannot do.
- Disk work runs through `StoreDisk` on `Work.io`, the app's one serial lane for small ordered writes. Main never reads, decodes, encodes or writes a file.
- `await Work.io.flush()` waits for everything queued so far. `Work.io.flushBlocking()` is only for app-background and termination paths (ContentView's background flush), never anywhere else.
- Memory is the shared `LRUCache` (Core/Shared, tested on Linux; bounded by `memoryLimit`; it can also drop the oldest added or everything when full, and hold a cost limit).
- Disk is one JSON file per key under `Caches/<name>/`. Writes are queued in order, so the newest snapshot always lands last.
- Each file carries `version` and `savedAt`. A file with another version, older than `discardAfter` (30 days), or unreadable is deleted when read.
- `isFresh(value, age)` says whether a value is still good; `shouldSave(value)` says whether it is worth keeping on disk.

## Calls
- `cached(key)` -> `.fresh(v)`, `.stale(v)` (shown while a refresh runs) or `.notReady`. Memory only, never blocks.
- `value(key, onUpdate:, load:)` async: fresh memory -> disk (off main) -> `load`. One load per key at a time: a second caller joins the running one. A stale copy and every `load.publish(partial)` go to `onUpdate`, so a screen fills in while the load runs.
- `restoring(key)` remembers a key it found not saved and never reads the disk for it again until a `put` or `invalidate` (so callers keep no not-saved set of their own).
- `put(value, for:)`, `invalidate(key)` (memory now, disk in order), `invalidateAll()` (every key, memory now, disk in order), `flush()` (waits for queued writes).

## Memory only, any thread: `Shelf`
`Shelf<Key, Value>` (Backend/Store/Cache.swift) holds values that are not Codable (pictures, frames, decoded sound) or are read off the main thread, in memory only, behind one lock: `value`, `peek`, `put(_:for:cost:)`, `update(_:cost:_:)` (read and write in one locked step), `value(_:orMake:)`, `remove`, `removeAll`, `removeAll(where:)`. Size, cost and eviction (`.leastRecent`, `.oldestAdded`, `.everything`) come from the shared `LRUCache`; each shelf shows in Settings › Debug's cache rows. A shelf made with `dropped:` is told each key that leaves it (eviction, `remove`, `removeAll`, `removeAll(where:)`) after it lets go of its lock; ImageStore keeps its size index (which sizes of a picture are held) that way, and a size the index lists but the shelf no longer has is a miss that the draw path drops before trying the next size (`SizePick`, Core/Artwork).

## Not found: `CacheMisses`
`CacheMisses` (Core/Shared/StoreLookup.swift) is the one "already tried" rule: `mayTry`, `missed`, `found`, `forgetAll` (for "try again when the app comes back" or "when the library changes"). Its wait doubles from 30 s to 15 min by default; `growth: .flat`, `freeMisses` (misses that wait nothing), `startsOverAfterWait` (a served bench starts the count again), `limit` (a full list forgets everything), `CacheMisses.flat(_:after:startsOver:limit:)` and `CacheMisses.untilForgotten` cover the other rules.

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

Suggested order: Album header file info (`AlbumQuality`), lyrics (`LyricsService.cache`, then drop the duplicate `LyricLockScreenService.syncedMemo`), `PlaybackResolver` saved matches.

# Saved user data: `SavedFile`

Caches can be thrown away; the owner's library extras, playlists, history, favorites and settings cannot. They live in Documents (the Music folder in Files) and go through `SavedFile<Value>` in `Backend/SavedData/SavedFile.swift`. Gate: `scripts/one-file-store.sh`.

## Shape
- One file per `SavedFile`, same name and JSON as before, so an update loads existing data unchanged. `SavedFileFormat` says how the value turns into bytes: `.json` (plain `JSONEncoder`), `.json(as:save:load:)` (stored shape differs from the in-memory one, e.g. a list on disk, a dictionary in memory), or custom closures (`FavoritesFile.format`, settings.json).
- Load: once, on first use (or `preload()` off main). After that `value` is a memory read under a lock, safe from any thread. `nil` means no file.
- Write: `save(v)` or `update(default:) { ... }` (read-modify-write under the lock) set memory at once and queue the file write on `Work.io`, the app's one ordered disk lane (shared with `Store` and the playback session). A burst of saves writes only the newest snapshot. A save made from a job already running on `Work.io` writes right there, so a flush after that job also covers it. No timers.
- Every write is an atomic replace plus a copy in `Application Support/AppData/backup/<name>` (for files listed in `AppDataRegistry.tracked` the registry writes both and keeps its change check in step).
- A file that exists but does not decode falls back to the backup and logs it. A missing file stays missing (the user may have deleted it on purpose).
- Writes land in the order they were made, so no flush is needed between two saved files. `Work.io.flushBlocking()` waits for every queued write; only the app going to the background uses it. The scan commit awaits `Work.io.flush()` instead, so no thread blocks while the database saves. `reload()` and `remove()` wait only for this file's write in progress, never the whole lane: `reload()` keeps a not-yet-written value and otherwise re-reads the file, `remove()` drops the queued value and deletes the file.

## Moved
Playlists, Play History, Favorites, Scrobble Queue, Modules, Artwork Registry, Artwork Choices, Tag Overrides, Link Cache, Merge Groups, Silence Cache, settings.json (`FileDefaults`).

## Not moved
`Library Database.json`: its writes are tied to `mirrorLock`, the index rebuild and change notifications in `DatabaseStore`; move it with that code, not on its own. Other baseline lines in `scripts/one-file-store.baseline` are blobs inside settings.json, sidecars or non-Documents files.
