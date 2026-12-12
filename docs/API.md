# Jobs and their front doors

The owner (Dec 12): "Maybe if we have a folder per job." Five areas are being untangled now; everything else is parked.

## Rules
- A job lives in its folders. One file in them, named for the job, is the front door: the only functions the rest of the app may call. The other files are its insides; keep them private or fileprivate wherever Swift allows.
- When a Mac builds the app again, each job's folders become their own module, so the compiler shuts everything but the front door. Front-door signatures carry no view types.
- A second way of doing a job's work is moved onto its front door and deleted in the same batch.
- Screens (`Backroom/Views`) show what a front door hands them and send actions to it; they work none of the five out themselves.
- A loose end is a file outside a job's folders that names something of that job other than its front door. `docs/map/INDEX.md` counts them per job (written from the code by `scripts/code-map.py`).
- Before adding a type or function, read `docs/map/<folder>.md` for the folder you work in: a job that already has an owner is used, not rebuilt.
- A big move is "pushed" after the Linux gate and "done" only after an iPhone build of it passes (`docs/maintainability-map/mac-owed.md`).

## The five
- Song state: `Backroom/Backend/State/LibraryStateShown.swift` — folders: `Backroom/Core/SongState`, `Backroom/Backend/State/LibraryStateShown.swift` — what a song is and its state, read by every screen through LibraryState.shown (one song or a list) and audioGone(of:); SongShown is what it hands back, SongShown.make, .list and .State are insides (library writer)
- Library: `Backroom/Backend/State/LibraryState.swift` — folders: `Backroom/Backend/State`, `Backroom/Backend/Library`, `Backroom/Core/Library` — the songs, albums, playlists, favorites and queue, changed only through apply (library writer)
- Covers: `Backroom/Backend/Artwork/Covers.swift` — folders: `Backroom/Backend/Artwork`, `Backroom/Core/Artwork` — which picture a song shows and the picture itself (cache writer)
- Cache: `Backroom/Backend/Store/Cache.swift` — folders: `Backroom/Backend/Store` — keeps, reads, expires and throws away fetched answers, and remembers misses; a miss waits through CacheMisses (Core/Shared/StoreLookup.swift, beside StoreLookup), never a store's own tried set (cache writer)
- Threads: `Backroom/Backend/Support/Work.swift` — folders: `Backroom/Backend/Support` — work off the main thread, and late answers dropped (threads writer)
- Downloads: `Backroom/Backend/Downloads/Downloads.swift` — folders: `Backroom/Backend/Downloads`, `Backroom/Core/Downloads` — saving songs to the phone and whether they are saved (threads writer)

## Not seen by the map
- Covers: the views' own retry loops around Covers.load move to CacheMisses in a later slice: ArtworkView (4 tries), ArtworkLoader.uiImage (3 tries), ContentView's music-bar art (20 tries).
- Covers: ArtworkLoader (Views/Shared/ArtworkView.swift) still loads the full-size cover and bakes the bar picture in a screen file; it moves behind Covers.

- Covers: a moving cover is picked two ways: by song (Covers.motion, motionNow) and by album title and artist (Covers.albumMotion, albumMotionNow). Now Playing's tall cover (NowPlayingView), the flight video (FlightVideo, NativeMorphDriver) and AnimatedCover still pick by title and artist though they have a song: the open Blue/Green self-titled bug. They move to the song path in their own commit; albumMotion stays for album pages and should be keyed by album id where one exists.

## Parked
Network, Lyrics, History, Import, Search, Modules, Clean, Social, Playback: touched only where one of the five needs it.
