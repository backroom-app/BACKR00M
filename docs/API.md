# The backend is a list of API files

The owner (Dec 12): "make everything an API, and then like that would separate it completely from the front end."

## Rules
- An API file owns one kind of work completely. It is one file; its insides are `private` to it; small plain functions; no SwiftUI or UIKit in its function signatures.
- Every other file does that work only by calling the API's functions. A second way of doing the same work is moved onto the API and deleted, and its old spelling is made a compile error (the `Core/Shared/Unavailable.swift` pattern).
- Two layers. Foundations are used by every API. Domain APIs are used by the screens. An API calls a lower API's functions, never its insides and never a screen.
- Screens (`Backroom/Views`) hold no logic: they show what an API hands them and send actions to an API. A screen that names backend code that is not an API is a loose end; `docs/map/INDEX.md` counts them (written from the code by `scripts/code-map.py`).
- When a Mac builds the app again, the backend becomes its own module and screens see nothing but the APIs.
- Before adding a type or function, read `docs/map/<folder>.md` for the folder you work in: a job that already has an owner is used, not rebuilt.

## Foundations
- Cache: `Backroom/Backend/Store/Cache.swift` — keeps, reads, expires and throws away every fetched answer and picture; remembers misses and tries again later
- Threads: `Backroom/Backend/Support/Work.swift` — runs work off the main thread, in order, with time limits, and drops late answers
- Saved data: `Backroom/Backend/Store/SavedFile.swift` — the owner's files and settings in Documents, written safely with a backup
- Network: `Backroom/Backend/Network/Network.swift` — every request to the web, with size limits, time limits and retries

## Domain
- Metadata: `Backroom/Core/Library/Metadata.swift` — what a song, album, artist and playlist is and its state, cover included
- Library: `Backroom/Backend/State/LibraryState.swift` — the songs, albums, playlists, favorites and queue, changed only through apply
- Playback: `Backroom/Backend/Playback/Playback.swift` — starting, pausing, skipping and the queue order
- Downloads: `Backroom/Backend/Downloads/Downloads.swift` — saving songs to the phone and whether they are saved
- Search: `Backroom/Backend/Search/Search.swift` — finding songs, albums and artists in the library, Apple's catalog and modules
- Pictures: `Backroom/Backend/Artwork/Pictures.swift` — album covers, moving covers, artist photos and lock-screen pictures
- Lyrics: `Backroom/Backend/Lyrics/Lyrics.swift` — finding, saving and timing lyrics
- History: `Backroom/Backend/History/History.swift` — plays, sessions, library changes and playlist versions
- Import: `Backroom/Backend/Import/Import.swift` — bringing music and playlists in from files and other services
- Social: `Backroom/Backend/Create/Social.swift` — accounts, friends, notes, uploads and sharing
- Modules: `Backroom/Backend/Modules/Modules.swift` — installing and running streaming and lyrics modules
- Clean: `Backroom/Backend/Clean/Clean.swift` — making clean copies of explicit songs

## Owners
Cache, Network, Pictures, Lyrics: the cache writer. Metadata, Saved data, Library, History, Import: the library writer. Threads, Playback, Downloads, Search, Modules, Clean, Social: the threads writer. A path is a first cut; its owner may change it and updates this list in the same commit.
