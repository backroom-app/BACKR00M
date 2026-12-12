# Core-Work

Folder `Backroom/Core/Work`: 1 files, 4 types, 7 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Its types are used from: Backend-Work (2).

## Files

- `Core/Work/Newest.swift`: NewestAnswer, NewestAnswer.Ticket, NewestAnswerByKey, NewestAnswerByKey.Ticket

## Types

### NewestAnswer (struct)

Declared: `Core/Work/Newest.swift:3`

Used by 1 files: `Backend/Work/Work.swift` 1

Uses: NewestAnswerByKey

- `var latest: Ticket` (Core/Work/Newest.swift:12)
- `mutating func next() -> Ticket` (Core/Work/Newest.swift:15)
- `func holds(_ ticket: Ticket?) -> Bool` (Core/Work/Newest.swift:20)

### NewestAnswer.Ticket (struct)

Declared: `Core/Work/Newest.swift:4`

Used by: not traced (another type has the same name).

Uses: NewestAnswerByKey

### NewestAnswerByKey (struct)

Declared: `Core/Work/Newest.swift:26`

Used by 1 files: `Backend/Work/Work.swift` 1

Uses: NewestAnswer

- `func latest(_ key: Key) -> Ticket?` (Core/Work/Newest.swift:37)
- `mutating func next(_ key: Key) -> Ticket` (Core/Work/Newest.swift:42)
- `func holds(_ ticket: Ticket?) -> Bool` (Core/Work/Newest.swift:48)
- `mutating func forget(_ key: Key)` (Core/Work/Newest.swift:53)

### NewestAnswerByKey.Ticket (struct)

Declared: `Core/Work/Newest.swift:27`

Used by: not traced (another type has the same name).

Uses: NewestAnswer

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### forget (6 types)

- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:292`
- Lantern: `Backend/Support/Lantern+Device.swift:157`
- LibraryLedger: `Backend/History/LibraryLedger.swift:342`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:57`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:176`
- NewestAnswerByKey: `Core/Work/Newest.swift:53`

### holds (3 types)

- LibraryState: `Backend/State/LibraryState.swift:324`
- NewestAnswer: `Core/Work/Newest.swift:20`
- NewestAnswerByKey: `Core/Work/Newest.swift:48`

### latest (4 types)

- ArtistCatalogView.VersionGroup: `Views/Trackers/ArtistCatalogView.swift:382`
- NewestAnswer: `Core/Work/Newest.swift:12`
- NewestAnswerByKey: `Core/Work/Newest.swift:37`
- SongCover: `Core/Artwork/SongCover.swift:82`

### next (7 types)

- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:87`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:34`
- NewestAnswer: `Core/Work/Newest.swift:15`
- NewestAnswerByKey: `Core/Work/Newest.swift:42`
- ScreenSettle: `Core/Support/NamedScreen.swift:152`
- SocialRecapStep: `Views/Social/SocialRecapReveal.swift:12`
- TourController: `Views/Onboarding/Tour.swift:116`
