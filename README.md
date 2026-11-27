# Backroom, a dark music player for iPhone

Backroom is a music player for iPhone that plays your own music files and searches online catalogs, always in dark mode. Its screens follow the layout of Apple Music. It is for people who collect music and want one dark place to play and find it.

It is a personal build, not yet on the App Store, and it needs iOS 26 or later.

## Five tabs cover the main jobs

The app has five tabs along the bottom of the screen.

- **Trackers.** Browse a community archive of artist trackers, such as eras, unreleased songs, compilations and edits. Download an era from an artist's page.
- **Stats.** See your totals and your top artists, albums and songs, counted from plays you make in the app.
- **Library.** Play your own audio files by album, artist, song, playlist or favorite. Search opens from here and finds songs, albums, artists and playlists in your library and online.
- **Create.** Sign in with an emailed code, make folders, and upload your own audio into them. Only you can see your uploads for now.
- **Queue.** See what plays next, downloads in progress, and how much space downloads use.

## Now Playing has the controls and extras

Tap the mini player above the tab bar to open Now Playing, and drag it down to close. Now Playing offers these features:

- Swipe left or right on the artwork to skip songs.
- Playback speed, AirPlay and a sleep timer.
- Crossfade between songs, turned on from the menu.
- Lyrics that follow the song, with meanings under the lines they explain.
- Go to Album and Go to Artist from the menu.

## The Library imports, edits and keeps songs offline

The Library has these tools:

- Import audio files from the Files app.
- Edit song and album details, change artwork, and merge albums that were split in two.
- Download an album or song for offline play from its menu.
- Auto Download Library saves songs in the background and stops when free space runs low.
- Mark favorite songs, and keep your own playlists.

## Settings connect your accounts and add sources

Open Settings from the menu on the Trackers, Stats or Library tab. It has these sections:

- **Last.fm.** Logs each song you play to your Last.fm profile, with an API key and secret you create yourself.
- **Spotify.** Sorts search results the way Spotify ranks them. Nothing plays from Spotify. Needs a client ID and secret you create yourself.
- **Modules.** Add a source by pasting its web address. A module is a small JavaScript file that adds search, playback, lyrics or tracker data.
- **General.** Accent color, lock screen lyrics, look options, and the legal pages: terms, privacy policy, copyright and takedown, and community guidelines.

## The first launch runs in three steps

The first launch asks you to do these things in order:

1. Accept the Terms of Use and Privacy Policy.
2. Swipe through three welcome pages.
3. Follow a short guided tour of the tabs.

## Planned features are not in the app yet

These features are planned and not built:

- Sharing a private link to your uploads, with report and block tools for listeners.
- Reordering albums in the Library with an edit mode.
- An animated first-launch scene, with still pictures made first.
- An App Store version without the built-in online sources, which users would add as modules.

## Your library stays on your phone

The privacy policy in the app says your library, play history, playlists, settings and added modules stay on your device. The app connects to these services:

- Apple's public iTunes lookup, for search results.
- Apple's web pages and catalog data, through a web module that is not built into the app.
- The community tracker archive, for the Trackers tab.
- Last.fm and Spotify, with the credentials you enter.
- Backroom's sign-in and upload service, when you use Create.
- Modules, including lyric meanings and any module address you add.

## Build and install on your own phone

Read these notes before you build the app:

- Xcode 26 or later with the iOS 26 SDK, Swift 6, and deployment target iOS 26.0.
- [xcodegen](https://github.com/yonaskolb/XcodeGen) if you change `project.yml`, and a development team that can sign the app for a device. Change `DEVELOPMENT_TEAM` in `project.yml` and `AMR_TEAM` in the scripts to your own.
- New `.swift` files must be added to the Xcode project by hand or with `xcodegen generate`, which overwrites hand-made project edits.
- Unit tests live in `AppleMusicReplicaTests/` and run from Xcode. The architecture notes in `docs/ARCHITECTURE.md` map the subsystems.

```bash
# Simulator compile check (no signing)
xcodebuild -project AppleMusicReplica.xcodeproj -scheme AppleMusicReplica -destination 'generic/platform=iOS Simulator' -configuration Debug build CODE_SIGNING_ALLOWED=NO

# Device: build, sign, install and launch (takes several minutes)
AMR_SKIP_METAL=1 ./scripts/sign-install.sh
```

`scripts/sign-install.sh` uses Xcode-managed signing and installs to the connected device. Pass `--no-build` to reinstall the last build, or set `CONFIG=Release`. Derived data stays under `~/Library/Developer/Xcode/DerivedData/amr-device`, outside `/tmp`, so incremental builds stay fast across reboots.
