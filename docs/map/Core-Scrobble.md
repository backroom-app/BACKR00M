# Core-Scrobble

Folder `Backroom/Core/Scrobble`: 1 files, 7 types, 13 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (1), Core-Shared (1).

Its types are used from: Backend-LastFM (7), Backend-Create (1).

## Files

- `Core/Scrobble/ScrobbleDestination.swift`: BackroomScrobbleSession, BackroomScrobbleSession.CodingKeys, ScrobbleDestination, ScrobbleFailure, ScrobbleRetry, ScrobbleSigning, ScrobbleTargets

## Types

### BackroomScrobbleSession (struct)

Declared: `Core/Scrobble/ScrobbleDestination.swift:61`

Used by 2 files: `Backend/Create/CreateService.swift` 2, `Backend/LastFM/BackroomScrobbleAccount.swift` 3

Uses: Hashing, ScrobbleDestination, ScrobbleFailure, ScrobbleItem, ScrobbleRetry, ScrobbleSigning, ScrobbleTargets

- `let apiKey: String` (Core/Scrobble/ScrobbleDestination.swift:62)
- `let secret: String` (Core/Scrobble/ScrobbleDestination.swift:63)
- `let name: String` (Core/Scrobble/ScrobbleDestination.swift:64)
- `let key: String` (Core/Scrobble/ScrobbleDestination.swift:65)
- `static func read(_ data: Data) -> BackroomScrobbleSession?` (Core/Scrobble/ScrobbleDestination.swift:74)

### BackroomScrobbleSession.CodingKeys (enum)

Declared: `Core/Scrobble/ScrobbleDestination.swift:67`

Used by: not traced (another type has the same name).

Uses: Hashing, ScrobbleDestination, ScrobbleFailure, ScrobbleItem, ScrobbleRetry, ScrobbleSigning, ScrobbleTargets

Cases: apiKey, secret, name, key

### ScrobbleDestination (enum)

Declared: `Core/Scrobble/ScrobbleDestination.swift:3`

Used by 3 files: `Backend/LastFM/LastFMClient.swift` 3, `Backend/LastFM/ScrobbleService.swift` 3, `Backend/LastFM/Scrobblers.swift` 2

Uses: BackroomScrobbleSession, Hashing, ScrobbleFailure, ScrobbleItem, ScrobbleRetry, ScrobbleSigning, ScrobbleTargets

Cases: backroom, lastFM

- `var name: String` (Core/Scrobble/ScrobbleDestination.swift:7)
- `var queueFile: String` (Core/Scrobble/ScrobbleDestination.swift:14)
- `func endpoint(server: URL) -> URL` (Core/Scrobble/ScrobbleDestination.swift:21)

### ScrobbleFailure (enum)

Declared: `Core/Scrobble/ScrobbleDestination.swift:82`

Used by: no other file.

Uses: BackroomScrobbleSession, Hashing, ScrobbleDestination, ScrobbleItem, ScrobbleRetry, ScrobbleSigning, ScrobbleTargets

Cases: invalidSession, temporary, offline, rejected

### ScrobbleRetry (enum)

Declared: `Core/Scrobble/ScrobbleDestination.swift:89`

Used by 1 files: `Backend/LastFM/LastFMClient.swift` 1

Uses: BackroomScrobbleSession, Hashing, ScrobbleDestination, ScrobbleFailure, ScrobbleItem, ScrobbleSigning, ScrobbleTargets

Cases: renewSession, keepForLater, drop

- `static func next(after failure: ScrobbleFailure, at destination: ScrobbleDestination, renewed: Bool) -> ScrobbleRetry` (Core/Scrobble/ScrobbleDestination.swift:94)

### ScrobbleSigning (enum)

Declared: `Core/Scrobble/ScrobbleDestination.swift:40`

Used by 1 files: `Backend/LastFM/LastFMClient.swift` 3

Uses: BackroomScrobbleSession, Hashing, ScrobbleDestination, ScrobbleFailure, ScrobbleItem, ScrobbleRetry, ScrobbleTargets

