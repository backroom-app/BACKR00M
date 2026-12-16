# Core-Store

Folder `Backroom/Core/Store`: 2 files, 2 types, 7 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Its types are used from: Backend-SavedData (3), Backend-Support (1).

## Files

- `Core/Store/SealedPlace.swift`: SealedPlace
- `Core/Store/StableJSON.swift`: StableJSON

## Types

### SealedPlace (struct)

Declared: `Core/Store/SealedPlace.swift:3`

Used by 1 files: `Backend/Support/KeychainStore.swift` 1

- `let folder: URL` (Core/Store/SealedPlace.swift:4)
- `static let live` (Core/Store/SealedPlace.swift:6)
- `func url(_ name: String) -> URL` (Core/Store/SealedPlace.swift:10)
- `func backupURL(_ name: String) -> URL` (Core/Store/SealedPlace.swift:14)
- `func adopt(_ name: String, movingFrom old: URL, backup oldBackup: URL) -> (url: URL, backupURL: URL)` (Core/Store/SealedPlace.swift:18)

### StableJSON (enum)

Declared: `Core/Store/StableJSON.swift:3`

Used by 3 files: `Backend/SavedData/AppDataRegistry.swift` 1, `Backend/SavedData/CredentialsFile.swift` 1, `Backend/SavedData/SavedFile.swift` 2

- `static func encoder() -> JSONEncoder` (Core/Store/StableJSON.swift:8)
- `static func decoder() -> JSONDecoder` (Core/Store/StableJSON.swift:16)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### adopt (2 types)

- SealedPlace: `Core/Store/SealedPlace.swift:18`
- Store: `Backend/Store/Cache.swift:204`

### backupURL (3 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:87`, `Backend/SavedData/AppDataRegistry.swift:286`
- SavedFile: `Backend/SavedData/SavedFile.swift:70`
- SealedPlace: `Core/Store/SealedPlace.swift:14`

### folder (9 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:5`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:74`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:19`
- DatabaseStore: `Backend/Library/DatabaseStore.swift:6`
- HistoryChunks: `Backend/History/HistoryChunks.swift:5`
- ModuleLoadMark: `Core/Modules/ModuleLoadMark.swift:6`
- PreloadStore: `Backend/Playback/PreloadStore.swift:4`
- ScreenPictures: `Debug/ScreenPictures.swift:7`
- SealedPlace: `Core/Store/SealedPlace.swift:4`

### live (3 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:18`
- SealedPlace: `Core/Store/SealedPlace.swift:6`
- SocialPerson: `Views/Social/SocialSample.swift:31`
