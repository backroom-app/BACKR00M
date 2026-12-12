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
- Song state: `Backroom/Core/SongState/SongState.swift` — folders: `Backroom/Core/SongState` — what a song is and its state, read by every screen; its feeder lives in `Backroom/Backend/State` (library writer)
- Library: `Backroom/Backend/State/LibraryState.swift` — folders: `Backroom/Backend/State`, `Backroom/Backend/Library`, `Backroom/Core/Library` — the songs, albums, playlists, favorites and queue, changed only through apply (library writer)
- Covers: `Backroom/Backend/Artwork/Covers.swift` — folders: `Backroom/Backend/Artwork`, `Backroom/Core/Artwork` — which picture a song shows and the picture itself (cache writer)
- Cache: `Backroom/Backend/Store/Cache.swift` — folders: `Backroom/Backend/Store` — keeps, reads, expires and throws away fetched answers, and remembers misses (cache writer)
- Threads: `Backroom/Backend/Support/Work.swift` — folders: `Backroom/Backend/Support` — work off the main thread, and late answers dropped (threads writer)
- Downloads: `Backroom/Backend/Downloads/Downloads.swift` — folders: `Backroom/Backend/Downloads`, `Backroom/Core/Downloads` — saving songs to the phone and whether they are saved (threads writer)

## Parked
Network, Lyrics, History, Import, Search, Modules, Clean, Social, Playback: touched only where one of the five needs it.
