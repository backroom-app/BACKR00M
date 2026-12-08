# BACKD00R, a dark music player for iPhone

BACKD00R is a music player for iPhone that plays your own music files and plays songs from online sources through modules you add. Its screens follow the layout of Apple Music, and the app is always in dark mode. It is for people who collect music and want one dark place to play, find, download and track it.

BACKD00R is a personal build that is not on the App Store yet. It needs iOS 26 or later. Some features need an account, a module or your own Last.fm or Spotify credentials, and each section below says which.

## The five tabs and the player

The app has five tabs along the bottom of the screen, and the player sits above them. The tabs do these jobs:

- **Trackers** lists artists from an archive of artist trackers, once a Trackers module is installed.
- **Stats** shows how many songs and minutes you have played in the app.
- **Library** holds your music, and search opens from it.
- **Create** holds the audio you upload after you sign in.
- **Queue** shows what plays next, your downloads and the file tools.

The mini player and the full Now Playing screen sit above the tabs. Each has its own section below.

## Trackers tab: artist archives

The Trackers tab shows artists from a community archive of trackers. A tracker is a list of songs grouped into eras, such as unreleased songs, compilations and edits. The tab needs a Trackers module before it shows anything. Until one is installed, the tab says to add a Trackers module in Settings, under Modules, to see artists.

The tab has these features:

- **Artist grid.** Each artist is a card. Search finds artists and songs across the whole archive, and it still finds an artist when the spelling is close but not exact.
- **Loading.** The tab says it is opening the archive while it loads. If loading fails, it shows the error message.
- **Artist page.** Each artist page lists the eras as sections. Each song row shows its number inside its era.
- **Link check.** When an artist page loads, the app checks each song's links. Songs whose links fail are hidden. If no song passes, the page says that no playable tracks survived the check.
- **Play and download.** Tap a song to play it. A song's menu has Play and Download Offline.
- **Selection.** Select several songs, and a Download button shows how many you picked.
- **Era downloads.** A menu downloads one era or all eras. The confirmation shows how many songs it will save.
- **Refresh.** The Refresh button reloads the archive.
- **Saved copy.** The archive is large, about 6 MB. The app keeps it in a cache, so an artist you opened recently opens again without a new download.

Songs you download from the Trackers tab are saved like any other download, and they play with no connection.

## Stats tab: what you have played

The Stats tab counts the songs you played in the app. It uses your own play history, which stays on the phone. The app keeps up to 50,000 plays.

A play counts once you have listened to half of the song or four minutes, whichever is shorter. A song with no known length counts after 90 seconds of listening. Time you skip over does not count as listening, because the app only adds time that passes while the song plays.

The Stats tab has four pages. Swipe left or right to change pages, and the dots show which page you are on.

- **Overview.** Four totals appear at the top: Scrobbles (the number of counted plays), Artists, Albums and Tracks. Below them is a list of your recent plays, newest first. Each row shows how many times it played and how many minutes you listened. The newest play says Just now.
- **Artists.** Artists ranked by plays. The page shows a grid by default, and a switcher changes it to a list.
- **Albums.** Albums ranked by plays.
- **Songs.** Songs ranked by plays.

Until you sign in to Last.fm, the overview shows a line asking you to connect a stats.fm account. The Stats tab itself works without any account.

## Library tab: your music

The Library tab holds the audio files on your phone. It has five sections: Albums, Artists, Songs, Playlists and Favorites. Search opens from this tab as well.

### Adding music

You add music in one of two ways. Use the Import audio button in Settings to pick audio files, zip files or whole folders. Or drop audio files into the Music folder in the Files app, under On My iPhone. The app reads these formats: MP3, M4A, AAC, WAV, FLAC, AIFF, AIF and CAF.

The app scans the Music folder as it launches and when files change. It reads each file's tags, which hold the title, artist, album and cover. It reads only files that are new or changed since the last scan. A song inside a zip file counts only when it unpacks in full, and a broken song is not saved. Import reports how many audio files it added. When the library is empty, the tab says "No music yet" and explains the Files steps.

### Albums

The album grid sorts by Recently Added, Title, Artist, Year or Custom. Your choice stays saved.

