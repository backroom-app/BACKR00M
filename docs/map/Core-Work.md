# Core-Work

Folder `Backroom/Core/Work`: 1 files, 2 types, 3 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Its types are used from: Backend-Playback (1), Backend-Support (1), Views-Trackers (1).

## Files

- `Core/Work/Newest.swift`: NewestAnswer, NewestAnswer.Ticket

## Types

### NewestAnswer (struct)

Declared: `Core/Work/Newest.swift:3`

Used by 1 files: `Backend/Support/Work.swift` 1

- `var latest: Ticket` (Core/Work/Newest.swift:12)
- `mutating func next() -> Ticket` (Core/Work/Newest.swift:15)
- `func holds(_ ticket: Ticket?) -> Bool` (Core/Work/Newest.swift:20)

### NewestAnswer.Ticket (struct)

Declared: `Core/Work/Newest.swift:4`

Used by 2 files: `Backend/Playback/PlaybackCoordinator.swift` 2, `Views/Trackers/ArtistCatalogRegroup.swift` 1

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### holds (2 types)

- LibraryState: `Backend/State/LibraryState.swift:289`
- NewestAnswer: `Core/Work/Newest.swift:20`

### latest (3 types)

- ArtistCatalogView.VersionGroup: `Views/Trackers/ArtistCatalogView.swift:382`
- NewestAnswer: `Core/Work/Newest.swift:12`
- SongCover: `Core/Artwork/SongCover.swift:82`

### next (6 types)

- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:87`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:34`
- NewestAnswer: `Core/Work/Newest.swift:15`
- ScreenSettle: `Core/Support/NamedScreen.swift:152`
- SocialRecapStep: `Views/Social/SocialRecapReveal.swift:12`
- TourController: `Views/Onboarding/Tour.swift:116`