- `static let batchSize` (Core/Scrobble/ScrobbleDestination.swift:41)
- `static func signature(_ params: [String: String], secret: String) -> String` (Core/Scrobble/ScrobbleDestination.swift:43)
- `static func batch(_ items: [ScrobbleItem]) -> [String: String]` (Core/Scrobble/ScrobbleDestination.swift:48)

### ScrobbleTargets (enum)

Declared: `Core/Scrobble/ScrobbleDestination.swift:29`

Used by 1 files: `Backend/LastFM/Scrobblers.swift` 1

Uses: BackroomScrobbleSession, Hashing, ScrobbleDestination, ScrobbleFailure, ScrobbleItem, ScrobbleRetry, ScrobbleSigning

- `static func destinations(lastFMReady: Bool, backroomSignedIn: Bool, backroomOn: Bool) -> [ScrobbleDestination]` (Core/Scrobble/ScrobbleDestination.swift:30)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### apiKey (3 types)

- BackroomScrobbleSession: `Core/Scrobble/ScrobbleDestination.swift:62`
- LastFMSettings: `Backend/LastFM/LastFMSettings.swift:8`
- LastFMSettings.Keys: `Backend/LastFM/LastFMSettings.swift:21`

### batchSize (3 types)

- DeezerGateway: `Core/Import/WebSession/DeezerGateway.swift:14`
- ScrobbleSigning: `Core/Scrobble/ScrobbleDestination.swift:41`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:29`

### endpoint (2 types)

- LastFMClient: `Backend/LastFM/LastFMClient.swift:4`
- ScrobbleDestination: `Core/Scrobble/ScrobbleDestination.swift:21`

### next (12 types)

- DeezerProfile.Page: `Core/Import/ImportBatch.swift:33`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:87`
- ImportModuleTurn: `Core/Import/ImportModuleTurn.swift:13`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:34`
- NewestAnswer: `Core/Work/Newest.swift:15`
- NewestAnswerByKey: `Core/Work/Newest.swift:42`
- ScreenSettle: `Core/Support/NamedScreen.swift:155`
- ScrobbleRetry: `Core/Scrobble/ScrobbleDestination.swift:94`
- SoundCloudLibrary.Page: `Core/Import/WebSession/SoundCloudLibrary.swift:11`
- SpotifyLibrary.Page: `Core/Import/WebSession/SpotifyLibrary.swift:11`
- TourController: `Views/Onboarding/Tour.swift:135`
- YouTubeMusicLibrary.Page: `Core/Import/WebSession/YouTubeMusicLibrary.swift:11`

### read (18 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:54`
- BackroomScrobbleSession: `Core/Scrobble/ScrobbleDestination.swift:74`
- CleanAudio: `Backend/Clean/CleanAudio.swift:26`
- CoverColors: `Backend/Library/CoverColors.swift:80`
- DeezerSession: `Backend/Import/WebSessionImport/DeezerSession.swift:33`
- DefaultModules.Record: `Core/Modules/DefaultModules.swift:25`
- FLACTags: `Core/AudioFiles/FLACTags.swift:53`
- KeychainStore: `Backend/Support/KeychainStore.swift:114`
- LaunchSwitch: `Views/NowPlaying/NowPlayingHost.swift:7`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:9`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:45`
- SoundCloudSession: `Backend/Import/WebSessionImport/SoundCloudSession.swift:57`
- SpotifySession: `Backend/Import/WebSessionImport/SpotifySession.swift:69`
- StoreDisk: `Backend/Store/StoreDisk.swift:20`
- TidalSession: `Backend/Import/WebSessionImport/TidalSession.swift:38`
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:122`
- Work.Lane: `Backend/Work/Work.swift:56`
- YouTubeMusicSession: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:180`

### signature (2 types)

- LastFMClient: `Backend/LastFM/LastFMClient.swift:181`
- ScrobbleSigning: `Core/Scrobble/ScrobbleDestination.swift:43`