- **Custom order.** A pencil button next to Recently Added starts custom ordering. The button turns into a checkmark while you reorder. Drag an album to move it. Drop an album onto another album to merge the two.
- **Edge scrolling.** Drag an album near the top or bottom edge, and the page scrolls.
- **Open.** Tap an album to open its album page.

### Artists

Each artist opens an artist page with that artist's albums and songs. A Play button plays the artist's music.

### Songs

The Songs list plays a song when you tap it. Each song's menu has these items: Play Next, Play After, Add to Playlist, Favorite, Download, Delete download, Track Info and Share.

### Playlists

The Playlists section shows playlists as a grid of tiles. Use New Playlist to make one. Tapping a playlist opens a page laid out like an album page, with its songs. You can rename a playlist with Rename Playlist, and you can delete one with Delete Playlist after a confirmation. You add a song to a playlist from any song's menu or the player's menu, with Add to Playlist.

### Favorites

Favorites lists the songs you starred, with Play and Shuffle buttons at the top. A star marks a favorite on every song row, in the player menu and on album pages. Favorites are saved in a file in the Music folder, and favorite streamed songs are saved too.

### Deleted songs

Deleted songs wait in Deleted Songs until you decide what to do with them. Swipe right on a song to recover it to the library. Swipe left to delete it for good. Tap Edit to pick several songs at once. Delete All empties the list, and Delete All Permanently removes every song in it. A deleted song stays deleted after a restart, so Auto Download does not bring it back from a playlist.

## Album pages and the song editor

An album page opens from the Library, from search results, from an artist page and from Go to Album in the player. The page header has Play, Shuffle and a download button. The download button shows progress while songs save, and a failed download shows an alert with a Retry option.

Each song row has these actions:

- Tap the row to play the album from that song.
- The row menu has Play Next, Play After, Add to Playlist, Favorite, Download, Track Info, Move to Album and Share.

The album menu, opened with the three dots in the header, has these items: Add to Playlist, Edit, Play Next, Play After, Share Album, Download Album, Suggest Less, and either Delete from Library or Delete Folder. Suggest Less closes the menu and does nothing else yet. If a song also appears in another album, the page asks you which copy to move to the archive. If a folder becomes empty after a delete, the app asks whether to delete the folder.

For albums in your own library, the header shows a wheel of glass buttons. One side holds Shuffle, Play and Download. The other side holds Artwork, Edit and Merge. Swipe across the wheel to turn it half a turn. A fast flick turns it several half turns. Each half turn gives one firm tap, and fast spins give five taps per half turn. Albums from online sources open with a plain row of buttons, and Download Offline saves their songs.

### Edit panel

Edit opens a sheet that starts at half height and expands to full height. The sheet has two tabs.

- **Album Info** holds the album's details, and you can reorder songs, move songs to another album, undo or redo changes and tap Save.
- **Trim Silence** checks each song's start and end for silence. One tap trims the silence. The original file moves to the archive first, so you can restore it.

### Tag editor

The tag editor changes a song's or album's tags. It has these fields: Song Title, Track Artist, Album Title, Album Artist, Year and Genre. Choose from Photos or Paste Image sets a new cover. Reset to Embedded File Tags puts back the tags the file came with. Save keeps your changes, and Cancel drops them. Your edits are saved inside the app, and the original tags stay available through the reset.

### Song Info

Song Info shows technical audio details for a song. Its only button is Save, and it lets you edit the song's tags.

### Merging albums

The Merge sheet combines two or more albums into one. The app suggests groups of albums that look like one album split in two. Name the merged album, then tap Merge. A merged album shows the Merged label, and Unmerge splits it back into its albums. You can also merge by dropping one album onto another in custom order.

### Album artwork

The Album Artwork screen, opened from the Queue tab, lists albums that have more than one cover. For each one you can pick a cover or use Automatic, which picks the most common cover.

## Search

Search opens from the Library tab as a full screen with a search field, four scope buttons and a list of results. The scopes are these:

- **Search** finds songs, albums, artists and playlists from Apple's catalog. Apple's own ranking sets the order, and songs appear first, with albums following. When Spotify ordering is on and connected, the song order follows Spotify's ranking.
- **Library** finds songs and albums you already own.
- **Lyrics** finds lyrics you saved for songs in your library.
- **Modules** shows results from each installed streaming module in its own section.

