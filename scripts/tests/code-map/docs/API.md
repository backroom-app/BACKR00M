# Jobs

## The five
- Cache: `Backroom/Backend/Store/Cache.swift` — folders: `Backroom/Backend/Store` — keeps every saved tune
- Later: `Backroom/Core/Shared/Later.swift` — folders: `Backroom/Core/Shared` — what a tune is
- Fetch: `Backroom/Backend/Fetch/Fetch.swift` — folders: `Backroom/Backend/Fetch`, `Backroom/Backend/Store/Fetcher.swift` — fetches tunes

## Not seen by the map
- Cache: the row's own retry loop

## Not counted
- Cache: `TuneDisk.folder` — the one path to the tunes
- Later: `TuneKey` — a plain value rule every job shares

## Parked
Network, Lyrics: touched only where a job needs it.
