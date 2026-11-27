# Backroom, a dark music player for iPhone

Backroom is a music player for iPhone that plays your own music files and searches online catalogs, always in dark mode. Its screens follow the layout of Apple Music. It is for people who collect music and want one dark place to play and find it.

It is a personal build, not yet on the App Store, and it needs iOS 26 or later.

## Trackers tab: browse artist archives

The Trackers tab shows an archive of artist trackers, which are community lists of eras, unreleased songs, compilations and edits. The tab has these features:

- An artist grid for the whole archive, with search across every artist.
- An artist page that lists each era as a section of songs you can play.
- Selection of single songs, one era, or all eras for offline download.
- A link check when an artist page loads, which hides songs whose links fail.
- A Refresh button that reloads the archive, and saved copies so a recent page opens without a new download.

## Stats tab: see what you play most

The Stats tab counts the songs you play in the app. It has these pages:

- Overview, with four totals and your recent plays, newest first.
- Artists, Albums and Songs pages with your top items in each group.
- Swipe left or right to change pages, with dots that show where you are.

## Library tab: your own music

The Library tab holds the music on your phone. It has these sections: Albums, Artists, Songs, Playlists and Favorites. You add music with the Import audio button in Settings, or by dropping audio files into the Music folder in the Files app.

- Albums sort by Recently Added, Title, Artist, Year or Custom.
- In Custom order, you drag albums into your own order, and dragging near the top or bottom edge scrolls the page.
- Artist pages list an artist's albums and songs, with a Play button.
- Playlists open in the same layout as an album, and you can create, rename and delete them.
- Favorites lists your starred songs, with Play and Shuffle buttons.
- Deleted songs wait in Deleted Songs, where you swipe right to recover one or swipe left to delete it for good.

## Album and song pages: play, download and edit

Each album page has Play, Shuffle and a download control. The album page also has these features:

- Download Offline and Download Album, which save songs for offline play.
- An edit panel with Album Info and Trim Silence tabs, where you can reorder songs, move songs between albums, undo or redo changes, and save.
- Merge into another album, with suggestions for albums that look split in two.
- Cover changes from a photo you choose or from a pasted image.
- On your own albums, a wheel of buttons you swing with a swipe. One side holds Shuffle, Play and Download. The other holds Artwork, Edit and Merge.

Song Info shows technical audio details and lets you edit a song's tags. Save is the only button in that panel.

## Search: songs, albums and lyrics in one place

Search opens from the Library tab and has four scopes: Search, Library, Lyrics and Modules. Each scope works like this:

- Search finds songs, albums, artists and playlists in Apple's catalog, in Apple's own order.
- Library finds songs and albums you already have.
- Lyrics finds lyrics saved for your library songs.
- Modules returns results from the modules you installed.

Recent searches appear when you open search. Saved results appear when a source is down. From a result, you can add a song to a playlist, open it in Apple Music, or share it.

Apple provides only 30-second previews for most catalog songs. The app looks for a full-length copy through a module, so a full song can play when a module provides one.

## Create tab: your own uploads

The Create tab is a private place for your own audio, and it needs a sign-in. The tab has these features:

- Sign in with a six-digit code sent to your email.
- New Drop folders that you can rename, with audio files uploaded into them while a progress line shows.
- Play your uploads in the normal player.
- Report a track with a chosen reason.
- Sign out, or delete your account, which deletes every upload you made.

## Queue tab: what plays next and the file tools

The Queue tab shows what plays next, and it holds the file tools. The tab has these parts:

- The queue, with songs up next, and a history of songs you played.
- Downloads in progress, with failed downloads marked.
- A storage view that shows the space used by music, artwork, lyrics, caches and saved data.
- Tools for Files, Album Artwork, Deleted Songs, Merge split albums, Remove missing songs and Regenerate Database. Regenerate re-reads every song's tags and rebuilds the library database.

## Now Playing: the full player

Tap the mini player above the tab bar to open Now Playing, and drag it down to close. The full player has these features:

- Play, pause, skip, repeat (off, all or one) and shuffle. Shuffle orders the queue once, then plays it top to bottom.
- Swipe left or right on the artwork to skip songs.
- Queue and History views, with a Clear button for the queue.
- Playback speed from half speed to double speed.
- A sleep timer that stops at a set time or at the end of the current song.
- Crossfade between songs, turned on from the menu.
- AirPlay.
- Synced lyrics, with meanings. Hold an underlined lyric to see what it means.
- Try different lyrics to see another version from another source, and keep one version for a song.
- Adjust the timing when lyrics are out of sync, and attach lyrics to a song that has none.
- Go to Album and Go to Artist, which close the player and open that page in the Library.
- Add to Playlist, favorite, and Song Info from the menu.

## Settings: accounts, playback and modules

Open Settings from the menu on the Trackers, Stats or Library tab. It has these sections:

- **Last.fm.** Logs each song you play to your Last.fm profile, with an API key and secret you create yourself.
- **Spotify.** Sorts search results the way Spotify ranks them. Nothing plays from Spotify. Needs a client ID and secret you create yourself.
- **General.** Playback options for lock screen lyrics, lyrics for offline songs, animated album art as wallpaper, the waveform bar, skipping older versions of a track when downloading, Auto Download Library, and preloading only on Wi-Fi. Appearance options for accent color, plain context menus and the iOS 27 toolbar background.
- **Modules.** Add a module by pasting its web address, install one from the list, or remove one. Modules higher up the list are asked first. A module is a small JavaScript file that adds search, playback, lyrics or tracker data.
- **Changelog.** Shows the app's change history.
- **Legal.** Terms, privacy policy, copyright and takedown, and community guidelines.

## The first launch runs in three steps

The first launch asks you to do these things in order:

1. Accept the Terms of Use and Privacy Policy.
2. Swipe through three welcome pages.
3. Follow a short guided tour of the tabs.

After the tour, small tips appear once on screens with hidden gestures.

## Planned features are not in the app yet

These features are planned and not built:

- Sharing a private link to your uploads, with a listener view.
- Lyric meanings for every song through the Backroom server.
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