Recent searches appear when the search field is empty. Results from earlier searches stay on screen with a note when some sources are down. Each source has a time limit. Apple's catalog sources stop after 10 seconds, the YouTube Music module after 15 seconds, and the module search as a whole after 12 seconds. A source that fails three times in a row is left out for one minute.

Apple gives a 30-second preview for most catalog songs. When a module can supply the full-length song, tapping a result plays the full song. Otherwise you hear the preview.

Each result has a menu with Add to Playlist, Open in Apple Music and Share.

## Create tab: your own uploads

Create is a private place for audio you upload. You need an account signed in with your email, and the account lives on BACKD00R's sign-in and upload service.

### Signing in

Create has several ways to sign in, and each works on its own.

- Enter your email, then type the six-digit code sent to it. Use a Different Email goes back to the email step.
- Open the sign-in link in the email. The link opens the app.
- Sign in with a password, or sign up with a password.
- Forgot password? sends a password reset email.

The app keeps your sign-in in the keychain on this phone. Sign Out removes the Create data stored on this phone, including the downloaded copies of your uploads. Delete Account asks you to confirm, then deletes your account and every upload. The confirmation warns that the uploads cannot be recovered.

### Folders and uploads

- **New Drop** makes a folder for your uploads. Rename a folder from its menu.
- **Upload** adds audio files to a folder. Create accepts MP3, M4A, WAV, AIFF, AAC and FLAC, and you can pick several files at once. A progress line shows Uploading while files send.
- **Storage limit.** If a file is too big, the app says so. If your Create storage is full, the app asks you to delete some uploads.
- **Playing uploads.** Your uploads play in the normal player, and they show the folder name as their album.
- **Reporting.** A report sheet lets you pick a reason for reporting a Create track.

Planned: sharing a private link to an upload, with a view for people you send it to, and report and block tools for listeners.

## Queue tab: what plays next and the file tools

The Queue tab has four parts.

- **Queue.** The number of songs waiting to play.
- **Downloads.** Each download batch with its label and song count. A batch that ran out of tries shows Failed.
- **Storage.** How much space the app uses for Music files, Artwork, Lyrics, Caches, Saved data and Other.
- **Tools.** Files, Album Artwork, Deleted Songs, Merge split albums, and Remove all missing songs when some songs have lost their audio files.

Files browses the folders inside the Music folder, with subfolders and audio files. Regenerate Database re-reads the tags of every audio file and rebuilds the library database. Albums on screen stay visible while the scan runs. Remove all missing songs asks you to confirm before it removes songs whose audio is gone.

## Now Playing: the full player

Tap the mini player to open Now Playing, or drag the mini player up. Drag the screen down to close it.

The player has these parts. At the top are the artwork, the song title and artist, a star for favorites, and a three-dot menu. Below them is a row of pills for Continue Playing, History, Shuffle, Repeat all, Repeat one and Crossfade. Next come the progress bar or waveform, the elapsed time and the time remaining, the transport buttons, a volume slider, and a row of buttons that includes AirPlay.

### Playback controls

- **Play and pause.** The main button toggles playback.
- **Previous.** Restarts the song when more than 3 seconds have played. Otherwise it goes to the previous song.
- **Next.** Goes to the next song. On the last song with Repeat off, Next restarts that song and pauses.
- **Shuffle.** Shuffles the queue once and then plays it from top to bottom. Tap again to turn shuffle off.
- **Repeat all and Repeat one.** Repeat all loops the queue. Repeat one loops the current song. Each pill turns on and off.
- **Crossfade.** Fades one song into the next. The pill turns crossfade on or off.
- **Progress bar.** Drag it to seek. When the waveform option is on in Settings, the bar shows a waveform instead.
- **Volume slider.** Changes the volume.
- **AirPlay.** Sends sound to a speaker or TV.
- **Skip with a swipe.** Swipe left or right over the artwork or the title. A swipe arms the skip after 60 points of movement, with a tap of feedback. Move back to cancel, or let go to skip.
- **Close.** Drag the player down.

### Continue Playing and History

Continue Playing lists the songs up next. Swipe a row to remove that song from the queue. History lists the songs you played, and the Clear button empties it. Empty lists say that nothing has played yet or that the queue is empty.

### Lyrics

The lyrics view shows the lines of the song in time with playback.

