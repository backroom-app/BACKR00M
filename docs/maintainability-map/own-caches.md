# Files that keep their own cache (Cache job's work left)

Count: run the command, add `| wc -l`. Dec 12 night, cache writer 3: start 36; 29 after batch 1 (the "64" of the earlier hand-offs was a broader, unrecorded count; this list is the one to recount each batch). Every file it prints keeps a memo, tried/failed set, in-flight set, LRU or disk cache of its own instead of `Store` (Backend/Store/Cache.swift) or `CacheMisses` (Core/Shared/StoreLookup.swift).

```
rg -l --glob '*.swift' --glob '!Backroom/Views/MCUI/**' --glob '!Backroom/Views/Settings/Chroma/**' --glob '!Backroom/Debug/**' --glob '!Backroom/Backend/Store/**' -e 'VersionedMemo<' -e 'var barArt: \[String: UIImage\]' -e 'private var links: \[String: URL\]' -e '@State private var (extras|appleTracks|specsByID|resolvedURLs): \[' -e 'private var (paletteByKey|luminanceByKey)\b' -e 'static var latestFrames\b' -e 'static var notSaved: Set' -e 'var inFlight: \[ImageKey' -e 'private var (failedAt|motionFails|stillsInFlight)\b' -e 'static let (remapCache|videoIDsCache)\b' -e 'static var twinMisses\b' -e '(linkCacheFile|silenceCacheFile) = SavedFile' -e 'private var queued: Set<String>' -e 'appendingPathComponent\("(PreloadSlots|LibraryFirstScreen|ArtistLogos)' -e 'private actor Cache\b' -e 'var lengths: \[String: Head\]' -e 'private var health: \[SearchProviderID' -e '"Album Facts\.json"' -e 'private var (byStoreID|recentCache|cacheSkip|skipUntilRetry)\b' -e 'private var notRefused\b' Backroom | sort -u
```

Limits: Store is main-actor only and keeps Codable values; caches read off the main thread or holding UIImage, CGImage, AVAsset or Metal textures need ImageStore (Covers) or a Store change first. CacheMisses waits 30 s doubling to 15 min; tried sets with other rules (give up after 3, 2 failures in 60 s, fixed 30 s / 6 s) need a CacheMisses option first.
AlbumSongRow's extraCache and fits (measured text sizes) are a layout memo, not a cache (reviewer), so they are not counted.