- **Synced lines.** Lyrics come from lyric modules, or from lyric files you attach. Attach Lyrics accepts .lrc, .ttml, plain text and XML files.
- **Meanings.** Hold an underlined lyric to read its meaning. Meanings come from Genius annotations through a lyrics module.
- **Try different lyrics.** Each tap shows the next version found for the song, from another source.
- **Keep these lyrics.** Always uses the version you chose for this song. Tap again to let the app choose.
- **Out of sync.** The timing offset shifts all lines earlier or later.
- **Open in Genius.** Opens a Genius search for the song in the browser.
- **Lock screen lyrics.** When this setting is on, the lock screen shows the current lyric line.

### Menu

The three-dot menu has these items: Add to Playlist, Favorite or Unfavorite, Track Info, Go to Album, Go to Artist, a Playback Speed slider and a Sleep slider.

- **Go to Album and Go to Artist.** Close the player and open that page in the Library.
- **Playback Speed.** Goes from 0.5x to 2.0x in steps of 0.25x. The pitch changes with the speed.
- **Sleep.** Sets a timer from 15 to 240 minutes in steps of 15 minutes. Sliding it to zero turns the timer off. When the time is up, the song fades out over 5 seconds and playback stops. If the current song has five minutes or less left, the song finishes first and playback stops at its end.

The player saves the queue and the position, so the app can pick up where you left off after a restart.

## Mini player and tab bar

The mini player sits above the tab bar and shows the current song with a play or pause button and a forward button.

- **Open.** Tap the bar to open Now Playing.
- **Skip.** Swipe the bar left for the next song or right for the previous song. A right swipe past 3 seconds of playback changes to the previous song instead of restarting the current one.
- **Dock.** Scroll down on any tab, and the bar shrinks into the tab bar. The forward button hides while the bar is docked.

## Downloads and offline play

Downloaded songs become ordinary files in your library, so they play with no connection. You save songs with Download Album, Download Offline on a song or album, or Download on a tracker row. Delete download removes the saved copy of a song.

The download system has these limits.

- Four songs download at the same time.
- A batch gets three tries. A try that fails because the phone is offline does not count.
- Batches are saved, so they survive a restart and resume when the phone is online again.

Auto Download Library downloads songs from your library in the background. It stops when you turn it off, and it does not start while the phone has less than 2 GB of free space.

The app also keeps the previous, current and next streamed songs on disk for a while, so skips are quicker. The Only preload on Wi-Fi setting limits this to Wi-Fi.

The Skip downloads for older track [v#] versions setting controls whether older numbered versions of a track are downloaded.

## Last.fm and Spotify

Last.fm sends your listening to your Last.fm profile, which is called scrobbling. To connect, enter an API key and secret that you create on Last.fm's website, then your Last.fm username and password. The app signs in and keeps a session. Once connected, the app does the following.

- Sends a now-playing update when a song starts.
- Sends a scrobble once you have listened to half the song or four minutes, whichever is less.
- Skips songs that are 30 seconds long or shorter.
- Holds scrobbles that cannot be sent, such as when the phone is offline, and sends them later in batches of up to 50.
- Stops sending when Last.fm rejects the session, until you sign in again.
- Does not send changes you make to song names.

Spotify improves search order only. Enter a client ID and secret from Spotify's developer dashboard, then connect. When Spotify ordering is on, the Search tab puts songs in Spotify's ranking. Nothing plays from Spotify, and Disconnect turns the ordering off.

## Modules

A module is a small JavaScript file that the app runs to add a source. A module cannot read the saved data of other modules. Each module has one or more roles.

- **Catalog.** Reads Apple's web pages and catalog, artist information and animated artwork.
- **Streaming.** Searches for songs and gives playable links. Its icon is a document.
- **Lyrics.** Supplies lyrics and lyric meanings.
- **Trackers.** Supplies the artist archive for the Trackers tab. Its icon is a list.

You add a module in Settings, under Modules, by pasting its web address. The address must start with https. The Get button installs a module from the built-in list, and Remove Module deletes one. About shows the module's details. Modules higher up the list are asked first, and each has a rank number. A module can offer its own settings, such as a quality choice. Your chosen quality wins, and the module's default applies when you have not chosen one.

## Settings

Open Settings from the menu on the Trackers, Stats or Library tab. Close it with the X button. The page has these sections.

- **Last.fm.** Shows API key and Secret fields, a username and password, and a Connect button. Once connected, it shows Connected as and a Sign out button.
- **Spotify.** Shows Client ID and Client Secret fields, a Connect button and a Connected label. Disconnect turns Spotify ordering off.
- **General, playback.** These switches are on or off, and each one has a short description.
  - Lockscreen lyrics shows the current line on the lock screen.
  - Fetch lyrics for offline songs downloads lyrics for songs you keep offline.
  - Use animated album art as wallpaper uses the animated artwork a module supplies.
  - Waveform playback bar in Now Playing swaps the progress bar for a waveform.
  - Skip downloads for older track [v#] versions skips older numbered versions.
  - Auto Download Library downloads songs in the background.
  - Only preload on Wi-Fi limits preloading to Wi-Fi.
- **General, cover.** A pinned cover shows one song's artwork for every song. Use current song pins the playing song's cover, and Clear removes the pin. Without a pin, each song shows its own cover or none.
- **General, appearance.** Accent Color sets the color for switches, selection and the main button fill. Disable colorful context menus makes menus plain. Hide iOS 27 toolbar background removes the toolbar background on iOS 27.
- **Modules.** Opens the module list described above.
- **Changelog.** Lists what has shipped and what is up next.
- **Legal.** Opens the Terms, Privacy, Copyright and Takedown, and Community Guidelines pages.
- **Zoom Lab.** Opens an experimental screen for the zoom animation.
- **Suggest a feature or change.** Opens an email draft to the developer.
- **Import audio.** A button at the bottom picks audio files, zip files or folders to import.

The Changelog shows two lists. Shipped covers finished work, such as the single take per song rule, the library grid sizes and the archive and artwork managers. Up Next covers planned work, which is listed under Planned features below.

## First launch

The first launch asks you to do these things in order:

1. Accept the Terms of Use and Privacy Policy. The terms screen comes back when the terms change.
2. Swipe through three welcome pages, which introduce the app, the listening screens and Create.
3. Follow a guided tour of six stops: Your Library, Now Playing, The full player, Stats, Create, and You're all set. The tour switches tabs for you.

After that, small tips appear once each on the screen where a hidden gesture lives. The tips cover tapping and swiping in Now Playing, swiping to skip, tapping to open an album or artist, swiping to remove a song from the queue, reading lyric meanings, trying other lyrics, keeping a lyric version, and fixing lyrics that are out of sync.

## Sources and privacy

The privacy policy in the app says that your library, play history, playlists, settings and added modules stay on your device. The app connects to these services.

- Apple's public iTunes lookup, for search results.
- Apple's web pages and catalog, through a Catalog module.
- YouTube Music, through a Streaming module.
- The artist tracker archive, through a Trackers module.
- Last.fm and Spotify, with the credentials you enter.
- Genius meanings and lyrics, through a Lyrics module.
- The BACKD00R sign-in and upload service, when you use Create.
- Any module address you add.

## Planned features

These features are planned and not in the app yet.

- Sharing a private link to an upload, with a view for the people you share it with.
- Report and block tools for listeners on Create.
- Lyric meanings for every song through the BACKD00R server.
- Smarter downloads that skip short snippets and prefer the best take of a song.
- Merging albums from the Library, so the merge tool moves out of the album menu.
- Per-disc artwork in the album editor.
- A free drag on the album button wheel that follows your finger all the way around.
- An animated first-launch scene, with still pictures made first.
- An App Store version that leaves out the built-in online sources, which users would add as modules.

## Limits

These limits apply today.

- The Library reads MP3, M4A, AAC, WAV, FLAC, AIFF, AIF and CAF files.
- The Stats tab keeps up to 50,000 plays.
- Four songs download at once, and a batch gets three tries.
- Auto Download Library does not start below 2 GB of free space.
- Apple's catalog previews last 30 seconds until a module supplies the full song.
- Scrobbles are sent only for songs longer than 30 seconds.
- Speed runs from 0.5x to 2.0x, and sleep runs up to 240 minutes.
- The Trackers tab shows nothing until a Trackers module is installed.
- Release builds may show an empty list of modules to get, so you can still add a module by its address.
- Suggest Less does nothing yet.
- Create uploads are limited by the server, and the app reports the limit when an upload is refused.
